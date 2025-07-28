import 'package:flutter/material.dart';

class AppConstants {
  // App info
  static const String appTitle = 'SlimPic';
  static const String fontFamily = 'Inter';
  
  // Ad IDs
  static const String appId = 'ca-app-pub-7774988787541233~5816758210';
  static const String bannerAdId = 'ca-app-pub-7774988787541233/1068161707';
  static const String bottomBannerAdId = 'ca-app-pub-7774988787541233/5509969596';
  static const String interstitialAdId = 'ca-app-pub-7774988787541233/1752340378';
  static const String appOpenAdId = 'ca-app-pub-7774988787541233/1752340378';

  // File paths
  static const String androidDownloadPath = '/storage/emulated/0/Download';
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
}