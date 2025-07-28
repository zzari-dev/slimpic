import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/compression_settings.dart';
import '../services/image_service.dart';
import '../services/ad_service.dart';

class AppProvider extends ChangeNotifier {
  AppState _state = const AppState();
  AppState get state => _state;

  final ImagePicker _picker = ImagePicker();
  final AdService _adService = AdService();

  void updateSettings(CompressionSettings settings) {
    _state = _state.copyWith(settings: settings);
    notifyListeners();
  }

  Future<void> pickSingleImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final file = File(pickedFile.path);
        _state = _state.copyWith(
          selectedImages: [file],
          compressedImage: null,
          result: null,
          status: CompressionStatus.idle,
        );
        notifyListeners();
      }
    } catch (e) {
      _showError('이미지 선택 실패: $e');
    }
  }

  Future<void> pickMultipleImages() async {
    try {
      final pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles.isNotEmpty) {
        final files = pickedFiles.map((file) => File(file.path)).toList();
        _state = _state.copyWith(
          selectedImages: files,
          compressedImage: null,
          result: null,
          status: CompressionStatus.idle,
        );
        notifyListeners();
      }
    } catch (e) {
      _showError('이미지 선택 실패: $e');
    }
  }

  Future<void> compressImages() async {
    if (_state.selectedImages.isEmpty) return;

    _state = _state.copyWith(status: CompressionStatus.compressing);
    notifyListeners();

    try {
      final result = await ImageService.compressImages(
        _state.selectedImages,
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
        
        // 전면 광고 표시
        _adService.showInterstitialAd();
      } else {
        _showError('압축할 수 있는 이미지가 없습니다');
      }
    } catch (e) {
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