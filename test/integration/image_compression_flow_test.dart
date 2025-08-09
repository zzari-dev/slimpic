import 'package:flutter_test/flutter_test.dart';
import 'package:slimpic/repositories/image_repository.dart';
import 'package:slimpic/providers/image_selection_provider.dart';
import 'package:slimpic/providers/compression_provider.dart';
import 'package:slimpic/providers/settings_provider.dart';

void main() {
  group('Provider Integration Tests', () {
    late ImageRepository repository;
    late ImageSelectionProvider selectionProvider;
    late CompressionProvider compressionProvider;
    late SettingsProvider settingsProvider;

    setUp(() {
      repository = ImageRepositoryImpl();
      selectionProvider = ImageSelectionProvider(repository);
      compressionProvider = CompressionProvider(repository);
      settingsProvider = SettingsProvider();
    });

    test('Providers should have correct initial states', () {
      expect(selectionProvider.state.hasImages, false);
      expect(compressionProvider.state.status, CompressionStatus.idle);
      expect(settingsProvider.isAdvancedMode, false);
      expect(settingsProvider.quality, 80);
    });

    test('Settings provider should maintain state consistency', () {
      settingsProvider.updateQuality(60);
      settingsProvider.updateTargetWidth(1920);
      settingsProvider.toggleAdvancedMode();
      
      expect(settingsProvider.quality, 60);
      expect(settingsProvider.targetWidth, 1920);
      expect(settingsProvider.isAdvancedMode, true);
      
      settingsProvider.resetToDefaults();
      
      expect(settingsProvider.quality, 80);
      expect(settingsProvider.targetWidth, null);
      expect(settingsProvider.isAdvancedMode, false);
    });
  });
}