import 'package:flutter_test/flutter_test.dart';
import 'package:slimpic/providers/settings_provider.dart';
import 'package:slimpic/models/compression_settings.dart';

void main() {
  group('SettingsProvider', () {
    late SettingsProvider provider;

    setUp(() {
      provider = SettingsProvider();
    });

    test('should have default settings initially', () {
      // Then
      expect(provider.quality, 80);
      expect(provider.targetWidth, null);
      expect(provider.targetHeight, null);
      expect(provider.maintainAspectRatio, true);
      expect(provider.isAdvancedMode, false);
    });

    test('should update quality when updateQuality is called', () {
      // When
      provider.updateQuality(50);

      // Then
      expect(provider.quality, 50);
    });

    test('should update target width when updateTargetWidth is called', () {
      // When
      provider.updateTargetWidth(1920);

      // Then
      expect(provider.targetWidth, 1920);
    });

    test('should update target height when updateTargetHeight is called', () {
      // When
      provider.updateTargetHeight(1080);

      // Then
      expect(provider.targetHeight, 1080);
    });

    test('should toggle advanced mode when toggleAdvancedMode is called', () {
      // Given
      expect(provider.isAdvancedMode, false);

      // When
      provider.toggleAdvancedMode();

      // Then
      expect(provider.isAdvancedMode, true);

      // When
      provider.toggleAdvancedMode();

      // Then
      expect(provider.isAdvancedMode, false);
    });

    test('should reset to defaults when resetToDefaults is called', () {
      // Given
      provider.updateQuality(50);
      provider.updateTargetWidth(1920);
      provider.toggleAdvancedMode();

      // When
      provider.resetToDefaults();

      // Then
      expect(provider.quality, 80);
      expect(provider.targetWidth, null);
      expect(provider.isAdvancedMode, false);
    });

    test('should update compression settings when updateCompressionSettings is called', () {
      // Given
      const newSettings = CompressionSettings(
        quality: 60,
        targetWidth: 1280,
        targetHeight: 720,
        maintainAspectRatio: false,
      );

      // When
      provider.updateCompressionSettings(newSettings);

      // Then
      expect(provider.quality, 60);
      expect(provider.targetWidth, 1280);
      expect(provider.targetHeight, 720);
      expect(provider.maintainAspectRatio, false);
    });
  });
}