abstract class AppException implements Exception {
  final String message;
  final String? code;
  
  const AppException(this.message, {this.code});
  
  @override
  String toString() => message;
}

class ImageException extends AppException {
  const ImageException(super.message, {super.code});
}

class CompressionException extends AppException {
  const CompressionException(super.message, {super.code});
}

class StorageException extends AppException {
  const StorageException(super.message, {super.code});
}

class PermissionException extends AppException {
  const PermissionException(super.message, {super.code});
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

// 구체적인 예외들
class ImageFormatNotSupportedException extends ImageException {
  const ImageFormatNotSupportedException([String? message]) 
    : super(message ?? 'Unsupported image format', code: 'UNSUPPORTED_FORMAT');
}

class ImageTooLargeException extends ImageException {
  const ImageTooLargeException([String? message]) 
    : super(message ?? 'Image file is too large (max 50MB)', code: 'FILE_TOO_LARGE');
}

class ImageCorruptedException extends ImageException {
  const ImageCorruptedException([String? message]) 
    : super(message ?? 'Corrupted image file', code: 'CORRUPTED_FILE');
}

class CompressionFailedException extends CompressionException {
  const CompressionFailedException([String? message]) 
    : super(message ?? 'Image compression failed', code: 'COMPRESSION_FAILED');
}

class AlreadyOptimizedException extends CompressionException {
  const AlreadyOptimizedException(String details) 
    : super(details, code: 'ALREADY_OPTIMIZED');
}

class InsufficientStorageException extends StorageException {
  const InsufficientStorageException([String? message]) 
    : super(message ?? 'Insufficient storage space', code: 'INSUFFICIENT_STORAGE');
}

class GalleryPermissionException extends PermissionException {
  const GalleryPermissionException([String? message]) 
    : super(message ?? 'Gallery access permission required', code: 'GALLERY_PERMISSION');
}

class StoragePermissionException extends PermissionException {
  const StoragePermissionException([String? message]) 
    : super(message ?? 'Storage access permission required', code: 'STORAGE_PERMISSION');
}