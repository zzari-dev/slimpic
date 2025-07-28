import 'compression_settings.dart';

enum CompressionPreset {
  social,
  email,
  web,
  print,
  custom,
}

class CompressionPresets {
  static const Map<CompressionPreset, CompressionSettings> presets = {
    CompressionPreset.social: CompressionSettings(
      quality: 75,
      outputFormat: 'jpg',
      targetWidth: 1080,
      maintainAspectRatio: true,
    ),
    CompressionPreset.email: CompressionSettings(
      quality: 60,
      outputFormat: 'jpg',
      targetWidth: 800,
      maintainAspectRatio: true,
    ),
    CompressionPreset.web: CompressionSettings(
      quality: 85,
      outputFormat: 'jpg',
      targetWidth: 1200,
      maintainAspectRatio: true,
    ),
    CompressionPreset.print: CompressionSettings(
      quality: 95,
      outputFormat: 'jpg',
      maintainAspectRatio: true,
    ),
  };

  static String getPresetName(CompressionPreset preset) {
    switch (preset) {
      case CompressionPreset.social:
        return '소셜미디어용';
      case CompressionPreset.email:
        return '이메일용';
      case CompressionPreset.web:
        return '웹용';
      case CompressionPreset.print:
        return '인쇄용';
      case CompressionPreset.custom:
        return '사용자 정의';
    }
  }

  static String getPresetDescription(CompressionPreset preset) {
    switch (preset) {
      case CompressionPreset.social:
        return 'Instagram, 카톡 등에 최적화';
      case CompressionPreset.email:
        return '이메일 첨부용 (용량 제한 고려)';
      case CompressionPreset.web:
        return '웹사이트용 (빠른 로딩)';
      case CompressionPreset.print:
        return '인쇄용 (고품질 유지)';
      case CompressionPreset.custom:
        return '직접 설정';
    }
  }
}