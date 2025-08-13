import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'image_selection_provider.dart';
import 'compression_provider.dart';
import 'settings_provider.dart';
import '../core/di.dart';

/// 새로운 구조의 통합 Provider
/// 기존 AppProvider를 대체하며, 분리된 Provider들을 조합하여 사용
class AppProviderV2 extends StatefulWidget {
  final Widget child;

  const AppProviderV2({super.key, required this.child});

  @override
  State<AppProviderV2> createState() => _AppProviderV2State();
}

class _AppProviderV2State extends State<AppProviderV2> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final compressionProvider = getIt<CompressionProvider>();
      compressionProvider.refreshSavedImages();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ImageSelectionProvider>(
          create: (_) => getIt<ImageSelectionProvider>(),
        ),
        ChangeNotifierProvider<CompressionProvider>(
          create: (_) => getIt<CompressionProvider>(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => getIt<SettingsProvider>(),
        ),
      ],
      child: widget.child,
    );
  }
}



/// 기존 AppProvider와의 호환성을 위한 어댑터
class AppProviderAdapter extends ChangeNotifier {
  final ImageSelectionProvider _imageSelection;
  final CompressionProvider _compression;
  final SettingsProvider _settings;

  AppProviderAdapter(this._imageSelection, this._compression, this._settings) {
    _imageSelection.addListener(_notifyListeners);
    _compression.addListener(_notifyListeners);
    _settings.addListener(_notifyListeners);
  }

  void _notifyListeners() {
    notifyListeners();
  }

  @override
  void dispose() {
    _imageSelection.removeListener(_notifyListeners);
    _compression.removeListener(_notifyListeners);
    _settings.removeListener(_notifyListeners);
    super.dispose();
  }

  // 기존 AppProvider 인터페이스 호환성 메서드들
  Future<void> pickSingleImage() => _imageSelection.pickSingleImage();
  // Future<void> pickMultipleImages() => _imageSelection.pickMultipleImages(); // 다중 선택 기능 비활성화
  
  Future<void> compressImages() async {
    if (_imageSelection.state.hasImages) {
      await _compression.compressImages(
        _imageSelection.state.selectedImages,
        _settings.compressionSettings,
      );
    }
  }

  void updateSettings(settings) => _settings.updateCompressionSettings(settings);
  void clearError() {
    _imageSelection.clearError();
    _compression.clearError();
  }

  // 기존 getter들
  String get originalSizeText => _imageSelection.totalSizeText;
  String get compressedSizeText => _compression.compressedSizeText;
  
  // 상태 접근자들
  get state => _LegacyAppState(
    selectedImages: _imageSelection.state.selectedImages,
    compressedImage: _compression.state.compressedImage,
    result: _compression.state.result,
    status: _compression.state.status,
    errorMessage: _compression.state.errorMessage ?? _imageSelection.state.errorMessage,
    selectedImageInfo: _imageSelection.state.selectedImageInfo,
    settings: _settings.compressionSettings,
    savedImages: const [], // 추후 구현
  );
}

/// 기존 AppState와의 호환성을 위한 클래스
class _LegacyAppState {
  final selectedImages;
  final compressedImage;
  final result;
  final status;
  final errorMessage;
  final selectedImageInfo;
  final settings;
  final savedImages;

  _LegacyAppState({
    required this.selectedImages,
    required this.compressedImage,
    required this.result,
    required this.status,
    required this.errorMessage,
    required this.selectedImageInfo,
    required this.settings,
    required this.savedImages,
  });
}