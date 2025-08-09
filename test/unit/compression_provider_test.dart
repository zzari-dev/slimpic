import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:slimpic/providers/compression_provider.dart';
import 'package:slimpic/repositories/image_repository.dart';
import 'package:slimpic/models/compression_settings.dart';
import 'package:slimpic/core/exceptions.dart';

@GenerateMocks([ImageRepository])
import 'compression_provider_test.mocks.dart';

void main() {
  group('CompressionProvider', () {
    late CompressionProvider provider;
    late MockImageRepository mockRepository;

    setUp(() {
      mockRepository = MockImageRepository();
      provider = CompressionProvider(mockRepository);
    });

    test('should update state to compressing when compression starts', () async {
      // Given
      final images = [File('test.jpg')];
      const settings = CompressionSettings();
      
      when(mockRepository.compressImages(any, any))
          .thenAnswer((_) async => throw const CompressionException('Test error'));

      // When
      final future = provider.compressImages(images, settings);
      
      // Then
      expect(provider.state.isCompressing, true);
      
      await future;
    });

    test('should update state to error when compression fails', () async {
      // Given
      final images = [File('test.jpg')];
      const settings = CompressionSettings();
      const error = CompressionException('Test error');
      
      when(mockRepository.compressImages(any, any))
          .thenThrow(error);

      // When
      await provider.compressImages(images, settings);

      // Then
      expect(provider.state.hasError, true);
      expect(provider.state.errorMessage, 'Test error');
    });

    test('should clear error when clearError is called', () async {
      // Given
      final images = [File('test.jpg')];
      const settings = CompressionSettings();
      
      when(mockRepository.compressImages(any, any))
          .thenThrow(const CompressionException('Test error'));
      
      await provider.compressImages(images, settings);
      expect(provider.state.hasError, true);

      // When
      provider.clearError();

      // Then
      expect(provider.state.hasError, false);
      expect(provider.state.errorMessage, null);
    });

    test('should reset state when reset is called', () async {
      // Given
      final images = [File('test.jpg')];
      const settings = CompressionSettings();
      
      when(mockRepository.compressImages(any, any))
          .thenThrow(const CompressionException('Test error'));
      
      await provider.compressImages(images, settings);

      // When
      provider.reset();

      // Then
      expect(provider.state.status, CompressionStatus.idle);
      expect(provider.state.errorMessage, null);
      expect(provider.state.result, null);
    });
  });
}