import 'dart:io';
import 'package:flutter/foundation.dart';

class ErrorHandler {
  static void handleError(Object error, StackTrace stackTrace, {String? context}) {
    final errorInfo = {
      'error': error.toString(),
      'context': context ?? 'Unknown',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    if (kDebugMode) {
      print('[${errorInfo['timestamp']}] Error in ${errorInfo['context']}: ${errorInfo['error']}');
      print('StackTrace: $stackTrace');
    }
    
    // 프로덕션에서는 크래시 리포팅 서비스로 전송
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, information: [errorInfo]);
  }

  static String getErrorMessage(Object error) {
    switch (error.runtimeType) {
      case FormatException:
        return '잘못된 파일 형식입니다';
      case FileSystemException:
        final fsError = error as FileSystemException;
        return '파일 시스템 오류: ${fsError.message ?? "알 수 없음"}';
      case OutOfMemoryError:
        return '메모리가 부족합니다. 더 작은 이미지를 선택해주세요';
      case SecurityException:
        return '보안 오류: 허용되지 않는 파일입니다';
      default:
        return '알 수 없는 오류가 발생했습니다: ${error.toString().split(':').first}';
    }
  }
  
  static bool isRecoverableError(Object error) {
    return error is! OutOfMemoryError && error is! SecurityException;
  }
}