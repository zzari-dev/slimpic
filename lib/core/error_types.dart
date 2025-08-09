abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);
}

class ImagePickerException extends AppException {
  const ImagePickerException(super.message);
}

class CompressionException extends AppException {
  const CompressionException(super.message);
}