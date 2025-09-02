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
  /// In en, this message translates to:
  /// **'Image Compression'**
  String get imageCompression;

  /// No description provided for @selectImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImage;

  /// No description provided for @compressionGuide.
  ///
  /// In en, this message translates to:
  /// **'Compression Guide'**
  String get compressionGuide;

  /// No description provided for @compressionInfo.
  ///
  /// In en, this message translates to:
  /// **'• Reduce image size and save to DCIM/SlimPic folder\n• Convert HEIC, RAW → JPEG for better compatibility\n• Auto-adjust until smaller than original\n• View compressed images instantly in gallery'**
  String get compressionInfo;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'images'**
  String get images;

  /// No description provided for @compressionReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to Compress'**
  String get compressionReady;

  /// No description provided for @readyInfo.
  ///
  /// In en, this message translates to:
  /// **'• Compressed images will be saved to DCIM/SlimPic folder\n• Auto-adjust until smaller than original size\n• Image quality and size will be optimized'**
  String get readyInfo;

  /// No description provided for @startCompression.
  ///
  /// In en, this message translates to:
  /// **'Start Image Compression'**
  String get startCompression;

  /// No description provided for @compressing.
  ///
  /// In en, this message translates to:
  /// **'Compressing...'**
  String get compressing;

  /// No description provided for @advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get advancedSettings;

  /// No description provided for @compressionQuality.
  ///
  /// In en, this message translates to:
  /// **'Compression Quality'**
  String get compressionQuality;

  /// No description provided for @resolutionAdjust.
  ///
  /// In en, this message translates to:
  /// **'Resolution Adjustment'**
  String get resolutionAdjust;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @original.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get original;

  /// No description provided for @compressed.
  ///
  /// In en, this message translates to:
  /// **'Compressed'**
  String get compressed;

  /// No description provided for @optimized.
  ///
  /// In en, this message translates to:
  /// **'Optimized'**
  String get optimized;

  /// No description provided for @resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolution;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @megapixels.
  ///
  /// In en, this message translates to:
  /// **'Megapixels'**
  String get megapixels;

  /// No description provided for @fileSize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get fileSize;

  /// No description provided for @ratio.
  ///
  /// In en, this message translates to:
  /// **'Ratio'**
  String get ratio;

  /// No description provided for @compressionSummary.
  ///
  /// In en, this message translates to:
  /// **'Compression Summary'**
  String get compressionSummary;

  /// No description provided for @resolutionChanged.
  ///
  /// In en, this message translates to:
  /// **'Resolution Changed'**
  String get resolutionChanged;

  /// No description provided for @formatConversion.
  ///
  /// In en, this message translates to:
  /// **'Format Conversion'**
  String get formatConversion;

  /// No description provided for @sizeSaved.
  ///
  /// In en, this message translates to:
  /// **'Size Saved'**
  String get sizeSaved;

  /// No description provided for @detailedImageInfo.
  ///
  /// In en, this message translates to:
  /// **'Detailed Image Info'**
  String get detailedImageInfo;

  /// No description provided for @originalImage.
  ///
  /// In en, this message translates to:
  /// **'Original Image'**
  String get originalImage;

  /// No description provided for @compressedImage.
  ///
  /// In en, this message translates to:
  /// **'Compressed Image'**
  String get compressedImage;

  /// No description provided for @loadingImageInfo.
  ///
  /// In en, this message translates to:
  /// **'Loading image info...'**
  String get loadingImageInfo;

  /// No description provided for @multipleCompressionComplete.
  ///
  /// In en, this message translates to:
  /// **'Multiple Image Compression Complete'**
  String get multipleCompressionComplete;

  /// No description provided for @totalImages.
  ///
  /// In en, this message translates to:
  /// **'Total Images'**
  String get totalImages;

  /// No description provided for @originalSize.
  ///
  /// In en, this message translates to:
  /// **'Original Size'**
  String get originalSize;

  /// No description provided for @compressedSize.
  ///
  /// In en, this message translates to:
  /// **'Compressed Size'**
  String get compressedSize;

  /// No description provided for @compressedImages.
  ///
  /// In en, this message translates to:
  /// **'Compressed Images'**
  String get compressedImages;

  /// No description provided for @noImagesSelected.
  ///
  /// In en, this message translates to:
  /// **'No images selected.'**
  String get noImagesSelected;

  /// No description provided for @maxImagesExceeded.
  ///
  /// In en, this message translates to:
  /// **'Maximum 5 images can be selected.'**
  String get maxImagesExceeded;

  /// No description provided for @compressionUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred during compression'**
  String get compressionUnexpectedError;

  /// No description provided for @imageAnalysisError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred during image analysis'**
  String get imageAnalysisError;

  /// No description provided for @savedImagesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load saved images'**
  String get savedImagesLoadError;

  /// No description provided for @imageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Image file not found.'**
  String get imageNotFound;

  /// No description provided for @shareImageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Image to share not found.'**
  String get shareImageNotFound;

  /// No description provided for @imageShareError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while sharing the image'**
  String get imageShareError;

  /// No description provided for @resultPreview.
  ///
  /// In en, this message translates to:
  /// **'Result Preview'**
  String get resultPreview;

  /// No description provided for @selectedImages.
  ///
  /// In en, this message translates to:
  /// **'Selected Images'**
  String get selectedImages;

  /// No description provided for @totalSize.
  ///
  /// In en, this message translates to:
  /// **'Total Size'**
  String get totalSize;

  /// No description provided for @originalImageInfo.
  ///
  /// In en, this message translates to:
  /// **'Original Image Info'**
  String get originalImageInfo;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image file is too large (max 50MB)'**
  String get imageTooLarge;

  /// No description provided for @imageCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Corrupted image file'**
  String get imageCorrupted;

  /// No description provided for @unsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format'**
  String get unsupportedFormat;

  /// No description provided for @startNew.
  ///
  /// In en, this message translates to:
  /// **'Start New'**
  String get startNew;

  /// No description provided for @savedImages.
  ///
  /// In en, this message translates to:
  /// **'Saved Images'**
  String get savedImages;

  /// No description provided for @noSavedImages.
  ///
  /// In en, this message translates to:
  /// **'No saved images'**
  String get noSavedImages;

  /// No description provided for @compressToSeeImages.
  ///
  /// In en, this message translates to:
  /// **'Compress images to see them here'**
  String get compressToSeeImages;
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
