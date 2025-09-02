import 'package:flutter/material.dart';

class AppConstants {
  // App info
  static const String appTitle = 'SlimPic';
  static const String fontFamily = 'Inter';
  
  // Ad IDs - 환경변수로 관리 권장
  static const String appId = String.fromEnvironment('ADMOB_APP_ID', defaultValue: 'ca-app-pub-3940256099942544~3347511713');
  static const String bannerAdId = String.fromEnvironment('ADMOB_BANNER_ID', defaultValue: 'ca-app-pub-3940256099942544/6300978111');
  static const String bottomBannerAdId = String.fromEnvironment('ADMOB_BOTTOM_BANNER_ID', defaultValue: 'ca-app-pub-3940256099942544/6300978111');
  static const String interstitialAdId = String.fromEnvironment('ADMOB_INTERSTITIAL_ID', defaultValue: 'ca-app-pub-3940256099942544/1033173712');
  static const String appOpenAdId = String.fromEnvironment('ADMOB_APP_OPEN_ID', defaultValue: 'ca-app-pub-3940256099942544/9257395921');

  // File paths
  static const String slimPicFolderName = 'SlimPic';
  static const String dcimFolderName = 'DCIM';
  static const String filePrefix = 'SlimPic_';
  static const String tempFilePrefix = 'temp_heic_';
  static const String methodChannelName = 'co.zzari.slimpic/gallery';

  // Compression settings
  static const int defaultQuality = 80;
  static const int minQuality = 10;
  static const int maxQuality = 100;
  static const int qualityDivisions = 9;
  static const String defaultOutputFormat = 'jpg';

  // UI constants
  static const double cardBorderRadius = 24.0;
  static const double buttonBorderRadius = 20.0;
  static const double iconBorderRadius = 12.0;
  static const double defaultPadding = 24.0;
  static const double smallPadding = 16.0;
  static const double tinyPadding = 8.0;
  static const double buttonHeight = 64.0;
  static const double iconSize = 28.0;
  static const double smallIconSize = 20.0;
  static const double progressIndicatorSize = 24.0;
  static const double gridChildAspectRatio = 0.8;
  static const double previewImageHeight = 200.0;

  // Animation durations
  static const Duration fadeAnimationDuration = Duration(milliseconds: 800);
  static const Duration appOpenAdDelay = Duration(seconds: 1);

  // Colors
  static const int primaryColorValue = 0xFF8B5CF6;
  static const int secondaryColorValue = 0xFFA855F7;
  static const int accentColorValue = 0xFFEC4899;
  static const int backgroundColorValue = 0xFFFAFAFC;

  // Text styles
  static const double bodyFontSize = 16.0;
  static const double buttonFontSize = 17.0;
  static const double smallFontSize = 12.0;
  static const FontWeight semiBoldWeight = FontWeight.w600;
  static const FontWeight boldWeight = FontWeight.w700;

  // Image processing limits
  static const int maxImageDimension = 8192;
  static const int maxFileSizeBytes = 50 * 1024 * 1024;
  static const int minCompressionThreshold = 10 * 1024;
  static const double transparencyThreshold = 0.1;
  static const int maxMultipleImageCount = 10;
}