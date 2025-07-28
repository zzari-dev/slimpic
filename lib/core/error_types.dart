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

class FileSystemException extends AppException {
  const FileSystemException(super.message);
}

class HeicConversionException extends AppException {
  const HeicConversionException(super.message);
}

class UnsupportedFormatException extends AppException {
  const UnsupportedFormatException(super.message);
}