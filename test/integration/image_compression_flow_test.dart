import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:slimpic/repositories/image_repository.dart';
import 'package:slimpic/providers/image_selection_provider.dart';
import 'package:slimpic/providers/compression_provider.dart';
import 'package:slimpic/providers/settings_provider.dart';
import 'package:slimpic/models/compression_settings.dart';

void main() {
  group('Image Compression Flow Integration Tests', () {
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

    testWidgets('Complete image compression workflow', (WidgetTester tester) async {
      // Given - 설정 준비
      settingsProvider.updateQuality(70);
      expect(settingsProvider.quality, 70);

      // 실제 파일이 없으므로 모의 시나리오로 테스트
      // 실제 환경에서는 테스트용 이미지 파일을 사용해야 함
      
      // Then - 초기 상태 확인
      expect(selectionProvider.state.hasImages, false);
      expect(compressionProvider.state.status, CompressionStatus.idle);
      expect(settingsProvider.isAdvancedMode, false);
    });

    test('Settings provider should maintain state consistency', () {
      // Given
      const initialSettings = CompressionSettings(quality: 80);
      
      // When
      settingsProvider.updateQuality(60);
      settingsProvider.updateTargetWidth(1920);
      settingsProvider.toggleAdvancedMode();
      
      // Then
      expect(settingsProvider.quality, 60);
      expect(settingsProvider.targetWidth, 1920);
      expect(settingsProvider.isAdvancedMode, true);
      
      // When - Reset
      settingsProvider.resetToDefaults();
      
      // Then
      expect(settingsProvider.quality, 80);
      expect(settingsProvider.targetWidth, null);
      expect(settingsProvider.isAdvancedMode, false);
    });

    test('Providers should handle error states correctly', () async {
      // Given - 존재하지 않는 파일
      final nonExistentFile = File('non_existent_test_image.jpg');
      const settings = CompressionSettings(quality: 80);

      // When - 압축 시도
      await compressionProvider.compressImages([nonExistentFile], settings);

      // Then - 에러 상태 확인
      expect(compressionProvider.state.hasError, true);
      expect(compressionProvider.state.errorMessage, isNotNull);

      // When - 에러 클리어
      compressionProvider.clearError();

      // Then - 에러 상태 해제 확인
      expect(compressionProvider.state.hasError, false);
      expect(compressionProvider.state.errorMessage, null);
    });
  });
}