import 'dart:io';
import 'package:flutter/foundation.dart';

class ErrorHandler {
  static void handleError(Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      print('Error: $error');
      print('StackTrace: $stackTrace');
    }
    
    // 프로덕션에서는 크래시 리포팅 서비스로 전송
    // FirebaseCrashlytics.instance.recordError(error, stackTrace);
  }

  static String getErrorMessage(Object error) {
    if (error is FormatException) {
      return '잘못된 파일 형식입니다';
    } else if (error is FileSystemException) {
      return '파일 시스템 오류가 발생했습니다';
    } else if (error is OutOfMemoryError) {
      return '메모리가 부족합니다. 더 작은 이미지를 선택해주세요';
    } else {
      return '알 수 없는 오류가 발생했습니다';
    }
  }
}