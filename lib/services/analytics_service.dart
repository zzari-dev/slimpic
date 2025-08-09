import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static FirebaseAnalytics? _analytics;
  static FirebaseAnalyticsObserver? _observer;
  static bool _firebaseEnabled = false;
  
  static void setFirebaseEnabled(bool enabled) {
    _firebaseEnabled = enabled;
    if (enabled) {
      _initializeIfNeeded();
    }
  }
  
  static void _initializeIfNeeded() {
    if (!_firebaseEnabled) return;
    
    try {
      _analytics ??= FirebaseAnalytics.instance;
      _observer ??= FirebaseAnalyticsObserver(analytics: _analytics!);
    } catch (e) {
      print('Analytics initialization failed: $e');
      _firebaseEnabled = false;
    }
  }
  
  static FirebaseAnalyticsObserver? get observer {
    if (!_firebaseEnabled) return null;
    _initializeIfNeeded();
    return _observer;
  }

  // 이미지 선택 이벤트
  static Future<void> logImageSelected(String source) async {
    if (!_firebaseEnabled) return;
    
    try {
      _initializeIfNeeded();
      await _analytics?.logEvent(
        name: 'image_selected',
        parameters: {
          'source': source,
        },
      );
    } catch (e) {
      print('Analytics error: $e');
    }
  }

  // 압축 시작 이벤트
  static Future<void> logCompressionStarted({
    required int quality,
    required String format,
    required int originalSize,
  }) async {
    if (!_firebaseEnabled) return;
    
    try {
      _initializeIfNeeded();
      await _analytics?.logEvent(
        name: 'compression_started',
        parameters: {
          'quality': quality,
          'format': format,
          'original_size_kb': (originalSize / 1024).round(),
        },
      );
    } catch (e) {
      print('Analytics error: $e');
    }
  }

  // 압축 완료 이벤트
  static Future<void> logCompressionCompleted({
    required int originalSize,
    required int compressedSize,
    required int savedPercent,
    required String format,
  }) async {
    if (!_firebaseEnabled) return;
    
    try {
      _initializeIfNeeded();
      await _analytics?.logEvent(
        name: 'compression_completed',
        parameters: {
          'original_size_kb': (originalSize / 1024).round(),
          'compressed_size_kb': (compressedSize / 1024).round(),
          'saved_percent': savedPercent,
          'format': format,
        },
      );
    } catch (e) {
      print('Analytics error: $e');
    }
  }

  // 이미지 공유 이벤트
  static Future<void> logImageShared() async {
    if (!_firebaseEnabled) return;
    
    try {
      _initializeIfNeeded();
      await _analytics?.logEvent(name: 'image_shared');
    } catch (e) {
      print('Analytics error: $e');
    }
  }

  // 저장된 이미지 보기 이벤트
  static Future<void> logSavedImagesViewed() async {
    if (!_firebaseEnabled) return;
    
    try {
      _initializeIfNeeded();
      await _analytics?.logEvent(name: 'saved_images_viewed');
    } catch (e) {
      print('Analytics error: $e');
    }
  }
}