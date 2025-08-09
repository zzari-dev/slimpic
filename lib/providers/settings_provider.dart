import 'package:flutter/material.dart';
import '../models/app_states.dart';
import '../models/compression_settings.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsState _state = const SettingsState();
  SettingsState get state => _state;

  void updateCompressionSettings(CompressionSettings settings) {
    _setState(_state.copyWith(compressionSettings: settings));
  }

  void updateQuality(int quality) {
    final newSettings = _state.compressionSettings.copyWith(quality: quality);
    updateCompressionSettings(newSettings);
  }

  void updateTargetWidth(int? width) {
    final newSettings = _state.compressionSettings.copyWith(targetWidth: width);
    updateCompressionSettings(newSettings);
  }

  void updateTargetHeight(int? height) {
    final newSettings = _state.compressionSettings.copyWith(targetHeight: height);
    updateCompressionSettings(newSettings);
  }

  void updateMaintainAspectRatio(bool maintain) {
    final newSettings = _state.compressionSettings.copyWith(maintainAspectRatio: maintain);
    updateCompressionSettings(newSettings);
  }

  void toggleAdvancedMode() {
    _setState(_state.copyWith(isAdvancedMode: !_state.isAdvancedMode));
  }

  void setAdvancedMode(bool isAdvanced) {
    _setState(_state.copyWith(isAdvancedMode: isAdvanced));
  }

  void resetToDefaults() {
    _setState(const SettingsState());
  }

  void _setState(SettingsState newState) {
    _state = newState;
    notifyListeners();
  }

  // 편의 메서드들
  CompressionSettings get compressionSettings => _state.compressionSettings;
  bool get isAdvancedMode => _state.isAdvancedMode;
  int get quality => _state.compressionSettings.quality;
  int? get targetWidth => _state.compressionSettings.targetWidth;
  int? get targetHeight => _state.compressionSettings.targetHeight;
  bool get maintainAspectRatio => _state.compressionSettings.maintainAspectRatio;
}