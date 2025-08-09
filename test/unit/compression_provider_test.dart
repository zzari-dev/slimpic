import 'package:flutter_test/flutter_test.dart';
import 'package:slimpic/providers/compression_provider.dart';
import 'package:slimpic/repositories/image_repository.dart';
import 'package:slimpic/models/compression_settings.dart';

void main() {
  group('CompressionProvider', () {
    late CompressionProvider provider;

    setUp(() {
      provider = CompressionProvider(ImageRepositoryImpl());
    });

    test('should have initial idle state', () {
      expect(provider.state.status, CompressionStatus.idle);
      expect(provider.state.hasError, false);
      expect(provider.state.result, null);
    });

    test('should reset state when reset is called', () {
      provider.reset();
      
      expect(provider.state.status, CompressionStatus.idle);
      expect(provider.state.errorMessage, null);
      expect(provider.state.result, null);
    });

    test('should clear error when clearError is called', () {
      provider.clearError();
      
      expect(provider.state.hasError, false);
      expect(provider.state.errorMessage, null);
    });
  });
}