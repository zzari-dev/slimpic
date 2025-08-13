import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import '../models/app_states.dart';
import '../models/compression_settings.dart';
import '../repositories/image_repository.dart';
import '../core/exceptions.dart';
import '../services/analytics_service.dart';
import '../core/di.dart';
import 'compression_provider.dart';

class ImageSelectionProvider extends ChangeNotifier {
  ImageSelectionState _state = const ImageSelectionState();
  ImageSelectionState get state => _state;

  final ImageRepository _repository;
  final ImagePicker _picker = ImagePicker();

  ImageSelectionProvider(this._repository);

  Future<void> pickSingleImage() async {
    _setState(_state.copyWith(isLoading: true, errorMessage: null));
    
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final file = File(image.path);
        final imageInfo = await _analyzeImage(file);
        
        _setState(ImageSelectionState(
          selectedImages: [file],
          selectedImageInfo: imageInfo,
          selectedImageIndex: 0,
          isLoading: false,
        ));
        
        AnalyticsService.logImageSelected('gallery');
      } else {
        _setState(_state.copyWith(isLoading: false));
      }
    } on AppException catch (e) {
      _setState(_state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      ));
    } catch (e) {
      _setState(_state.copyWith(
        isLoading: false,
        errorMessage: '이미지를 선택할 수 없습니다. 다시 시도해주세요.',
      ));
    }
  }

  // 다중 선택 기능 비활성화
  // Future<void> pickMultipleImages() async {
  //   _setState(_state.copyWith(isLoading: true, errorMessage: null));
  //   
  //   try {
  //     final List<XFile> images = await _picker.pickMultiImage();
  //     if (images.isNotEmpty) {
  //       if (images.length > 5) {
  //         throw const CompressionException('최대 5개의 이미지만 선택할 수 있습니다.');
  //       }
  //       
  //       final files = images.map((xFile) => File(xFile.path)).toList();
  //       final imageInfo = await _analyzeImage(files.first);
  //       
  //       _setState(ImageSelectionState(
  //         selectedImages: files,
  //         selectedImageInfo: imageInfo,
  //         selectedImageIndex: 0,
  //         isLoading: false,
  //       ));
  //       
  //       AnalyticsService.logImageSelected('gallery_multiple');
  //     } else {
  //       _setState(_state.copyWith(isLoading: false));
  //     }
  //   } on AppException catch (e) {
  //     _setState(_state.copyWith(
  //       isLoading: false,
  //       errorMessage: e.message,
  //     ));
  //   } catch (e) {
  //     _setState(_state.copyWith(
  //       isLoading: false,
  //       errorMessage: '이미지를 선택할 수 없습니다. 다시 시도해주세요.',
  //     ));
  //   }
  // }

  void clearSelection() {
    _setState(const ImageSelectionState());
  }

  void clearError() {
    _setState(_state.copyWith(errorMessage: null));
  }
  
  Future<void> selectImageAtIndex(int index) async {
    if (index >= 0 && index < _state.selectedImages.length) {
      final imageInfo = await _analyzeImage(_state.selectedImages[index]);
      _setState(_state.copyWith(
        selectedImageIndex: index,
        selectedImageInfo: imageInfo,
      ));
    }
  }
  


  Future<ImageMetadata> _analyzeImage(File file) async {
    try {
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
    } catch (e) {
      // 기본값 반환
      final stat = await file.stat();
      return ImageMetadata(
        width: 0,
        height: 0,
        format: path.extension(file.path).substring(1).toUpperCase(),
        fileSize: stat.size,
        fileName: path.basename(file.path),
        filePath: file.path,
        dateModified: stat.modified,
        aspectRatio: 0.0,
        megapixels: '0.0',
      );
    }
  }

  void _setState(ImageSelectionState newState) {
    _state = newState;
    notifyListeners();
  }

  String get totalSizeText {
    if (_state.selectedImages.isEmpty) return '';
    final totalSize = _state.selectedImages.fold<int>(
      0, 
      (sum, file) => sum + file.lengthSync(),
    );
    return _formatFileSize(totalSize);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}