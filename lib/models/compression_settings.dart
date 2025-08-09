import 'dart:io';

class CompressionSettings {
  final int quality;
  final int? targetWidth;
  final int? targetHeight;
  final bool maintainAspectRatio;

  const CompressionSettings({
    this.quality = 80,
    this.targetWidth,
    this.targetHeight,
    this.maintainAspectRatio = true,
  });

  CompressionSettings copyWith({
    int? quality,
    int? targetWidth,
    int? targetHeight,
    bool? maintainAspectRatio,
  }) {
    return CompressionSettings(
      quality: quality ?? this.quality,
      targetWidth: targetWidth ?? this.targetWidth,
      targetHeight: targetHeight ?? this.targetHeight,
      maintainAspectRatio: maintainAspectRatio ?? this.maintainAspectRatio,
    );
  }
}

class ImageMetadata {
  final int width;
  final int height;
  final String format;
  final int fileSize;
  final String fileName;
  final String filePath;
  final DateTime? dateModified;
  final double aspectRatio;
  final String megapixels;

  const ImageMetadata({
    required this.width,
    required this.height,
    required this.format,
    required this.fileSize,
    required this.fileName,
    required this.filePath,
    this.dateModified,
    required this.aspectRatio,
    required this.megapixels,
  });
}

class CompressionResult {
  final List<File> compressedFiles;
  final int originalSize;
  final int compressedSize;
  final int savedPercent;
  final String? errorMessage;
  final ImageMetadata? compressedImageInfo;

  const CompressionResult({
    required this.compressedFiles,
    required this.originalSize,
    required this.compressedSize,
    required this.savedPercent,
    this.errorMessage,
    this.compressedImageInfo,
  });
}

enum CompressionStatus { idle, compressing, completed, error }

class AppState {
  final List<File> selectedImages;
  final File? compressedImage;
  final List<File> savedImages;
  final CompressionSettings settings;
  final CompressionStatus status;
  final String? errorMessage;
  final CompressionResult? result;
  final ImageMetadata? selectedImageInfo;

  const AppState({
    this.selectedImages = const [],
    this.compressedImage,
    this.savedImages = const [],
    this.settings = const CompressionSettings(),
    this.status = CompressionStatus.idle,
    this.errorMessage,
    this.result,
    this.selectedImageInfo,
  });

  AppState copyWith({
    List<File>? selectedImages,
    File? compressedImage,
    List<File>? savedImages,
    CompressionSettings? settings,
    CompressionStatus? status,
    String? errorMessage,
    CompressionResult? result,
    ImageMetadata? selectedImageInfo,
  }) {
    return AppState(
      selectedImages: selectedImages ?? this.selectedImages,
      compressedImage: compressedImage ?? this.compressedImage,
      savedImages: savedImages ?? this.savedImages,
      settings: settings ?? this.settings,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      result: result ?? this.result,
      selectedImageInfo: selectedImageInfo ?? this.selectedImageInfo,
    );
  }
}