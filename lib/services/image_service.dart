import 'dart:io';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../models/compression_settings.dart';
import '../core/constants.dart';
import '../core/strings.dart';


class ImageService {
  static const _platform = MethodChannel(AppConstants.methodChannelName);

  static Future<CompressionResult> compressImages(
    List<File> images,
    CompressionSettings settings,
  ) async {
    final receivePort = ReceivePort();
    final rootIsolateToken = RootIsolateToken.instance!;
    
    await Isolate.spawn(
      _compressInIsolate,
      _IsolateData(
        images: images,
        settings: settings,
        sendPort: receivePort.sendPort,
        rootIsolateToken: rootIsolateToken,
      ),
    );

    final result = await receivePort.first as CompressionResult;
    return result;
  }

  static void _compressInIsolate(_IsolateData data) async {
    // Initialize for MethodChannel usage in Isolate
    BackgroundIsolateBinaryMessenger.ensureInitialized(data.rootIsolateToken);
    
    try {
      final compressedFiles = <File>[];
      int totalOriginalSize = 0;
      int totalCompressedSize = 0;

      for (int i = 0; i < data.images.length; i++) {
        final originalFile = data.images[i];
        final originalFormat = _getImageFormat(originalFile.path).toLowerCase();
        print('Original format detected: $originalFormat for file: ${originalFile.path}');
        
        // HEIC file processing
        File processedFile = originalFile;
        if (['heic', 'heif'].contains(originalFormat)) {
          print('Processing HEIC file: ${originalFile.path}');
          processedFile = await _convertHeicToJpeg(originalFile);
          if (processedFile == originalFile) {
            // HEIC conversion failed
            print('HEIC conversion failed for: ${originalFile.path}');
            data.sendPort.send(CompressionResult(
              compressedFiles: [],
              originalSize: 0,
              compressedSize: 0,
              savedPercent: 0,
              errorMessage: 'HEIC file conversion failed. Android 9 or higher is required.',
            ));
            return;
          } else {
            print('HEIC conversion successful: ${processedFile.path}');
          }
        }
        
        print('Reading processed file bytes: ${processedFile.path}');
        
        final bytes = await processedFile.readAsBytes();
        print('File bytes length: ${bytes.length}');
        
        final image = img.decodeImage(bytes);
        print('Image decoded: ${image != null ? '${image.width}x${image.height}' : 'null'}');
        
        if (image == null) {
          print('Failed to decode image, skipping: ${processedFile.path}');
          continue;
        }

        // Smart optimization logic - use processed file instead of original
        final optimizationResult = _analyzeOptimizationNeeds(processedFile, bytes.length, data.settings);
        print('Optimization analysis: shouldSkip=${optimizationResult.shouldSkip}, message=${optimizationResult.message}');
        
        if (optimizationResult.shouldSkip) {
          // Skip optimized files for multiple selection and continue
          if (data.images.length > 1) {
            print('Skipping optimized file: ${originalFile.path}');
            continue;
          } else {
            // Return optimization message only for single selection
            data.sendPort.send(CompressionResult(
              compressedFiles: [],
              originalSize: bytes.length,
              compressedSize: bytes.length,
              savedPercent: 0,
              errorMessage: optimizationResult.message,
            ));
            return;
          }
        }
        
        // Apply optimization recommendations
        var optimizedSettings = optimizationResult.recommendedSettings ?? data.settings;

        // Resolution adjustment and smart resizing
        img.Image processedImage = image;
        if (data.settings.targetWidth != null || data.settings.targetHeight != null) {
          processedImage = _resizeImage(image, data.settings);
        } else {
          // Automatically reduce resolution for large images
          processedImage = _smartResize(image, bytes.length);
        }
        
        // Release original image memory
        if (processedImage != image) {
          image.clear();
        }

        // Predict compression results and adjust settings
        final finalFormat = _getImageFormat(processedFile.path);
        var adjustedSettings = _predictAndAdjustSettings(optimizedSettings, bytes.length, finalFormat);
        
        var compressedBytes = _encodeImage(processedImage, adjustedSettings, finalFormat);
        
        // Force compression until smaller than original (core logic)
        if (compressedBytes.length >= bytes.length) {
          var currentQuality = adjustedSettings.quality;
          var currentImage = processedImage;
          var attempts = 0;
          const maxAttempts = 10; // Increase attempt count
          
          while (compressedBytes.length >= bytes.length && attempts < maxAttempts) {
            attempts++;
            
            // Step 1: Reduce quality (first 5 attempts)
            if (attempts <= 5 && currentQuality > 10) {
              currentQuality = (currentQuality * 0.75).round(); // Reduce by 25%
              if (currentQuality < 10) currentQuality = 10;
            }
            // Step 2: Reduce resolution (from 6th attempt)
            else {
              final reductionFactor = 0.85; // 15% reduction
              final newWidth = (currentImage.width * reductionFactor).round();
              final newHeight = (currentImage.height * reductionFactor).round();
              
              // Minimum resolution limit (to prevent too small)
              if (newWidth >= 200 && newHeight >= 200) {
                currentImage = img.copyResize(currentImage, width: newWidth, height: newHeight);
                // Slightly recover quality since resolution was reduced
                if (currentQuality < 30) currentQuality = 30;
              } else {
                // Set quality to minimum if can't reduce further
                currentQuality = 5;
              }
            }
            
            final newSettings = CompressionSettings(
              quality: currentQuality,
              targetWidth: adjustedSettings.targetWidth,
              targetHeight: adjustedSettings.targetHeight,
              maintainAspectRatio: adjustedSettings.maintainAspectRatio,
            );
            compressedBytes = _encodeImage(currentImage, newSettings, finalFormat);
            
            // Debug log
            print('Compression attempt $attempts: ${compressedBytes.length} bytes (quality: $currentQuality%, size: ${currentImage.width}x${currentImage.height})');
          }
          
          // Handle error if compression still fails
          if (compressedBytes.length >= bytes.length) {
            print('Warning: Could not compress below original size after $maxAttempts attempts');
            // Still save (notify user)
          }
        }
        
        // Verify compression results
        final compressionRatio = compressedBytes.length / bytes.length;
        print('Final compression: ${bytes.length} -> ${compressedBytes.length} bytes (${(compressionRatio * 100).toStringAsFixed(1)}%)');
        
        final compressedFile = await _saveCompressedImage(compressedBytes, i, finalFormat);
        
        compressedFiles.add(compressedFile);
        totalOriginalSize += bytes.length;
        totalCompressedSize += compressedBytes.length;
        

        
        // Register to gallery
        await _addToGallery(compressedFile.path);
        
        // Release image memory
        processedImage.clear();
      }

      final savedPercent = totalOriginalSize > 0 
          ? ((totalOriginalSize - totalCompressedSize) / totalOriginalSize * 100).round()
          : 0;

      // Extract compressed image metadata for single image
      ImageMetadata? finalCompressedImageInfo;
      if (compressedFiles.isNotEmpty) {
        try {
          finalCompressedImageInfo = await _extractImageMetadata(compressedFiles.first);
          print('Compressed image metadata extracted: ${finalCompressedImageInfo.width}x${finalCompressedImageInfo.height}, format: ${finalCompressedImageInfo.format}');
        } catch (e) {
          print('Failed to extract compressed image metadata: $e');
          // Generate basic info even if failed
          try {
            final bytes = await compressedFiles.first.readAsBytes();
            final fileName = compressedFiles.first.path.split('/').last;
            final format = _getImageFormat(compressedFiles.first.path).toUpperCase();
            final stat = await compressedFiles.first.stat();
            
            finalCompressedImageInfo = ImageMetadata(
              width: 0, // Unknown
              height: 0, // Unknown
              format: format,
              fileSize: bytes.length,
              fileName: fileName,
              filePath: compressedFiles.first.path,
              dateModified: stat.modified,
              aspectRatio: 1.0,
              megapixels: '0.0',
            );
            print('Created fallback compressed image metadata');
          } catch (e2) {
            print('Failed to create fallback metadata: $e2');
          }
        }
      }

      data.sendPort.send(CompressionResult(
        compressedFiles: compressedFiles,
        originalSize: totalOriginalSize,
        compressedSize: totalCompressedSize,
        savedPercent: savedPercent,
        errorMessage: null,
        compressedImageInfo: finalCompressedImageInfo,
      ));
    } catch (e) {
      print('Compression error: $e');
      String userFriendlyMessage;
      
      if (e.toString().contains('MediaStore')) {
        userFriendlyMessage = 'Failed to save image. Please check storage space.';
      } else if (e.toString().contains('decode')) {
        userFriendlyMessage = 'Unsupported image format. Please select another image.';
      } else if (e.toString().contains('permission')) {
        userFriendlyMessage = 'Image access permission required. Please allow permission in settings.';
      } else if (e.toString().contains('space') || e.toString().contains('storage')) {
        userFriendlyMessage = 'Insufficient storage space. Please free up space and try again.';
      } else if (e.toString().contains('network') || e.toString().contains('internet')) {
        userFriendlyMessage = 'Please check your network connection.';
      } else {
        userFriendlyMessage = 'An unexpected error occurred. Please try again.';
      }
      
      data.sendPort.send(CompressionResult(
        compressedFiles: [],
        originalSize: 0,
        compressedSize: 0,
        savedPercent: 0,
        errorMessage: userFriendlyMessage,
      ));
    }
  }



  static img.Image _resizeImage(img.Image image, CompressionSettings settings) {
    if (settings.targetWidth == null && settings.targetHeight == null) {
      return image;
    }
    
    return img.copyResize(
      image,
      width: settings.targetWidth,
      height: settings.targetHeight,
    );
  }
  
  static img.Image _smartResize(img.Image image, int originalFileSize) {
    // Automatic resizing based on file size
    final pixels = image.width * image.height;
    
    // 10MB or more: 30% resolution reduction
    if (originalFileSize > 10 * 1024 * 1024) {
      final newWidth = (image.width * 0.7).round();
      final newHeight = (image.height * 0.7).round();
      return img.copyResize(image, width: newWidth, height: newHeight);
    }
    // 5MB or more: 20% resolution reduction
    else if (originalFileSize > 5 * 1024 * 1024) {
      final newWidth = (image.width * 0.8).round();
      final newHeight = (image.height * 0.8).round();
      return img.copyResize(image, width: newWidth, height: newHeight);
    }
    // 2MB or more: 10% resolution reduction
    else if (originalFileSize > 2 * 1024 * 1024) {
      final newWidth = (image.width * 0.9).round();
      final newHeight = (image.height * 0.9).round();
      return img.copyResize(image, width: newWidth, height: newHeight);
    }
    // 4K or higher resolution: reduce to 2K
    else if (pixels > 3840 * 2160) {
      return img.copyResize(image, width: 2560, height: 1440);
    }
    // Keep original for others
    else {
      return image;
    }
  }

  static List<int> _encodeImage(img.Image image, CompressionSettings settings, String format) {
    switch (format.toLowerCase()) {
      case 'png':
        return img.encodePng(image);
      case 'bmp':
        return img.encodeBmp(image);
      case 'tiff':
        return img.encodeTiff(image);
      case 'gif':
        return img.encodeGif(image);
      case 'ico':
        return img.encodeIco(image);
      default:
        return img.encodeJpg(image, quality: settings.quality);
    }
  }


  
  static bool _isCompressedByFileName(String fileName) {
    // File name patterns of compression apps
    final compressedPatterns = [
      'slimpic_',           // Our app
      'compressed_',        // General compressed file
      'optimized_',         // Optimized file
      'resized_',           // Resized file
      'tinypng_',           // TinyPNG
      'jpegmini_',          // JPEGmini
      'photoshop_save_',    // Photoshop web save
      '_compressed',        // Pattern at the end
      '_optimized',
      '_small',
      '_thumb',             // Thumbnail
      '_preview',           // Preview
    ];
    
    // Check if compression pattern is included in filename
    for (final pattern in compressedPatterns) {
      if (fileName.contains(pattern)) {
        return true;
      }
    }
    
    // Files ending with numbers (e.g., IMG_1234_1.jpg, photo_2.jpg)
    final numberSuffixPattern = RegExp(r'_\d+\.(jpg|jpeg|png|webp)\$');
    if (numberSuffixPattern.hasMatch(fileName)) {
      return true;
    }
    
    return false;
  }

  static _OptimizationResult _analyzeOptimizationNeeds(File file, int fileSize, CompressionSettings settings) {
    final fileName = file.path.split('/').last.toLowerCase();
    final format = _getImageFormat(file.path).toLowerCase();
    final sizeText = fileSize < 1024 * 1024 
        ? '${(fileSize / 1024).toStringAsFixed(1)}KB'
        : '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
    
    // 1. Detect compressed files by filename pattern
    if (_isCompressedByFileName(fileName)) {
      return _OptimizationResult(
        shouldSkip: true,
        message: 'File is already compressed ($sizeText). No additional compression needed.',
      );
    }
    
    // 2. Very small files (10KB or less)
    if (fileSize <= 10 * 1024) {
      return _OptimizationResult(
        shouldSkip: true,
        message: 'File is already very small ($sizeText). No additional compression needed.',
      );
    }
    
    // 3. Smart optimization recommendations
    CompressionSettings? recommendedSettings;
    
    // Recommend HEIC/RAW files to be converted to JPEG and compressed
    if (['heic', 'heif', 'raw', 'cr2', 'nef', 'arw', 'dng'].contains(format)) {
      recommendedSettings = settings.copyWith(quality: 85); // High quality conversion
    }
    // Recommend large PNG files to be converted to JPEG
    else if (format == 'png' && fileSize > 2 * 1024 * 1024) {
      recommendedSettings = settings.copyWith(quality: 90); // Maintain high quality for PNG
    }
    // Moderately compress already high quality JPEG
    else if (format == 'jpg' && settings.quality > 85) {
      recommendedSettings = settings.copyWith(quality: 80); // Adjust to optimal quality
    }
    
    return _OptimizationResult(
      shouldSkip: false,
      recommendedSettings: recommendedSettings,
    );
  }

  static CompressionSettings _predictAndAdjustSettings(CompressionSettings settings, int originalSize, String format) {
    // Dynamic adjustment based on file size
    var quality = settings.quality;
    
    // Compress large files more aggressively
    if (originalSize > 5 * 1024 * 1024) { // 5MB or more
      quality = (quality * 0.9).round(); // 10% reduction
    } else if (originalSize > 2 * 1024 * 1024) { // 2MB or more
      quality = (quality * 0.95).round(); // 5% reduction
    }
    
    return settings.copyWith(quality: quality.clamp(5, 100));
  }

  static String _getImageFormat(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    print('File extension: $extension for path: $filePath');
    switch (extension) {
      // HEIC formats - return original extension for detection
      case 'heic':
      case 'heif':
        return extension;
      
      // Can maintain original format
      case 'png':
        return 'png';
      case 'webp':
        return 'webp';
      case 'bmp':
      case 'dib':
        return 'bmp';
      case 'tiff':
      case 'tif':
        return 'tiff';
      case 'gif':
        return 'gif';
      case 'ico':
        return 'ico';
      
      // JPEG formats
      case 'jpg':
      case 'jpeg':
      case 'jpe':
      case 'jfif':
        return 'jpg';
      
      // Convert to JPEG for compression effect
      case 'raw':
      case 'cr2':
      case 'nef':
      case 'arw':
      case 'dng':
        return 'jpg';
      
      default:
        return 'jpg';
    }
  }

  static Future<File> _saveCompressedImage(List<int> bytes, int index, String format) async {
    final fileName = '${AppConstants.filePrefix}${DateTime.now().millisecondsSinceEpoch}_$index.$format';
    
    if (Platform.isAndroid) {
      // Android: Use MediaStore API (recommended method)
      final result = await _platform.invokeMethod('saveToMediaStore', {
        'bytes': bytes,
        'fileName': fileName,
        'format': format,
      });
      
      if (result != null && result is String) {
        return File(result);
      } else {
        throw Exception('MediaStore save failed');
      }
    } else {
      // Other platforms
      final appDir = await getExternalStorageDirectory();
      final saveDir = Directory('${appDir!.path}/DCIM/SlimPic');
      
      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }
      
      final compressedFile = File('${saveDir.path}/$fileName');
      await compressedFile.writeAsBytes(bytes);
      return compressedFile;
    }
  }



  static Future<void> _addToGallery(String filePath) async {
    try {
      await _platform.invokeMethod(AppStrings.addToGalleryMethod, {
        AppStrings.pathParameter: filePath,
      });
    } catch (e) {
      // Ignore gallery registration failure
    }
  }

  static Future<ImageMetadata> _extractImageMetadata(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      print('Reading image file: ${imageFile.path}, size: ${bytes.length} bytes');
      
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        print('Failed to decode image, creating metadata without dimensions');
        // Provide basic info even if image decoding fails
        final fileName = imageFile.path.split('/').last;
        final format = _getImageFormat(imageFile.path).toUpperCase();
        final stat = await imageFile.stat();
        
        return ImageMetadata(
          width: 0,
          height: 0,
          format: format,
          fileSize: bytes.length,
          fileName: fileName,
          filePath: imageFile.path,
          dateModified: stat.modified,
          aspectRatio: 1.0,
          megapixels: '0.0',
        );
      }
      
      final fileName = imageFile.path.split('/').last;
      final format = _getImageFormat(imageFile.path).toUpperCase();
      final fileSize = bytes.length;
      final width = image.width;
      final height = image.height;
      final aspectRatio = width / height;
      final megapixels = ((width * height) / 1000000).toStringAsFixed(1);
      
      final stat = await imageFile.stat();
      
      image.clear(); // Release memory
      
      print('Successfully extracted metadata: ${width}x${height}, format: $format, size: ${fileSize}');
      
      return ImageMetadata(
        width: width,
        height: height,
        format: format,
        fileSize: fileSize,
        fileName: fileName,
        filePath: imageFile.path,
        dateModified: stat.modified,
        aspectRatio: aspectRatio,
        megapixels: megapixels,
      );
    } catch (e) {
      print('Error in _extractImageMetadata: $e');
      rethrow;
    }
  }

  static Future<File> _convertHeicToJpeg(File heicFile) async {
    try {
      if (!Platform.isAndroid) {
        print('HEIC conversion not supported on non-Android platforms');
        return heicFile;
      }
      
      print('Starting HEIC conversion for: ${heicFile.path}');
      print('Android SDK version check...');
      
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      print('Output path: $outputPath');
      
      final success = await _platform.invokeMethod('convertHeic', {
        'inputPath': heicFile.path,
        'outputPath': outputPath,
        'quality': 85, // High quality conversion
      });
      
      print('HEIC conversion result: $success');
      
      if (success == true) {
        final convertedFile = File(outputPath);
        if (await convertedFile.exists()) {
          print('Converted file exists: ${convertedFile.path}');
          return convertedFile;
        } else {
          print('Converted file does not exist');
        }
      } else {
        print('HEIC conversion returned false');
      }
      
      return heicFile; // Return original if conversion fails
    } catch (e) {
      print('HEIC conversion error: $e');
      return heicFile; // Return original on error
    }
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes ${AppStrings.bytesUnit}';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} ${AppStrings.kilobytesUnit}';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${AppStrings.megabytesUnit}';
  }
}

class _OptimizationResult {
  final bool shouldSkip;
  final String? message;
  final CompressionSettings? recommendedSettings;

  const _OptimizationResult({
    required this.shouldSkip,
    this.message,
    this.recommendedSettings,
  });
}

class _IsolateData {
  final List<File> images;
  final CompressionSettings settings;
  final SendPort sendPort;
  final RootIsolateToken rootIsolateToken;

  _IsolateData({
    required this.images,
    required this.settings,
    required this.sendPort,
    required this.rootIsolateToken,
  });
}