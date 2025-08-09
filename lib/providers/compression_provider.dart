import 'dart:io';
import 'package:flutter/material.dart';
import '../models/app_states.dart';
import '../models/compression_settings.dart';
import '../repositories/image_repository.dart';
import '../core/exceptions.dart';
import '../services/analytics_service.dart';
import '../services/ad_service.dart';
import '../core/di.dart';

class CompressionProvider extends ChangeNotifier {
  CompressionState _state = const CompressionState();
  CompressionState get state => _state;

  final ImageRepository _repository;
  final AdService _adService = getIt<AdService>();
  List<File> _savedImages = [];

  CompressionProvider(this._repository) {
    _loadSavedImages();
  }
  
  List<File> get savedImages => _savedImages;
  
  Future<void> _loadSavedImages() async {
    try {
      _savedImages = await _repository.getSavedImages();
      notifyListeners();
    } catch (e) {
      // 저장된 이미지 로드 실패는 무시
      _savedImages = [];
    }
  }
  
  Future<void> refreshSavedImages() async {
    await _loadSavedImages();
  }

  Future<void> compressImages(List<File> images, CompressionSettings settings) async {
    if (images.isEmpty) return;

    _setState(_state.copyWith(
      status: CompressionStatus.compressing,
      errorMessage: null,
      progress: 0.0,
    ));

    try {
      // Analytics - 압축 시작
      if (images.isNotEmpty) {
        final firstImageStat = await images.first.stat();
        AnalyticsService.logCompressionStarted(
          quality: settings.quality,
          format: images.first.path.split('.').last.toUpperCase(),
          originalSize: firstImageStat.size,
        );
      }

      final result = await _repository.compressImages(images, settings);

      if (result.compressedFiles.isNotEmpty) {
        final compressedImageInfo = await _repository.analyzeImage(result.compressedFiles.first);
        final updatedResult = CompressionResult(
          compressedFiles: result.compressedFiles,
          originalSize: result.originalSize,
          compressedSize: result.compressedSize,
          savedPercent: result.savedPercent,
          errorMessage: result.errorMessage,
          compressedImageInfo: compressedImageInfo,
        );

        // 저장된 이미지 목록 업데이트
        _savedImages = [
          ...result.compressedFiles,
          ..._savedImages,
        ];
        
        _setState(_state.copyWith(
          status: CompressionStatus.completed,
          result: updatedResult,
          compressedImage: result.compressedFiles.first,
          progress: 1.0,
        ));

        // Analytics - 압축 완료
        AnalyticsService.logCompressionCompleted(
          originalSize: result.originalSize,
          compressedSize: result.compressedSize,
          savedPercent: result.savedPercent,
          format: compressedImageInfo.format,
        );
        
        // 전면 광고 표시
        _adService.showInterstitialAd();
      } else {
        // 최적화 상태 처리
        _setState(_state.copyWith(
          status: CompressionStatus.completed,
          result: result,
          progress: 1.0,
        ));
      }
    } on AppException catch (e) {
      _setState(_state.copyWith(
        status: CompressionStatus.error,
        errorMessage: e.message,
        progress: 0.0,
      ));
    } catch (e) {
      _setState(_state.copyWith(
        status: CompressionStatus.error,
        errorMessage: '압축 중 예상치 못한 오류가 발생했습니다.',
        progress: 0.0,
      ));
    }
  }

  Future<void> shareCompressedImage() async {
    if (_state.compressedImage == null) return;

    try {
      await _repository.shareImage(_state.compressedImage!);
      AnalyticsService.logImageShared();
    } on AppException catch (e) {
      _setState(_state.copyWith(
        status: CompressionStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  void clearError() {
    _setState(_state.copyWith(
      status: CompressionStatus.idle,
      errorMessage: null,
    ));
  }

  void reset() {
    _setState(const CompressionState());
  }

  void _setState(CompressionState newState) {
    _state = newState;
    notifyListeners();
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