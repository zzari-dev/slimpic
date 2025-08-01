import 'dart:io';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/foundation.dart';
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
    try {
      // Isolate에서 MethodChannel 사용을 위한 초기화
      BackgroundIsolateBinaryMessenger.ensureInitialized(data.rootIsolateToken);
      
      final compressedFiles = <File>[];
      int totalOriginalSize = 0;
      int totalCompressedSize = 0;

      for (int i = 0; i < data.images.length; i++) {
        try {
          final originalFile = data.images[i];
          final bytes = await originalFile.readAsBytes();
          img.Image? image;

          // HEIC 처리
          final fileName = originalFile.path.toLowerCase();
          if (fileName.endsWith(AppStrings.heicExtension) || fileName.endsWith(AppStrings.heifExtension)) {
            if (Platform.isAndroid) {
              image = await _convertHeicToImage(originalFile, data.settings.quality);
            } else {
              continue; // HEIC는 Android에서만 지원
            }
          } else {
            image = img.decodeImage(bytes);
          }

          if (image != null) {
            // 스마트 압축 결정
            final shouldCompress = _shouldCompressImage(bytes, image, data.settings);
            
            if (!shouldCompress) {
              // 압축하지 않고 원본 복사
              final compressedFile = await _saveCompressedImage(bytes, i, _getOriginalFormat(fileName));
              compressedFiles.add(compressedFile);
              totalOriginalSize += bytes.length;
              totalCompressedSize += bytes.length;
            } else {
              // 해상도 조절
              img.Image processedImage = image;
              if (data.settings.targetWidth != null || data.settings.targetHeight != null) {
                processedImage = _resizeImage(image, data.settings);
              }

              // 압축 및 저장
              final compressedBytes = _encodeImage(processedImage, data.settings);
              
              // 압축 후 용량이 더 커지면 원본 사용
              final finalBytes = compressedBytes.length < bytes.length ? compressedBytes : bytes;
              final finalFormat = compressedBytes.length < bytes.length ? data.settings.outputFormat : _getOriginalFormat(fileName);
              
              final compressedFile = await _saveCompressedImage(finalBytes, i, finalFormat);
              compressedFiles.add(compressedFile);
              totalOriginalSize += bytes.length;
              totalCompressedSize += finalBytes.length;
            }

            // 갤러리에 등록
            if (Platform.isAndroid) {
              await _addToGallery(compressedFiles.last.path);
            }
          }
        } catch (e, stackTrace) {
          // 개별 이미지 처리 실패 시 계속 진행
          if (kDebugMode) {
            print('Failed to process image $i: $e');
            print('StackTrace: $stackTrace');
          }
        }
      }

      final savedPercent = totalOriginalSize > 0 
          ? ((totalOriginalSize - totalCompressedSize) / totalOriginalSize * 100).round()
          : 0;

      data.sendPort.send(CompressionResult(
        compressedFiles: compressedFiles,
        originalSize: totalOriginalSize,
        compressedSize: totalCompressedSize,
        savedPercent: savedPercent,
      ));
    } catch (e) {
      data.sendPort.send(CompressionResult(
        compressedFiles: [],
        originalSize: 0,
        compressedSize: 0,
        savedPercent: 0,
      ));
    }
  }

  static Future<img.Image?> _convertHeicToImage(File heicFile, int quality) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempJpegPath = '${tempDir.path}/temp_heic_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final success = await _platform.invokeMethod(AppStrings.convertHeicMethod, {
        AppStrings.inputPathParameter: heicFile.path,
        AppStrings.outputPathParameter: tempJpegPath,
        AppStrings.qualityParameter: quality,
      });
      
      if (success == true) {
        final tempJpegFile = File(tempJpegPath);
        final tempBytes = await tempJpegFile.readAsBytes();
        final image = img.decodeImage(tempBytes);
        await tempJpegFile.delete();
        return image;
      }
    } catch (e) {
      // HEIC 변환 실패
    }
    return null;
  }

  static img.Image _resizeImage(img.Image image, CompressionSettings settings) {
    if (settings.maintainAspectRatio) {
      if (settings.targetWidth != null) {
        return img.copyResize(image, width: settings.targetWidth!);
      } else if (settings.targetHeight != null) {
        return img.copyResize(image, height: settings.targetHeight!);
      }
    } else {
      return img.copyResize(
        image,
        width: settings.targetWidth ?? image.width,
        height: settings.targetHeight ?? image.height,
      );
    }
    return image;
  }

  static List<int> _encodeImage(img.Image image, CompressionSettings settings) {
    switch (settings.outputFormat) {
      case AppStrings.pngExtension:
        return img.encodePng(image);
      default:
        return img.encodeJpg(image, quality: settings.quality);
    }
  }

  static Future<File> _saveCompressedImage(List<int> bytes, int index, String format) async {
    final File compressedFile;
    
    if (Platform.isAndroid) {
      // Android: Pictures/SlimPic 폴더에 저장
      final appDir = await getExternalStorageDirectory();
      final slimPicDir = Directory('${appDir!.path}/Pictures/SlimPic');
      if (!await slimPicDir.exists()) {
        await slimPicDir.create(recursive: true);
      }
      compressedFile = File('${slimPicDir.path}/${AppConstants.filePrefix}${DateTime.now().millisecondsSinceEpoch}_$index.$format');
    } else {
      // 기타 플랫폼
      final appDir = await getExternalStorageDirectory();
      compressedFile = File('${appDir!.path}/${AppConstants.filePrefix}${DateTime.now().millisecondsSinceEpoch}_$index.$format');
    }
    
    await compressedFile.writeAsBytes(bytes);
    return compressedFile;
  }

  static Future<void> _addToGallery(String filePath) async {
    try {
      await _platform.invokeMethod(AppStrings.addToGalleryMethod, {AppStrings.pathParameter: filePath});
    } catch (e) {
      // 갤러리 등록 실패 무시
    }
  }

  static bool _shouldCompressImage(List<int> bytes, img.Image image, CompressionSettings settings) {
    // 10KB 이하의 작은 이미지는 압축하지 않음
    if (bytes.length < 10 * 1024) return false;
    
    // 이미 작은 해상도는 압축하지 않음
    if (image.width <= 800 && image.height <= 600) return false;
    
    // PNG를 JPEG로 변환할 때 투명도 확인
    if (settings.outputFormat == 'jpg' && image.hasAlpha) {
      // 투명 픽셀이 많으면 압축하지 않음
      int transparentPixels = 0;
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          if (pixel.a < 255) transparentPixels++;
        }
      }
      if (transparentPixels > (image.width * image.height * 0.1)) return false;
    }
    
    return true;
  }
  
  static String _getOriginalFormat(String fileName) {
    if (fileName.endsWith('.png')) return 'png';
    if (fileName.endsWith('.webp')) return 'webp';
    return 'jpg';
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes ${AppStrings.bytesUnit}';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} ${AppStrings.kilobytesUnit}';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${AppStrings.megabytesUnit}';
  }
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