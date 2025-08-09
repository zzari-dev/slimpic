class AppStrings {
  // App info
  static const String appName = 'SlimPic';
  static const String appSubtitle = '이미지 압축';

  // Main screen
  static const String imageSelection = '이미지 선택';
  static const String singleSelection = '단일 선택';
  static const String multipleSelection = '다중 선택';
  static const String selected = '선택됨';
  static const String compressionSettings = '압축 설정';
  static const String outputFormat = '출력 형식';
  static const String compressionQuality = '압축 품질';
  static const String smaller = '작게';
  static const String larger = '크게';
  static const String startCompression = '이미지 압축 시작';
  static const String compressing = '압축 중...';
  static const String resultPreview = '결과 미리보기';
  static const String original = '원본';
  static const String compressed = '압축됨';
  static const String share = '공유';
  static const String saved = '저장됨';

  // Format options
  static const String jpegFormat = 'JPEG (작은 용량)';
  static const String pngFormat = 'PNG (투명 지원)';

  // Saved images screen
  static const String savedImages = '저장된 이미지';
  static const String noSavedImages = '저장된 이미지가 없습니다';
  static const String noSavedImagesDescription = '이미지를 압축하면 여기에 표시됩니다';

  // Success messages
  static const String compressionComplete = '압축 완료!';
  static const String spaceSaved = '용량 절약';
  static const String view = '보기';

  // Error messages
  static const String imageSelectionFailed = '이미지 선택 실패';
  static const String compressionFailed = '압축 실패';
  static const String heicConversionFailed = 'HEIC 변환 실패';
  static const String heicProcessingError = 'HEIC 처리 오류';
  static const String heicAndroidOnly = 'HEIC는 Android에서만 지원됩니다';
  static const String unsupportedImageFormat = '지원되지 않는 이미지 형식';
  static const String noCompressibleImages = '압축할 수 있는 이미지가 없습니다';
  static const String unknownError = '알 수 없는 오류가 발생했습니다';

  // File size units
  static const String bytesUnit = 'B';
  static const String kilobytesUnit = 'KB';
  static const String megabytesUnit = 'MB';
  static const String imagesCount = '개';

  // Method channel methods
  static const String addToGalleryMethod = 'addToGallery';
  static const String convertHeicMethod = 'convertHeic';
  static const String pathParameter = 'path';
  static const String inputPathParameter = 'inputPath';
  static const String outputPathParameter = 'outputPath';
  static const String qualityParameter = 'quality';

  // File extensions
  static const String heicExtension = '.heic';
  static const String heifExtension = '.heif';
  static const String jpgExtension = 'jpg';
  static const String pngExtension = 'png';
  static const String webpExtension = 'webp';
  static const String bmpExtension = 'bmp';
  static const String tiffExtension = 'tiff';
  static const String gifExtension = 'gif';
  
  // 지원되는 파일 형식 목록
  static const List<String> supportedFormats = [
    'jpg', 'jpeg', 'jpe', 'jfif',
    'png',
    'webp',
    'heic', 'heif',
    'bmp', 'dib',
    'tiff', 'tif',
    'gif',
    'ico',
    'raw', 'cr2', 'nef', 'arw', 'dng'
  ];

  // Tooltips
  static const String shareTooltip = '공유';
}