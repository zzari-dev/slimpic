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
  const ImageFormatNotSupportedException() 
    : super('지원하지 않는 이미지 형식입니다.', code: 'UNSUPPORTED_FORMAT');
}

class ImageTooLargeException extends ImageException {
  const ImageTooLargeException() 
    : super('이미지 파일이 너무 큽니다. (최대 50MB)', code: 'FILE_TOO_LARGE');
}

class ImageCorruptedException extends ImageException {
  const ImageCorruptedException() 
    : super('손상된 이미지 파일입니다.', code: 'CORRUPTED_FILE');
}

class CompressionFailedException extends CompressionException {
  const CompressionFailedException() 
    : super('이미지 압축에 실패했습니다.', code: 'COMPRESSION_FAILED');
}

class AlreadyOptimizedException extends CompressionException {
  const AlreadyOptimizedException(String details) 
    : super(details, code: 'ALREADY_OPTIMIZED');
}

class InsufficientStorageException extends StorageException {
  const InsufficientStorageException() 
    : super('저장 공간이 부족합니다.', code: 'INSUFFICIENT_STORAGE');
}

class GalleryPermissionException extends PermissionException {
  const GalleryPermissionException() 
    : super('갤러리 접근 권한이 필요합니다.', code: 'GALLERY_PERMISSION');
}

class StoragePermissionException extends PermissionException {
  const StoragePermissionException() 
    : super('저장소 접근 권한이 필요합니다.', code: 'STORAGE_PERMISSION');
}