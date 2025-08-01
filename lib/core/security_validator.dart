import 'dart:io';
import 'dart:typed_data';

class SecurityValidator {
  static const List<String> _allowedExtensions = ['jpg', 'jpeg', 'png', 'heic', 'webp'];
  static const int _maxFileSize = 50 * 1024 * 1024; // 50MB
  static const int _minFileSize = 100; // 100 bytes
  
  // 이미지 파일 시그니처 (매직 넘버)
  static const Map<String, List<int>> _fileSignatures = {
    'jpg': [0xFF, 0xD8, 0xFF],
    'jpeg': [0xFF, 0xD8, 0xFF],
    'png': [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
    'webp': [0x52, 0x49, 0x46, 0x46],
    'heic': [0x66, 0x74, 0x79, 0x70, 0x68, 0x65, 0x69, 0x63],
  };

  static bool validateImageFile(File file) {
    try {
      // 파일 존재 확인
      if (!file.existsSync()) return false;
      
      // 파일 크기 확인
      final fileSize = file.lengthSync();
      if (fileSize < _minFileSize || fileSize > _maxFileSize) return false;
      
      // 확장자 확인
      final extension = file.path.split('.').last.toLowerCase();
      if (!_allowedExtensions.contains(extension)) return false;
      
      // 파일 시그니처 확인
      return _validateFileSignature(file, extension);
    } catch (e) {
      return false;
    }
  }
  
  static bool _validateFileSignature(File file, String extension) {
    try {
      final bytes = file.readAsBytesSync();
      final signature = _fileSignatures[extension];
      
      if (signature == null) return false;
      if (bytes.length < signature.length) return false;
      
      // HEIC는 특별 처리 (오프셋 4에서 시작)
      if (extension == 'heic') {
        if (bytes.length < 12) return false;
        final heicSignature = bytes.sublist(4, 12);
        return _compareBytes(heicSignature, signature);
      }
      
      // WEBP는 특별 처리 (RIFF 헤더 확인)
      if (extension == 'webp') {
        if (bytes.length < 12) return false;
        final riffSignature = bytes.sublist(0, 4);
        final webpSignature = bytes.sublist(8, 12);
        return _compareBytes(riffSignature, signature) && 
               _compareBytes(webpSignature, [0x57, 0x45, 0x42, 0x50]);
      }
      
      // 일반 이미지 파일
      final fileSignature = bytes.sublist(0, signature.length);
      return _compareBytes(fileSignature, signature);
    } catch (e) {
      return false;
    }
  }
  
  static bool _compareBytes(List<int> bytes1, List<int> bytes2) {
    if (bytes1.length != bytes2.length) return false;
    for (int i = 0; i < bytes1.length; i++) {
      if (bytes1[i] != bytes2[i]) return false;
    }
    return true;
  }
  
  static String? getSecurityError(File file) {
    if (!file.existsSync()) return '파일이 존재하지 않습니다';
    
    final fileSize = file.lengthSync();
    if (fileSize < _minFileSize) return '파일이 너무 작습니다';
    if (fileSize > _maxFileSize) return '파일이 너무 큽니다 (최대 50MB)';
    
    final extension = file.path.split('.').last.toLowerCase();
    if (!_allowedExtensions.contains(extension)) {
      return '지원하지 않는 파일 형식입니다 (${_allowedExtensions.join(', ')} 만 허용)';
    }
    
    if (!_validateFileSignature(file, extension)) {
      return '파일이 손상되었거나 위험한 파일입니다';
    }
    
    return null;
  }
}