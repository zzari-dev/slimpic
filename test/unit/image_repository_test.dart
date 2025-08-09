import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:slimpic/repositories/image_repository.dart';
import 'package:slimpic/core/exceptions.dart';
import 'package:slimpic/models/compression_settings.dart';

void main() {
  group('ImageRepository', () {
    late ImageRepository repository;

    setUp(() {
      repository = ImageRepositoryImpl();
    });

    group('compressImages', () {
      test('should throw CompressionException when no images provided', () async {
        // Given
        final emptyImages = <File>[];
        const settings = CompressionSettings();

        // When & Then
        expect(
          () => repository.compressImages(emptyImages, settings),
          throwsA(isA<CompressionException>()),
        );
      });

      test('should throw CompressionException when more than 5 images provided', () async {
        // Given
        final tooManyImages = List.generate(6, (index) => File('test$index.jpg'));
        const settings = CompressionSettings();

        // When & Then
        expect(
          () => repository.compressImages(tooManyImages, settings),
          throwsA(isA<CompressionException>()),
        );
      });
    });

    group('analyzeImage', () {
      test('should throw ImageException when file does not exist', () async {
        // Given
        final nonExistentFile = File('non_existent.jpg');

        // When & Then
        expect(
          () => repository.analyzeImage(nonExistentFile),
          throwsA(isA<ImageException>()),
        );
      });
    });

    group('shareImage', () {
      test('should throw ImageException when file does not exist', () async {
        // Given
        final nonExistentFile = File('non_existent.jpg');

        // When & Then
        expect(
          () => repository.shareImage(nonExistentFile),
          throwsA(isA<ImageException>()),
        );
      });
    });
  });
}