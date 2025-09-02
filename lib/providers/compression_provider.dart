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
      // Ignore saved images load failure
      _savedImages = [];
    }
  }
  
  Future<void> refreshSavedImages() async {
    await _loadSavedImages();
  }

  Future<void> compressImages(List<File> images, CompressionSettings settings) async {
    print('CompressionProvider: Starting compression with ${images.length} images');
    if (images.isEmpty) {
      print('CompressionProvider: No images to compress');
      return;
    }

    print('CompressionProvider: Setting state to compressing');
    _setState(_state.copyWith(
      status: CompressionStatus.compressing,
      errorMessage: null,
      progress: 0.0,
    ));

    try {
      // Analytics - compression started
      if (images.isNotEmpty) {
        final firstImageStat = await images.first.stat();
        AnalyticsService.logCompressionStarted(
          quality: settings.quality,
          format: images.first.path.split('.').last.toUpperCase(),
          originalSize: firstImageStat.size,
        );
      }

      print('CompressionProvider: Calling repository.compressImages');
      final result = await _repository.compressImages(images, settings);
      print('CompressionProvider: Repository returned result with ${result.compressedFiles.length} files');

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

        // Update saved images list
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

        // Analytics - compression completed
        AnalyticsService.logCompressionCompleted(
          originalSize: result.originalSize,
          compressedSize: result.compressedSize,
          savedPercent: result.savedPercent,
          format: compressedImageInfo.format,
        );
        
        // Show interstitial ad
        _adService.showInterstitialAd();
      } else {
        // Handle optimization state
        _setState(_state.copyWith(
          status: CompressionStatus.completed,
          result: result,
          progress: 1.0,
        ));
      }
    } on AppException catch (e) {
      print('CompressionProvider: AppException caught: ${e.message}');
      _setState(_state.copyWith(
        status: CompressionStatus.error,
        errorMessage: e.message,
        progress: 0.0,
      ));
    } catch (e) {
      print('CompressionProvider: Unexpected error: $e');
      _setState(_state.copyWith(
        status: CompressionStatus.error,
        errorMessage: 'An unexpected error occurred during compression.',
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