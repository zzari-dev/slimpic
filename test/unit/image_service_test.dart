import 'package:flutter_test/flutter_test.dart';
import 'package:slimpic/services/image_service.dart';

void main() {
  group('ImageService', () {
    test('formatFileSize should format bytes correctly', () {
      expect(ImageService.formatFileSize(500), '500 B');
      expect(ImageService.formatFileSize(1536), '1.5 KB');
      expect(ImageService.formatFileSize(1048576), '1.0 MB');
      expect(ImageService.formatFileSize(2097152), '2.0 MB');
    });
  });
}