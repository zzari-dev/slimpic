import 'package:shared_preferences/shared_preferences.dart';
import '../models/compression_settings.dart';

class PreferencesService {
  static const String _qualityKey = 'compression_quality';
  static const String _formatKey = 'output_format';
  static const String _widthKey = 'target_width';
  static const String _heightKey = 'target_height';
  static const String _aspectRatioKey = 'maintain_aspect_ratio';
  static const String _lastUsedPresetKey = 'last_used_preset';

  static Future<void> saveSettings(CompressionSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_qualityKey, settings.quality);
    await prefs.setString(_formatKey, settings.outputFormat);
    await prefs.setBool(_aspectRatioKey, settings.maintainAspectRatio);
    
    if (settings.targetWidth != null) {
      await prefs.setInt(_widthKey, settings.targetWidth!);
    } else {
      await prefs.remove(_widthKey);
    }
    
    if (settings.targetHeight != null) {
      await prefs.setInt(_heightKey, settings.targetHeight!);
    } else {
      await prefs.remove(_heightKey);
    }
  }

  static Future<CompressionSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    return CompressionSettings(
      quality: prefs.getInt(_qualityKey) ?? 80,
      outputFormat: prefs.getString(_formatKey) ?? 'jpg',
      targetWidth: prefs.containsKey(_widthKey) ? prefs.getInt(_widthKey) : null,
      targetHeight: prefs.containsKey(_heightKey) ? prefs.getInt(_heightKey) : null,
      maintainAspectRatio: prefs.getBool(_aspectRatioKey) ?? true,
    );
  }

  static Future<void> saveLastUsedPreset(String presetName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUsedPresetKey, presetName);
  }

  static Future<String?> getLastUsedPreset() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastUsedPresetKey);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}