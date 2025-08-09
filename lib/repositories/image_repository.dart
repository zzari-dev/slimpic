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
      if (images.isEmpty) {
        throw const CompressionException('선택된 이미지가 없습니다.');
      }
      
      if (images.length > 5) {
        throw const CompressionException('최대 5개의 이미지만 선택할 수 있습니다.');
      }
      
      for (final image in images) {
        await _validateImageFile(image);
      }
      
      // ImageService 직접 호출 대신 예외 처리 추가
      final result = await ImageService.compressImages(images, settings);
      
      // 결과 검증
      if (result.errorMessage != null && result.compressedFiles.isEmpty) {
        if (result.errorMessage!.contains('이미')) {
          throw AlreadyOptimizedException(result.errorMessage!);
        } else {
          throw CompressionFailedException();
        }
      }
      
      return result;
      
    } on AppException {
      rethrow;
    } catch (e) {
      throw CompressionException('압축 중 예상치 못한 오류가 발생했습니다: ${e.toString()}');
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
      throw ImageException('이미지 분석 중 오류가 발생했습니다: ${e.toString()}');
    }
  }
  
  @override
  Future<List<File>> getSavedImages() async {
    try {
      return await _loadSavedImages();
    } catch (e) {
      throw StorageException('저장된 이미지를 불러올 수 없습니다: ${e.toString()}');
    }
  }
  
  @override
  Future<void> shareImage(File image) async {
    try {
      if (!await image.exists()) {
        throw const ImageException('공유할 이미지를 찾을 수 없습니다.');
      }
      await Share.shareXFiles([XFile(image.path)]);
    } catch (e) {
      throw ImageException('이미지 공유 중 오류가 발생했습니다: ${e.toString()}');
    }
  }
  
  Future<void> _validateImageFile(File image) async {
    if (!await image.exists()) {
      throw const ImageException('이미지 파일을 찾을 수 없습니다.');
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
      Directory saveDir;
      if (Platform.isAndroid) {
        // MediaStore API로 저장된 경로
        saveDir = Directory('/storage/emulated/0/DCIM/SlimPic');
      } else {
        final appDir = await getExternalStorageDirectory();
        saveDir = Directory('${appDir!.path}/DCIM/SlimPic');
      }
      
      if (!await saveDir.exists()) {
        return [];
      }
      
      final files = saveDir.listSync()
          .where((file) => file is File && file.path.contains(AppConstants.filePrefix))
          .cast<File>()
          .toList();
      
      // 최신순으로 정렬
      files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      
      return files;
    } catch (e) {
      return [];
    }
  }
}