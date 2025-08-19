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
    // Isolate에서 MethodChannel 사용을 위한 초기화
    BackgroundIsolateBinaryMessenger.ensureInitialized(data.rootIsolateToken);
    
    try {
      final compressedFiles = <File>[];
      int totalOriginalSize = 0;
      int totalCompressedSize = 0;

      for (int i = 0; i < data.images.length; i++) {
        final originalFile = data.images[i];
        final originalFormat = _getImageFormat(originalFile.path).toLowerCase();
        
        // HEIC 파일 처리
        File processedFile = originalFile;
        if (['heic', 'heif'].contains(originalFormat)) {
          processedFile = await _convertHeicToJpeg(originalFile);
          if (processedFile == originalFile) {
            // HEIC 변환 실패
            data.sendPort.send(CompressionResult(
              compressedFiles: [],
              originalSize: 0,
              compressedSize: 0,
              savedPercent: 0,
              errorMessage: 'HEIC 파일 변환에 실패했습니다. Android 9 이상이 필요합니다.',
            ));
            return;
          }
        }
        
        final bytes = await processedFile.readAsBytes();
        final image = img.decodeImage(bytes);
        
        if (image == null) continue;

        // 스마트 최적화 로직
        final optimizationResult = _analyzeOptimizationNeeds(originalFile, bytes.length, data.settings);
        
        if (optimizationResult.shouldSkip) {
          // 다중 선택 시에는 최적화된 파일 건너뛰고 계속
          if (data.images.length > 1) {
            print('Skipping optimized file: ${originalFile.path}');
            continue;
          } else {
            // 단일 선택 시에만 최적화 메시지 반환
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
        
        // 최적화 권장사항 적용
        var optimizedSettings = optimizationResult.recommendedSettings ?? data.settings;

        // 해상도 조절 및 스마트 리사이징
        img.Image processedImage = image;
        if (data.settings.targetWidth != null || data.settings.targetHeight != null) {
          processedImage = _resizeImage(image, data.settings);
        } else {
          // 대용량 이미지는 자동으로 해상도 감소
          processedImage = _smartResize(image, bytes.length);
        }
        
        // 원본 이미지 메모리 해제
        if (processedImage != image) {
          image.clear();
        }

        // 압축 결과 예측 및 설정 조정
        final finalFormat = _getImageFormat(processedFile.path);
        var adjustedSettings = _predictAndAdjustSettings(optimizedSettings, bytes.length, finalFormat);
        
        var compressedBytes = _encodeImage(processedImage, adjustedSettings, finalFormat);
        
        // 원본보다 작아질 때까지 강제 압축 (핵심 로직)
        if (compressedBytes.length >= bytes.length) {
          var currentQuality = adjustedSettings.quality;
          var currentImage = processedImage;
          var attempts = 0;
          const maxAttempts = 10; // 시도 횟수 증가
          
          while (compressedBytes.length >= bytes.length && attempts < maxAttempts) {
            attempts++;
            
            // 1단계: 품질 감소 (처음 5번 시도)
            if (attempts <= 5 && currentQuality > 10) {
              currentQuality = (currentQuality * 0.75).round(); // 25%씩 감소
              if (currentQuality < 10) currentQuality = 10;
            }
            // 2단계: 해상도 감소 (6번째 시도부터)
            else {
              final reductionFactor = 0.85; // 15% 감소
              final newWidth = (currentImage.width * reductionFactor).round();
              final newHeight = (currentImage.height * reductionFactor).round();
              
              // 최소 해상도 제한 (너무 작아지지 않도록)
              if (newWidth >= 200 && newHeight >= 200) {
                currentImage = img.copyResize(currentImage, width: newWidth, height: newHeight);
                // 해상도를 줄였으니 품질도 약간 회복
                if (currentQuality < 30) currentQuality = 30;
              } else {
                // 더 이상 줄일 수 없으면 품질을 최소로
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
            
            // 디버그 로그
            print('Compression attempt $attempts: ${compressedBytes.length} bytes (quality: $currentQuality%, size: ${currentImage.width}x${currentImage.height})');
          }
          
          // 최종적으로도 압축이 안 되면 에러 처리
          if (compressedBytes.length >= bytes.length) {
            print('Warning: Could not compress below original size after $maxAttempts attempts');
            // 그래도 저장은 함 (사용자에게 알림)
          }
        }
        
        // 압축 결과 검증
        final compressionRatio = compressedBytes.length / bytes.length;
        print('Final compression: ${bytes.length} -> ${compressedBytes.length} bytes (${(compressionRatio * 100).toStringAsFixed(1)}%)');
        
        final compressedFile = await _saveCompressedImage(compressedBytes, i, finalFormat);
        
        compressedFiles.add(compressedFile);
        totalOriginalSize += bytes.length;
        totalCompressedSize += compressedBytes.length;
        

        
        // 갤러리에 등록
        await _addToGallery(compressedFile.path);
        
        // 이미지 메모리 해제
        processedImage.clear();
      }

      final savedPercent = totalOriginalSize > 0 
          ? ((totalOriginalSize - totalCompressedSize) / totalOriginalSize * 100).round()
          : 0;

      // 단일 이미지인 경우 압축된 이미지 메타데이터 추출
      ImageMetadata? finalCompressedImageInfo;
      if (compressedFiles.isNotEmpty) {
        try {
          finalCompressedImageInfo = await _extractImageMetadata(compressedFiles.first);
          print('Compressed image metadata extracted: ${finalCompressedImageInfo.width}x${finalCompressedImageInfo.height}, format: ${finalCompressedImageInfo.format}');
        } catch (e) {
          print('Failed to extract compressed image metadata: $e');
          // 실패해도 기본 정보를 생성
          try {
            final bytes = await compressedFiles.first.readAsBytes();
            final fileName = compressedFiles.first.path.split('/').last;
            final format = _getImageFormat(compressedFiles.first.path).toUpperCase();
            final stat = await compressedFiles.first.stat();
            
            finalCompressedImageInfo = ImageMetadata(
              width: 0, // 알 수 없음
              height: 0, // 알 수 없음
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
        userFriendlyMessage = '이미지 저장에 실패했습니다. 저장 공간을 확인해주세요.';
      } else if (e.toString().contains('decode')) {
        userFriendlyMessage = '지원하지 않는 이미지 형식입니다. 다른 이미지를 선택해주세요.';
      } else if (e.toString().contains('permission')) {
        userFriendlyMessage = '이미지 접근 권한이 필요합니다. 설정에서 권한을 허용해주세요.';
      } else if (e.toString().contains('space') || e.toString().contains('storage')) {
        userFriendlyMessage = '저장 공간이 부족합니다. 공간을 확보한 후 다시 시도해주세요.';
      } else if (e.toString().contains('network') || e.toString().contains('internet')) {
        userFriendlyMessage = '네트워크 연결을 확인해주세요.';
      } else {
        userFriendlyMessage = '예상치 못한 오류가 발생했습니다. 다시 시도해주세요.';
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
    // 파일 크기에 따른 자동 리사이징
    final pixels = image.width * image.height;
    
    // 10MB 이상: 해상도 30% 감소
    if (originalFileSize > 10 * 1024 * 1024) {
      final newWidth = (image.width * 0.7).round();
      final newHeight = (image.height * 0.7).round();
      return img.copyResize(image, width: newWidth, height: newHeight);
    }
    // 5MB 이상: 해상도 20% 감소
    else if (originalFileSize > 5 * 1024 * 1024) {
      final newWidth = (image.width * 0.8).round();
      final newHeight = (image.height * 0.8).round();
      return img.copyResize(image, width: newWidth, height: newHeight);
    }
    // 2MB 이상: 해상도 10% 감소
    else if (originalFileSize > 2 * 1024 * 1024) {
      final newWidth = (image.width * 0.9).round();
      final newHeight = (image.height * 0.9).round();
      return img.copyResize(image, width: newWidth, height: newHeight);
    }
    // 4K 이상 해상도: 2K로 감소
    else if (pixels > 3840 * 2160) {
      return img.copyResize(image, width: 2560, height: 1440);
    }
    // 그 외에는 원본 유지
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
    // 압축 앱들의 파일명 패턴
    final compressedPatterns = [
      'slimpic_',           // 우리 앱
      'compressed_',        // 일반적인 압축 파일
      'optimized_',         // 최적화된 파일
      'resized_',           // 리사이즈된 파일
      'tinypng_',           // TinyPNG
      'jpegmini_',          // JPEGmini
      'photoshop_save_',    // 포토샵 웹용 저장
      '_compressed',        // 뒤에 붙는 패턴
      '_optimized',
      '_small',
      '_thumb',             // 썸네일
      '_preview',           // 미리보기
    ];
    
    // 파일명에 압축 패턴이 포함되어 있는지 체크
    for (final pattern in compressedPatterns) {
      if (fileName.contains(pattern)) {
        return true;
      }
    }
    
    // 숫자로 끝나는 파일 (예: IMG_1234_1.jpg, photo_2.jpg)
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
    
    // 1. 파일명 패턴으로 압축된 파일 감지
    if (_isCompressedByFileName(fileName)) {
      return _OptimizationResult(
        shouldSkip: true,
        message: '이미 압축된 파일입니다 ($sizeText). 추가 압축이 필요하지 않습니다.',
      );
    }
    
    // 2. 아주 작은 파일 (10KB 이하)
    if (fileSize <= 10 * 1024) {
      return _OptimizationResult(
        shouldSkip: true,
        message: '이미 아주 작은 파일입니다 ($sizeText). 추가 압축이 필요하지 않습니다.',
      );
    }
    
    // 3. 스마트 최적화 권장사항
    CompressionSettings? recommendedSettings;
    
    // HEIC/RAW 파일은 JPEG로 변환 및 압축 권장
    if (['heic', 'heif', 'raw', 'cr2', 'nef', 'arw', 'dng'].contains(format)) {
      recommendedSettings = settings.copyWith(quality: 85); // 고품질 변환
    }
    // 대용량 PNG는 JPEG로 변환 권장
    else if (format == 'png' && fileSize > 2 * 1024 * 1024) {
      recommendedSettings = settings.copyWith(quality: 90); // PNG는 고품질 유지
    }
    // 이미 높은 품질의 JPEG는 적당히 압축
    else if (format == 'jpg' && settings.quality > 85) {
      recommendedSettings = settings.copyWith(quality: 80); // 최적 품질로 조정
    }
    
    return _OptimizationResult(
      shouldSkip: false,
      recommendedSettings: recommendedSettings,
    );
  }

  static CompressionSettings _predictAndAdjustSettings(CompressionSettings settings, int originalSize, String format) {
    // 파일 크기에 따른 동적 조정
    var quality = settings.quality;
    
    // 대용량 파일은 더 적극적으로 압축
    if (originalSize > 5 * 1024 * 1024) { // 5MB 이상
      quality = (quality * 0.9).round(); // 10% 감소
    } else if (originalSize > 2 * 1024 * 1024) { // 2MB 이상
      quality = (quality * 0.95).round(); // 5% 감소
    }
    
    return settings.copyWith(quality: quality.clamp(5, 100));
  }

  static String _getImageFormat(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    switch (extension) {
      // 원본 형식 유지 가능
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
      
      // JPEG 형식들
      case 'jpg':
      case 'jpeg':
      case 'jpe':
      case 'jfif':
        return 'jpg';
      
      // JPEG로 변환하여 압축 효과 확보
      case 'heic':
      case 'heif':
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
      // Android: MediaStore API 사용 (권장 방식)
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
      // 기타 플랫폼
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
      // 갤러리 등록 실패 무시
    }
  }

  static Future<ImageMetadata> _extractImageMetadata(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      print('Reading image file: ${imageFile.path}, size: ${bytes.length} bytes');
      
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        print('Failed to decode image, creating metadata without dimensions');
        // 이미지 디코딩에 실패해도 기본 정보는 제공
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
      
      image.clear(); // 메모리 해제
      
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
        // Android 이외 플랫폼에서는 변환 지원 안 함
        return heicFile;
      }
      
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final success = await _platform.invokeMethod('convertHeic', {
        'inputPath': heicFile.path,
        'outputPath': outputPath,
        'quality': 85, // 고품질 변환
      });
      
      if (success == true) {
        final convertedFile = File(outputPath);
        if (await convertedFile.exists()) {
          return convertedFile;
        }
      }
      
      return heicFile; // 변환 실패 시 원본 반환
    } catch (e) {
      print('HEIC conversion error: $e');
      return heicFile; // 오류 시 원본 반환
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