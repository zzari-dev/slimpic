import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('ko'),
    Locale('en'),
  ];

  static const Map<String, Map<String, String>> _localizedValues = {
    'ko': {
      'imageCompression': '이미지 압축',
      'selectImage': '이미지 선택',
      'compressionGuide': '이미지 압축 안내',
      'compressionInfo': '• 이미지 크기를 줄여서 DCIM/SlimPic 폴더에 저장\n• HEIC, RAW → JPEG 변환으로 호환성 향상\n• 원본보다 크기가 작아질 때까지 자동 조정\n• 갤러리에서 압축된 이미지 즉시 확인 가능',
      'selected': '선택됨',
      'images': '개',
      'compressionReady': '압축 준비 완료',
      'readyInfo': '• 압축된 이미지는 DCIM/SlimPic 폴더에 저장됩니다\n• 원본보다 크기가 작아질 때까지 자동 조정됩니다\n• 이미지 품질과 크기가 최적화됩니다',
      'startCompression': '이미지 압축 시작',
      'compressing': '압축 중...',
      'advancedSettings': '고급 설정',
      'compressionQuality': '압축 품질',
      'resolutionAdjust': '해상도 조절',
      'width': '너비',
      'height': '높이',
      'share': '공유',
      'saved': '저장됨',
      'savedImages': '저장된 이미지',
      'noSavedImages': '저장된 이미지가 없습니다',
      'compressToSeeImages': '이미지를 압축하면 여기에 표시됩니다',
      'original': '원본',
      'compressed': '압축됨',
      'optimized': '최적화됨',
      'detailedImageInfo': '상세 이미지 정보',
      'compressionSummary': '압축 요약',
      'resolutionChanged': '해상도 변경',
      'formatConversion': '형식 변환',
      'sizeSaved': '크기 절약',
      'originalImageInfo': '원본 이미지 정보',
      'multipleCompressionComplete': '다중 이미지 압축 완료',
      'totalImages': '전체 이미지',
      'originalSize': '원본 크기',
      'compressedSize': '압축된 크기',
      'compressedImages': '압축된 이미지',
      'loadingImageInfo': '이미지 정보를 불러오는 중...',
      'resultPreview': '결과 미리보기',
      'selectedImages': '선택된 이미지',
      'totalSize': '총 크기',
      'ratio': '비율',
      'originalImage': '원본 이미지',
      'compressedImage': '압축된 이미지',
      'resolution': '해상도',
      'format': '형식',
      'megapixels': '메가픽셀',
      'fileSize': '파일크기',
      'imageComparison': '이미지 비교',
      'startNew': '새로 시작',
    },
    'en': {
      'imageCompression': 'Image Compression',
      'selectImage': 'Select Image',
      'compressionGuide': 'Compression Guide',
      'compressionInfo': '• Reduce image size and save to DCIM/SlimPic folder\n• Convert HEIC, RAW → JPEG for better compatibility\n• Auto-adjust until smaller than original\n• View compressed images instantly in gallery',
      'selected': 'Selected',
      'images': 'images',
      'compressionReady': 'Ready to Compress',
      'readyInfo': '• Compressed images will be saved to DCIM/SlimPic folder\n• Auto-adjust until smaller than original size\n• Image quality and size will be optimized',
      'startCompression': 'Start Image Compression',
      'compressing': 'Compressing...',
      'advancedSettings': 'Advanced Settings',
      'compressionQuality': 'Compression Quality',
      'resolutionAdjust': 'Resolution Adjustment',
      'width': 'Width',
      'height': 'Height',
      'share': 'Share',
      'saved': 'Saved',
      'savedImages': 'Saved Images',
      'noSavedImages': 'No saved images',
      'compressToSeeImages': 'Compress images to see them here',
      'original': 'Original',
      'compressed': 'Compressed',
      'optimized': 'Optimized',
      'detailedImageInfo': 'Detailed Image Info',
      'compressionSummary': 'Compression Summary',
      'resolutionChanged': 'Resolution Changed',
      'formatConversion': 'Format Conversion',
      'sizeSaved': 'Size Saved',
      'originalImageInfo': 'Original Image Info',
      'multipleCompressionComplete': 'Multiple Image Compression Complete',
      'totalImages': 'Total Images',
      'originalSize': 'Original Size',
      'compressedSize': 'Compressed Size',
      'compressedImages': 'Compressed Images',
      'loadingImageInfo': 'Loading image info...',
      'resultPreview': 'Result Preview',
      'selectedImages': 'Selected Images',
      'totalSize': 'Total Size',
      'ratio': 'Ratio',
      'originalImage': 'Original Image',
      'compressedImage': 'Compressed Image',
      'resolution': 'Resolution',
      'format': 'Format',
      'megapixels': 'Megapixels',
      'fileSize': 'File Size',
      'imageComparison': 'Image Comparison',
      'startNew': 'Start New',
    },
  };

  String get imageCompression => _getValue('imageCompression');
  String get selectImage => _getValue('selectImage');
  String get compressionGuide => _getValue('compressionGuide');
  String get compressionInfo => _getValue('compressionInfo');
  String get selected => _getValue('selected');
  String get images => _getValue('images');
  String get compressionReady => _getValue('compressionReady');
  String get readyInfo => _getValue('readyInfo');
  String get startCompression => _getValue('startCompression');
  String get compressing => _getValue('compressing');
  String get advancedSettings => _getValue('advancedSettings');
  String get compressionQuality => _getValue('compressionQuality');
  String get resolutionAdjust => _getValue('resolutionAdjust');
  String get width => _getValue('width');
  String get height => _getValue('height');
  String get share => _getValue('share');
  String get saved => _getValue('saved');
  String get savedImages => _getValue('savedImages');
  String get noSavedImages => _getValue('noSavedImages');
  String get compressToSeeImages => _getValue('compressToSeeImages');
  String get original => _getValue('original');
  String get compressed => _getValue('compressed');
  String get optimized => _getValue('optimized');
  String get detailedImageInfo => _getValue('detailedImageInfo');
  String get compressionSummary => _getValue('compressionSummary');
  String get resolutionChanged => _getValue('resolutionChanged');
  String get formatConversion => _getValue('formatConversion');
  String get sizeSaved => _getValue('sizeSaved');
  String get originalImageInfo => _getValue('originalImageInfo');
  String get multipleCompressionComplete => _getValue('multipleCompressionComplete');
  String get totalImages => _getValue('totalImages');
  String get originalSize => _getValue('originalSize');
  String get compressedSize => _getValue('compressedSize');
  String get compressedImages => _getValue('compressedImages');
  String get loadingImageInfo => _getValue('loadingImageInfo');
  String get resultPreview => _getValue('resultPreview');
  String get selectedImages => _getValue('selectedImages');
  String get totalSize => _getValue('totalSize');
  String get ratio => _getValue('ratio');
  String get originalImage => _getValue('originalImage');
  String get compressedImage => _getValue('compressedImage');
  String get resolution => _getValue('resolution');
  String get format => _getValue('format');
  String get megapixels => _getValue('megapixels');
  String get fileSize => _getValue('fileSize');
  String get imageComparison => _getValue('imageComparison');
  String get startNew => _getValue('startNew');

  String _getValue(String key) {
    final languageCode = locale.languageCode;
    return _localizedValues[languageCode]?[key] ?? _localizedValues['en']![key]!;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ko', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}