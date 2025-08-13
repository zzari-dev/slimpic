import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @imageCompression.
  ///
  /// In ko, this message translates to:
  /// **'이미지 압축'**
  String get imageCompression;

  /// No description provided for @selectImage.
  ///
  /// In ko, this message translates to:
  /// **'이미지 선택'**
  String get selectImage;

  /// No description provided for @compressionGuide.
  ///
  /// In ko, this message translates to:
  /// **'이미지 압축 안내'**
  String get compressionGuide;

  /// No description provided for @compressionInfo.
  ///
  /// In ko, this message translates to:
  /// **'• 이미지 크기를 줄여서 DCIM/SlimPic 폴더에 저장\n• HEIC, RAW → JPEG 변환으로 호환성 향상\n• 원본보다 크기가 작아질 때까지 자동 조정\n• 갤러리에서 압축된 이미지 즉시 확인 가능'**
  String get compressionInfo;

  /// No description provided for @selected.
  ///
  /// In ko, this message translates to:
  /// **'선택됨'**
  String get selected;

  /// No description provided for @images.
  ///
  /// In ko, this message translates to:
  /// **'개'**
  String get images;

  /// No description provided for @compressionReady.
  ///
  /// In ko, this message translates to:
  /// **'압축 준비 완료'**
  String get compressionReady;

  /// No description provided for @readyInfo.
  ///
  /// In ko, this message translates to:
  /// **'• 압축된 이미지는 DCIM/SlimPic 폴더에 저장됩니다\n• 원본보다 크기가 작아질 때까지 자동 조정됩니다\n• 이미지 품질과 크기가 최적화됩니다'**
  String get readyInfo;

  /// No description provided for @startCompression.
  ///
  /// In ko, this message translates to:
  /// **'이미지 압축 시작'**
  String get startCompression;

  /// No description provided for @compressing.
  ///
  /// In ko, this message translates to:
  /// **'압축 중...'**
  String get compressing;

  /// No description provided for @advancedSettings.
  ///
  /// In ko, this message translates to:
  /// **'고급 설정'**
  String get advancedSettings;

  /// No description provided for @compressionQuality.
  ///
  /// In ko, this message translates to:
  /// **'압축 품질'**
  String get compressionQuality;

  /// No description provided for @resolutionAdjust.
  ///
  /// In ko, this message translates to:
  /// **'해상도 조절'**
  String get resolutionAdjust;

  /// No description provided for @width.
  ///
  /// In ko, this message translates to:
  /// **'너비'**
  String get width;

  /// No description provided for @height.
  ///
  /// In ko, this message translates to:
  /// **'높이'**
  String get height;

  /// No description provided for @share.
  ///
  /// In ko, this message translates to:
  /// **'공유'**
  String get share;

  /// No description provided for @saved.
  ///
  /// In ko, this message translates to:
  /// **'저장됨'**
  String get saved;

  /// No description provided for @original.
  ///
  /// In ko, this message translates to:
  /// **'원본'**
  String get original;

  /// No description provided for @compressed.
  ///
  /// In ko, this message translates to:
  /// **'압축됨'**
  String get compressed;

  /// No description provided for @optimized.
  ///
  /// In ko, this message translates to:
  /// **'최적화됨'**
  String get optimized;

  /// No description provided for @resolution.
  ///
  /// In ko, this message translates to:
  /// **'해상도'**
  String get resolution;

  /// No description provided for @format.
  ///
  /// In ko, this message translates to:
  /// **'형식'**
  String get format;

  /// No description provided for @megapixels.
  ///
  /// In ko, this message translates to:
  /// **'메가픽셀'**
  String get megapixels;

  /// No description provided for @fileSize.
  ///
  /// In ko, this message translates to:
  /// **'파일크기'**
  String get fileSize;

  /// No description provided for @ratio.
  ///
  /// In ko, this message translates to:
  /// **'비율'**
  String get ratio;

  /// No description provided for @compressionSummary.
  ///
  /// In ko, this message translates to:
  /// **'압축 요약'**
  String get compressionSummary;

  /// No description provided for @resolutionChanged.
  ///
  /// In ko, this message translates to:
  /// **'해상도 변경'**
  String get resolutionChanged;

  /// No description provided for @formatConversion.
  ///
  /// In ko, this message translates to:
  /// **'형식 변환'**
  String get formatConversion;

  /// No description provided for @sizeSaved.
  ///
  /// In ko, this message translates to:
  /// **'크기 절약'**
  String get sizeSaved;

  /// No description provided for @detailedImageInfo.
  ///
  /// In ko, this message translates to:
  /// **'상세 이미지 정보'**
  String get detailedImageInfo;

  /// No description provided for @originalImage.
  ///
  /// In ko, this message translates to:
  /// **'원본 이미지'**
  String get originalImage;

  /// No description provided for @compressedImage.
  ///
  /// In ko, this message translates to:
  /// **'압축된 이미지'**
  String get compressedImage;

  /// No description provided for @loadingImageInfo.
  ///
  /// In ko, this message translates to:
  /// **'이미지 정보를 불러오는 중...'**
  String get loadingImageInfo;

  /// No description provided for @multipleCompressionComplete.
  ///
  /// In ko, this message translates to:
  /// **'다중 이미지 압축 완료'**
  String get multipleCompressionComplete;

  /// No description provided for @totalImages.
  ///
  /// In ko, this message translates to:
  /// **'전체 이미지'**
  String get totalImages;

  /// No description provided for @originalSize.
  ///
  /// In ko, this message translates to:
  /// **'원본 크기'**
  String get originalSize;

  /// No description provided for @compressedSize.
  ///
  /// In ko, this message translates to:
  /// **'압축된 크기'**
  String get compressedSize;

  /// No description provided for @compressedImages.
  ///
  /// In ko, this message translates to:
  /// **'압축된 이미지'**
  String get compressedImages;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
