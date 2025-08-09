import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import '../models/compression_settings.dart';
import '../services/ad_service.dart';
import '../services/image_service.dart';
import '../services/analytics_service.dart';
import '../core/di.dart';
import '../core/logger.dart';

class AppProvider extends ChangeNotifier {
  AppState _state = const AppState();
  AppState get state => _state;

  final AdService _adService = getIt<AdService>();
  final ImagePicker _picker = ImagePicker();

  void updateSettings(CompressionSettings settings) {
    _state = _state.copyWith(settings: settings);
    notifyListeners();
  }

  Future<void> pickSingleImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final file = File(image.path);
        final imageInfo = await _analyzeImage(file);
        
        _state = AppState(
          selectedImages: [file],
          compressedImage: null,
          result: null,
          status: CompressionStatus.idle,
          errorMessage: null,
          selectedImageInfo: imageInfo,
          savedImages: _state.savedImages, // 저장된 이미지는 유지
          settings: _state.settings, // 설정도 유지
        );
        notifyListeners();
        
        // Analytics 이벤트
        AnalyticsService.logImageSelected('gallery');
      }
    } catch (e) {
      String errorMessage;
      if (e.toString().contains('permission')) {
        errorMessage = '갤러리 접근 권한이 필요합니다. 설정에서 권한을 허용해주세요.';
      } else if (e.toString().contains('cancelled')) {
        return; // 사용자가 취소한 경우 에러 메시지 표시 안함
      } else {
        errorMessage = '이미지를 선택할 수 없습니다. 다시 시도해주세요.';
      }
      _showError(errorMessage);
    }
  }

  Future<void> pickMultipleImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        // 5개 초과 시 사용자에게 안내 후 취소
        if (images.length > 5) {
          _showError('최대 5개의 이미지만 선택할 수 있습니다. 다시 선택해주세요.');
          return;
        }
        
        final files = images.map((xFile) => File(xFile.path)).toList();
        
        // 첫 번째 이미지 정보 분석
        final imageInfo = await _analyzeImage(files.first);
        
        _state = AppState(
          selectedImages: files,
          compressedImage: null,
          result: null,
          status: CompressionStatus.idle,
          errorMessage: null,
          selectedImageInfo: imageInfo,
          savedImages: _state.savedImages,
          settings: _state.settings,
        );
        notifyListeners();
        
        // Analytics 이벤트
        AnalyticsService.logImageSelected('gallery_multiple');
      }
    } catch (e) {
      String errorMessage;
      if (e.toString().contains('permission')) {
        errorMessage = '갤러리 접근 권한이 필요합니다. 설정에서 권한을 허용해주세요.';
      } else if (e.toString().contains('cancelled')) {
        return;
      } else {
        errorMessage = '이미지를 선택할 수 없습니다. 다시 시도해주세요.';
      }
      _showError(errorMessage);
    }
  }

  Future<ImageMetadata> _analyzeImage(File file) async {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    final stat = await file.stat();
    
    final width = image?.width ?? 0;
    final height = image?.height ?? 0;
    final aspectRatio = height > 0 ? width / height : 0.0;
    final megapixels = ((width * height) / 1000000).toStringAsFixed(1);
    
    return ImageMetadata(
      width: width,
      height: height,
      format: path.extension(file.path).substring(1).toUpperCase(),
      fileSize: bytes.length,
      fileName: path.basename(file.path),
      filePath: file.path,
      dateModified: stat.modified,
      aspectRatio: aspectRatio,
      megapixels: megapixels,
    );
  }



  Future<void> compressImages() async {
    if (_state.selectedImages.isEmpty) return;

    _state = _state.copyWith(status: CompressionStatus.compressing);
    notifyListeners();
    
    // Analytics - 압축 시작
    if (_state.selectedImageInfo != null) {
      AnalyticsService.logCompressionStarted(
        quality: _state.settings.quality,
        format: _state.selectedImageInfo!.format,
        originalSize: _state.selectedImageInfo!.fileSize,
      );
    }

    try {
      final result = await ImageService.compressImages(
        _state.selectedImages,
        _state.settings,
      );

      if (result.compressedFiles.isNotEmpty) {
        // 압축된 이미지 정보 분석
        final compressedImageInfo = await _analyzeImage(result.compressedFiles.first);
        final updatedResult = CompressionResult(
          compressedFiles: result.compressedFiles,
          originalSize: result.originalSize,
          compressedSize: result.compressedSize,
          savedPercent: result.savedPercent,
          errorMessage: result.errorMessage,
          compressedImageInfo: compressedImageInfo,
        );
        
        // 기존 저장된 이미지 목록에 새로 압축된 모든 파일 추가
        final updatedSavedImages = <File>[
          ...result.compressedFiles,
          ..._state.savedImages,
        ];
        
        _state = _state.copyWith(
          status: CompressionStatus.completed,
          compressedImage: result.compressedFiles.first,
          result: updatedResult,
          savedImages: updatedSavedImages,
        );
        
        // Analytics - 압축 완료
        AnalyticsService.logCompressionCompleted(
          originalSize: result.originalSize,
          compressedSize: result.compressedSize,
          savedPercent: result.savedPercent,
          format: compressedImageInfo.format,
        );
        
        _adService.showInterstitialAd();
      } else {
        // 최적화 상태 메시지 처리
        if (result.errorMessage != null && result.errorMessage!.contains('이미')) {
          _state = _state.copyWith(
            status: CompressionStatus.completed,
            result: result,
          );
        } else {
          _showError(result.errorMessage ?? '압축 실패');
        }
      }
    } catch (e) {
      _showError('압축 실패');
    }

    notifyListeners();
  }

  void _showError(String message) {
    _state = _state.copyWith(
      status: CompressionStatus.error,
      errorMessage: message,
    );
  }

  void clearError() {
    _state = _state.copyWith(
      status: CompressionStatus.idle,
      errorMessage: null,
    );
    notifyListeners();
  }

  String get originalSizeText {
    if (_state.selectedImages.isEmpty) return '';
    final totalSize = _state.selectedImages.fold<int>(
      0, 
      (sum, file) => sum + file.lengthSync(),
    );
    return _formatFileSize(totalSize);
  }

  String get compressedSizeText {
    if (_state.result == null) return '';
    return _formatFileSize(_state.result!.compressedSize);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}