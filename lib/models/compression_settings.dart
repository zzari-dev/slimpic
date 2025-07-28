import 'dart:io';

class CompressionSettings {
  final int quality;
  final String outputFormat;
  final int? targetWidth;
  final int? targetHeight;
  final bool maintainAspectRatio;
  final bool removeExif;
  final bool removeGps;

  const CompressionSettings({
    this.quality = 80,
    this.outputFormat = 'jpg',
    this.targetWidth,
    this.targetHeight,
    this.maintainAspectRatio = true,
    this.removeExif = true,
    this.removeGps = true,
  });

  CompressionSettings copyWith({
    int? quality,
    String? outputFormat,
    int? targetWidth,
    int? targetHeight,
    bool? maintainAspectRatio,
    bool? removeExif,
    bool? removeGps,
  }) {
    return CompressionSettings(
      quality: quality ?? this.quality,
      outputFormat: outputFormat ?? this.outputFormat,
      targetWidth: targetWidth ?? this.targetWidth,
      targetHeight: targetHeight ?? this.targetHeight,
      maintainAspectRatio: maintainAspectRatio ?? this.maintainAspectRatio,
      removeExif: removeExif ?? this.removeExif,
      removeGps: removeGps ?? this.removeGps,
    );
  }
}

class CompressionResult {
  final List<File> compressedFiles;
  final int originalSize;
  final int compressedSize;
  final int savedPercent;

  const CompressionResult({
    required this.compressedFiles,
    required this.originalSize,
    required this.compressedSize,
    required this.savedPercent,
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

  const AppState({
    this.selectedImages = const [],
    this.compressedImage,
    this.savedImages = const [],
    this.settings = const CompressionSettings(),
    this.status = CompressionStatus.idle,
    this.errorMessage,
    this.result,
  });

  AppState copyWith({
    List<File>? selectedImages,
    File? compressedImage,
    List<File>? savedImages,
    CompressionSettings? settings,
    CompressionStatus? status,
    String? errorMessage,
    CompressionResult? result,
  }) {
    return AppState(
      selectedImages: selectedImages ?? this.selectedImages,
      compressedImage: compressedImage ?? this.compressedImage,
      savedImages: savedImages ?? this.savedImages,
      settings: settings ?? this.settings,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      result: result ?? this.result,
    );
  }
}