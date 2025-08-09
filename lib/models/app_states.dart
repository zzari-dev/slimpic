import 'dart:io';
import 'compression_settings.dart';

// 이미지 선택 상태
class ImageSelectionState {
  final List<File> selectedImages;
  final ImageMetadata? selectedImageInfo;
  final int selectedImageIndex;
  final bool isLoading;
  final String? errorMessage;

  const ImageSelectionState({
    this.selectedImages = const [],
    this.selectedImageInfo,
    this.selectedImageIndex = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  ImageSelectionState copyWith({
    List<File>? selectedImages,
    ImageMetadata? selectedImageInfo,
    int? selectedImageIndex,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ImageSelectionState(
      selectedImages: selectedImages ?? this.selectedImages,
      selectedImageInfo: selectedImageInfo ?? this.selectedImageInfo,
      selectedImageIndex: selectedImageIndex ?? this.selectedImageIndex,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  bool get hasImages => selectedImages.isNotEmpty;
  bool get hasError => errorMessage != null;
}

// 압축 상태
class CompressionState {
  final CompressionStatus status;
  final CompressionResult? result;
  final File? compressedImage;
  final double? progress;
  final String? errorMessage;

  const CompressionState({
    this.status = CompressionStatus.idle,
    this.result,
    this.compressedImage,
    this.progress,
    this.errorMessage,
  });

  CompressionState copyWith({
    CompressionStatus? status,
    CompressionResult? result,
    File? compressedImage,
    double? progress,
    String? errorMessage,
  }) {
    return CompressionState(
      status: status ?? this.status,
      result: result ?? this.result,
      compressedImage: compressedImage ?? this.compressedImage,
      progress: progress ?? this.progress,
      errorMessage: errorMessage,
    );
  }

  bool get isCompressing => status == CompressionStatus.compressing;
  bool get isCompleted => status == CompressionStatus.completed;
  bool get hasError => status == CompressionStatus.error;
  bool get hasResult => result != null;
}

// 설정 상태
class SettingsState {
  final CompressionSettings compressionSettings;
  final bool isAdvancedMode;

  const SettingsState({
    this.compressionSettings = const CompressionSettings(),
    this.isAdvancedMode = false,
  });

  SettingsState copyWith({
    CompressionSettings? compressionSettings,
    bool? isAdvancedMode,
  }) {
    return SettingsState(
      compressionSettings: compressionSettings ?? this.compressionSettings,
      isAdvancedMode: isAdvancedMode ?? this.isAdvancedMode,
    );
  }
}

// 저장된 이미지 상태
class SavedImagesState {
  final List<File> savedImages;
  final bool isLoading;
  final String? errorMessage;

  const SavedImagesState({
    this.savedImages = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SavedImagesState copyWith({
    List<File>? savedImages,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SavedImagesState(
      savedImages: savedImages ?? this.savedImages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  bool get hasImages => savedImages.isNotEmpty;
  bool get hasError => errorMessage != null;
}