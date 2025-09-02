import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/compression_settings.dart';
import '../services/image_service.dart';
import '../core/exceptions.dart';
import '../core/constants.dart';

abstract class ImageRepository {
  Future<CompressionResult> compressImages(List<File> images, CompressionSettings settings);
  Future<ImageMetadata> analyzeImage(File image);
  Future<List<File>> getSavedImages();
  Future<void> shareImage(File image);
}

class ImageRepositoryImpl implements ImageRepository {
  @override
  Future<CompressionResult> compressImages(List<File> images, CompressionSettings settings) async {
    try {
      print('ImageRepository: Starting compression with ${images.length} images');
      if (images.isEmpty) {
        throw const CompressionException('No images selected.');
      }
      
      if (images.length > 5) {
        throw const CompressionException('Maximum 5 images can be selected.');
      }
      
      for (final image in images) {
        print('ImageRepository: Validating image: ${image.path}');
        await _validateImageFile(image);
      }
      
      print('ImageRepository: Calling ImageService.compressImages');
      final result = await ImageService.compressImages(images, settings);
      print('ImageRepository: ImageService returned ${result.compressedFiles.length} files');
      
      // 결과 검증
      if (result.errorMessage != null && result.compressedFiles.isEmpty) {
        if (result.errorMessage!.contains('already') || result.errorMessage!.contains('이미')) {
          throw AlreadyOptimizedException(result.errorMessage!);
        } else {
          throw CompressionFailedException();
        }
      }
      
      return result;
      
    } on AppException {
      rethrow;
    } catch (e) {
      throw CompressionException('An unexpected error occurred during compression: ${e.toString()}');
    }
  }
  
  @override
  Future<ImageMetadata> analyzeImage(File image) async {
    try {
      await _validateImageFile(image);
      return await _analyzeImageMetadata(image);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ImageException('An error occurred during image analysis: ${e.toString()}');
    }
  }
  
  @override
  Future<List<File>> getSavedImages() async {
    try {
      return await _loadSavedImages();
    } catch (e) {
      throw StorageException('Unable to load saved images: ${e.toString()}');
    }
  }
  
  @override
  Future<void> shareImage(File image) async {
    try {
      if (!await image.exists()) {
        throw const ImageException('Image to share not found.');
      }
      await Share.shareXFiles([XFile(image.path)]);
    } catch (e) {
      throw ImageException('An error occurred while sharing the image: ${e.toString()}');
    }
  }
  
  Future<void> _validateImageFile(File image) async {
    if (!await image.exists()) {
      throw const ImageException('Image file not found.');
    }
    
    final stat = await image.stat();
    if (stat.size > 50 * 1024 * 1024) {
      throw const ImageTooLargeException();
    }
    
    if (stat.size == 0) {
      throw const ImageCorruptedException();
    }
    
    final extension = image.path.split('.').last.toLowerCase();
    const supportedFormats = ['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif', 'bmp', 'tiff', 'gif'];
    if (!supportedFormats.contains(extension)) {
      throw const ImageFormatNotSupportedException();
    }
  }
  
  Future<ImageMetadata> _analyzeImageMetadata(File image) async {
    final bytes = await image.readAsBytes();
    final decodedImage = img.decodeImage(bytes);
    final stat = await image.stat();
    
    if (decodedImage == null) {
      throw const ImageCorruptedException();
    }
    
    return ImageMetadata(
      width: decodedImage.width,
      height: decodedImage.height,
      format: image.path.split('.').last.toUpperCase(),
      fileSize: bytes.length,
      fileName: image.path.split('/').last,
      filePath: image.path,
      dateModified: stat.modified,
      aspectRatio: decodedImage.width / decodedImage.height,
      megapixels: ((decodedImage.width * decodedImage.height) / 1000000).toStringAsFixed(1),
    );
  }
  
  Future<List<File>> _loadSavedImages() async {
    try {
      if (Platform.isAndroid) {
        // Android: Check DCIM/SlimPic folder in external storage
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final dcimDir = Directory('/storage/emulated/0/DCIM/SlimPic');
          if (await dcimDir.exists()) {
            final files = dcimDir.listSync()
                .where((file) => file is File && file.path.contains(AppConstants.filePrefix))
                .cast<File>()
                .toList();
            
            files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
            return files;
          }
        }
        return [];
      } else {
        // Other platforms
        final appDir = await getExternalStorageDirectory();
        final saveDir = Directory('${appDir!.path}/${AppConstants.dcimFolderName}/${AppConstants.slimPicFolderName}');
        
        if (!await saveDir.exists()) {
          return [];
        }
        
        final files = saveDir.listSync()
            .where((file) => file is File && file.path.contains(AppConstants.filePrefix))
            .cast<File>()
            .toList();
        
        files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
        return files;
      }
    } catch (e) {
      return [];
    }
  }
}