import 'dart:io';
import 'package:flutter/material.dart';
import '../models/compression_settings.dart';
import '../repositories/image_repository.dart';
import '../services/ad_service.dart';
import '../services/image_service.dart';
import '../core/di.dart';
import '../core/error_types.dart';
import '../core/logger.dart';
import '../services/preferences_service.dart';

class AppProvider extends ChangeNotifier {
  AppState _state = const AppState();
  AppState get state => _state;

  final ImageRepository _imageRepository = getIt<ImageRepository>();
  final AdService _adService = getIt<AdService>();
  
  AppProvider() {
    _loadSavedSettings();
  }
  
  Future<void> _loadSavedSettings() async {
    try {
      final savedSettings = await PreferencesService.loadSettings();
      _state = _state.copyWith(settings: savedSettings);
      notifyListeners();
    } catch (e) {
      AppLogger.error('Failed to load saved settings', e);
    }
  }

  void updateSettings(CompressionSettings settings) {
    _state = _state.copyWith(settings: settings);
    PreferencesService.saveSettings(settings); // 설정 저장
    notifyListeners();
  }

  Future<void> pickSingleImage() async {
    try {
      final files = await _imageRepository.pickSingleImage();
      if (files.isNotEmpty) {
        _state = _state.copyWith(
          selectedImages: files,
          compressedImage: null,
          result: null,
          status: CompressionStatus.idle,
        );
        notifyListeners();
        AppLogger.info('Single image selected: ${files.first.path}');
      }
    } on ImagePickerException catch (e) {
      AppLogger.error('Image picker error', e);
      _showError('이미지 선택 실패: ${e.message}');
    } catch (e) {
      AppLogger.error('Unexpected error in pickSingleImage', e);
      _showError('이미지 선택 실패: $e');
    }
  }

  Future<void> pickMultipleImages() async {
    try {
      final files = await _imageRepository.pickMultipleImages();
      if (files.isNotEmpty) {
        _state = _state.copyWith(
          selectedImages: files,
          compressedImage: null,
          result: null,
          status: CompressionStatus.idle,
        );
        notifyListeners();
        AppLogger.info('Multiple images selected: ${files.length} files');
      }
    } on ImagePickerException catch (e) {
      AppLogger.error('Image picker error', e);
      _showError('이미지 선택 실패: ${e.message}');
    } catch (e) {
      AppLogger.error('Unexpected error in pickMultipleImages', e);
      _showError('이미지 선택 실패: $e');
    }
  }

  Future<void> compressImages() async {
    if (_state.selectedImages.isEmpty) {
      _showError('선택된 이미지가 없습니다');
      notifyListeners();
      return;
    }

    _state = _state.copyWith(status: CompressionStatus.compressing);
    notifyListeners();

    try {
      AppLogger.info('Starting compression for ${_state.selectedImages.length} images');
      
      // 이미지 파일 존재 확인
      final validImages = <File>[];
      for (final image in _state.selectedImages) {
        if (await image.exists()) {
          validImages.add(image);
        } else {
          AppLogger.warning('Image file not found: ${image.path}');
        }
      }
      
      if (validImages.isEmpty) {
        _showError('유효한 이미지 파일이 없습니다');
        notifyListeners();
        return;
      }
      
      final result = await _imageRepository.compressImages(
        validImages,
        _state.settings,
      );

      if (result.compressedFiles.isNotEmpty) {
        _state = _state.copyWith(
          status: CompressionStatus.completed,
          compressedImage: result.compressedFiles.first,
          result: result,
          savedImages: [
            ...result.compressedFiles,
            ..._state.savedImages,
          ],
        );
        
        AppLogger.info('Compression completed: ${result.savedPercent}% saved');
        _adService.showInterstitialAd();
      } else {
        _showError('이미지 압축에 실패했습니다. 다른 이미지를 선택해주세요.');
      }
    } on CompressionException catch (e) {
      AppLogger.error('Compression error', e);
      _showError('압축 실패: ${e.message}');
    } catch (e) {
      AppLogger.error('Unexpected error in compressImages', e);
      _showError('압축 실패: $e');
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
    
    if (_state.selectedImages.length == 1) {
      return ImageService.formatFileSize(_state.selectedImages.first.lengthSync());
    } else {
      final totalSize = _state.selectedImages.fold<int>(
        0, 
        (sum, file) => sum + file.lengthSync(),
      );
      return '${_state.selectedImages.length}개 (${ImageService.formatFileSize(totalSize)})';
    }
  }

  String get compressedSizeText {
    if (_state.result == null) return '';
    
    if (_state.result!.compressedFiles.length == 1) {
      return ImageService.formatFileSize(_state.result!.compressedSize);
    } else {
      return '${_state.result!.compressedFiles.length}개 (${ImageService.formatFileSize(_state.result!.compressedSize)})';
    }
  }
}