import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'ColorSense AI'**
  String get appTitle;

  /// No description provided for @themePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme preview (temporary)'**
  String get themePreviewTitle;

  /// No description provided for @visionProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'My colors'**
  String get visionProfileLabel;

  /// No description provided for @profileNormal.
  ///
  /// In en, this message translates to:
  /// **'Standard colors'**
  String get profileNormal;

  /// No description provided for @profileProtanopia.
  ///
  /// In en, this message translates to:
  /// **'Red is hard to see (Protanopia)'**
  String get profileProtanopia;

  /// No description provided for @profileDeuteranopia.
  ///
  /// In en, this message translates to:
  /// **'Green is hard to see (Deuteranopia)'**
  String get profileDeuteranopia;

  /// No description provided for @profileTritanopia.
  ///
  /// In en, this message translates to:
  /// **'Blue is hard to see (Tritanopia)'**
  String get profileTritanopia;

  /// No description provided for @profileMonochromacy.
  ///
  /// In en, this message translates to:
  /// **'I see mostly grays (Monochromacy)'**
  String get profileMonochromacy;

  /// No description provided for @darkModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkModeLabel;

  /// No description provided for @accentLabel.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentLabel;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentPurple;

  /// No description provided for @sampleCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample card'**
  String get sampleCardTitle;

  /// No description provided for @samplePrimaryText.
  ///
  /// In en, this message translates to:
  /// **'Primary text: easy to read on every theme.'**
  String get samplePrimaryText;

  /// No description provided for @sampleSecondaryText.
  ///
  /// In en, this message translates to:
  /// **'Secondary text: for descriptions and hints.'**
  String get sampleSecondaryText;

  /// No description provided for @sampleLinkText.
  ///
  /// In en, this message translates to:
  /// **'Primary color text'**
  String get sampleLinkText;

  /// No description provided for @buttonEnabled.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get buttonEnabled;

  /// No description provided for @buttonDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled button'**
  String get buttonDisabled;

  /// No description provided for @statusSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusSectionTitle;

  /// No description provided for @statusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get statusSuccess;

  /// No description provided for @statusWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get statusWarning;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get statusError;

  /// No description provided for @tokensSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Color tokens'**
  String get tokensSectionTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @languageThai.
  ///
  /// In en, this message translates to:
  /// **'ไทย'**
  String get languageThai;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @fontScaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get fontScaleLabel;

  /// No description provided for @fontScaleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get fontScaleNormal;

  /// No description provided for @fontScaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontScaleLarge;

  /// No description provided for @fontScaleExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get fontScaleExtraLarge;

  /// No description provided for @screenWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome & language'**
  String get screenWelcome;

  /// No description provided for @screenScreening.
  ///
  /// In en, this message translates to:
  /// **'Find the number'**
  String get screenScreening;

  /// No description provided for @screenVisionProfile.
  ///
  /// In en, this message translates to:
  /// **'My colors'**
  String get screenVisionProfile;

  /// No description provided for @screenDashboard.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get screenDashboard;

  /// No description provided for @screenAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze color'**
  String get screenAnalyze;

  /// No description provided for @screenFood.
  ///
  /// In en, this message translates to:
  /// **'Is it ripe?'**
  String get screenFood;

  /// No description provided for @screenFashion.
  ///
  /// In en, this message translates to:
  /// **'Outfit color matching'**
  String get screenFashion;

  /// No description provided for @screenTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic light helper'**
  String get screenTraffic;

  /// No description provided for @screenHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get screenHistory;

  /// No description provided for @screenSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get screenSettings;

  /// No description provided for @subtitleAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Point the camera and know the color'**
  String get subtitleAnalyze;

  /// No description provided for @subtitleFood.
  ///
  /// In en, this message translates to:
  /// **'See if fruit is ripe and how meat looks'**
  String get subtitleFood;

  /// No description provided for @subtitleFashion.
  ///
  /// In en, this message translates to:
  /// **'Which colors look good together'**
  String get subtitleFashion;

  /// No description provided for @subtitleTraffic.
  ///
  /// In en, this message translates to:
  /// **'Tells you which light is on'**
  String get subtitleTraffic;

  /// No description provided for @subtitleHistory.
  ///
  /// In en, this message translates to:
  /// **'Colors and results you saved'**
  String get subtitleHistory;

  /// No description provided for @subtitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Language, text size, voice, privacy'**
  String get subtitleSettings;

  /// No description provided for @dashboardMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get dashboardMainMenu;

  /// No description provided for @dashboardMoreMenu.
  ///
  /// In en, this message translates to:
  /// **'App info and more'**
  String get dashboardMoreMenu;

  /// No description provided for @dashboardCurrentProfile.
  ///
  /// In en, this message translates to:
  /// **'Vision profile: {profile}'**
  String dashboardCurrentProfile(String profile);

  /// No description provided for @placeholderBody.
  ///
  /// In en, this message translates to:
  /// **'This screen will be built in a later phase.'**
  String get placeholderBody;

  /// No description provided for @disclaimerScreening.
  ///
  /// In en, this message translates to:
  /// **'This only helps you pick colors. It is a basic screening, not a medical diagnosis.'**
  String get disclaimerScreening;

  /// No description provided for @disclaimerFood.
  ///
  /// In en, this message translates to:
  /// **'Results from a photo cannot confirm that food is safe. If in doubt, do not eat it.'**
  String get disclaimerFood;

  /// No description provided for @disclaimerTraffic.
  ///
  /// In en, this message translates to:
  /// **'Use this as an aid only. Always watch your surroundings and the real signals.'**
  String get disclaimerTraffic;

  /// No description provided for @offlineFoodLimitation.
  ///
  /// In en, this message translates to:
  /// **'AI assessment of meat needs the internet. Fruit works offline.'**
  String get offlineFoodLimitation;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Know the colors around you, with words, symbols and sound'**
  String get welcomeTagline;

  /// No description provided for @welcomeChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get welcomeChooseLanguage;

  /// No description provided for @languageThaiFull.
  ///
  /// In en, this message translates to:
  /// **'ภาษาไทย'**
  String get languageThaiFull;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @welcomeScreeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s find the colors that feel best for you'**
  String get welcomeScreeningTitle;

  /// No description provided for @welcomeScreeningBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s eyes see color in their own way. Play a short find-the-number game and the app will suggest colors that may suit you, or just pick them yourself.'**
  String get welcomeScreeningBody;

  /// No description provided for @welcomeDoScreening.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play'**
  String get welcomeDoScreening;

  /// No description provided for @welcomeSkipScreening.
  ///
  /// In en, this message translates to:
  /// **'Not now, I\'ll pick my colors'**
  String get welcomeSkipScreening;

  /// No description provided for @onboardingToProfile.
  ///
  /// In en, this message translates to:
  /// **'Next: choose a vision profile'**
  String get onboardingToProfile;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Start using ColorSense AI'**
  String get onboardingFinish;

  /// No description provided for @visionProfileIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap the one that fits you best. You can change it any time.'**
  String get visionProfileIntro;

  /// No description provided for @visionProfilePreviewDark.
  ///
  /// In en, this message translates to:
  /// **'Preview dark mode'**
  String get visionProfilePreviewDark;

  /// No description provided for @profileNormalDesc.
  ///
  /// In en, this message translates to:
  /// **'I can tell most colors apart'**
  String get profileNormalDesc;

  /// No description provided for @profileProtanopiaDesc.
  ///
  /// In en, this message translates to:
  /// **'Red looks dark, or a bit like green'**
  String get profileProtanopiaDesc;

  /// No description provided for @profileDeuteranopiaDesc.
  ///
  /// In en, this message translates to:
  /// **'Green and red look alike'**
  String get profileDeuteranopiaDesc;

  /// No description provided for @profileTritanopiaDesc.
  ///
  /// In en, this message translates to:
  /// **'Blue and green, or yellow and pink, look alike'**
  String get profileTritanopiaDesc;

  /// No description provided for @profileMonochromacyDesc.
  ///
  /// In en, this message translates to:
  /// **'I see very little color, or only white, gray and black'**
  String get profileMonochromacyDesc;

  /// No description provided for @inUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get inUse;

  /// No description provided for @swatchPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get swatchPrimary;

  /// No description provided for @swatchAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get swatchAccent;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'Point the circle at the color you want, then take a photo.'**
  String get captureHint;

  /// No description provided for @captureCrosshair.
  ///
  /// In en, this message translates to:
  /// **'Aiming circle in the center of the screen'**
  String get captureCrosshair;

  /// No description provided for @captureTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get captureTakePhoto;

  /// No description provided for @captureGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get captureGallery;

  /// No description provided for @captureTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Light: on'**
  String get captureTorchOn;

  /// No description provided for @captureTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Light: off'**
  String get captureTorchOff;

  /// No description provided for @captureZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get captureZoom;

  /// No description provided for @captureZoomValue.
  ///
  /// In en, this message translates to:
  /// **'{value}x'**
  String captureZoomValue(String value);

  /// No description provided for @cameraPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access'**
  String get cameraPermissionTitle;

  /// No description provided for @cameraPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'ColorSense AI uses the camera to analyze and name the colors you point it at. Photos stay on your device unless you choose to share them. You can also pick a photo from your gallery instead.'**
  String get cameraPermissionBody;

  /// No description provided for @cameraPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get cameraPermissionAllow;

  /// No description provided for @cameraPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Camera access is turned off. To use the camera, open Settings and allow Camera for ColorSense AI. You can still pick photos from your gallery.'**
  String get cameraPermissionDeniedBody;

  /// No description provided for @cameraPermissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get cameraPermissionOpenSettings;

  /// No description provided for @cameraPermissionRetry.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get cameraPermissionRetry;

  /// No description provided for @cameraUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera not available'**
  String get cameraUnavailableTitle;

  /// No description provided for @cameraUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened on this device. You can still pick photos from your gallery.'**
  String get cameraUnavailableBody;

  /// No description provided for @photoTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a spot to measure'**
  String get photoTitle;

  /// No description provided for @photoTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the photo to choose the spot to measure.'**
  String get photoTapHint;

  /// No description provided for @photoZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get photoZoomIn;

  /// No description provided for @photoZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get photoZoomOut;

  /// No description provided for @photoZoomReset.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom to show the whole photo'**
  String get photoZoomReset;

  /// No description provided for @photoZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch or double-tap to zoom in for a closer look. Drag to move around the photo.'**
  String get photoZoomHint;

  /// Short zoom level shown on the photo, e.g. 2.5×
  ///
  /// In en, this message translates to:
  /// **'{value}×'**
  String photoZoomValue(String value);

  /// Zoom level read by screen readers
  ///
  /// In en, this message translates to:
  /// **'Zoom {value} times'**
  String photoZoomLevel(String value);

  /// No description provided for @photoMeasured.
  ///
  /// In en, this message translates to:
  /// **'Measured color'**
  String get photoMeasured;

  /// No description provided for @photoRgb.
  ///
  /// In en, this message translates to:
  /// **'RGB {r}, {g}, {b}'**
  String photoRgb(int r, int g, int b);

  /// No description provided for @photoRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get photoRetake;

  /// No description provided for @photoPickAnother.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get photoPickAnother;

  /// No description provided for @photoProcessing.
  ///
  /// In en, this message translates to:
  /// **'Opening photo…'**
  String get photoProcessing;

  /// No description provided for @photoDecodeError.
  ///
  /// In en, this message translates to:
  /// **'This file could not be opened as a photo.'**
  String get photoDecodeError;

  /// No description provided for @resultNearName.
  ///
  /// In en, this message translates to:
  /// **'Close to {name}'**
  String resultNearName(String name);

  /// No description provided for @resultHex.
  ///
  /// In en, this message translates to:
  /// **'HEX {hex}'**
  String resultHex(String hex);

  /// No description provided for @resultConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence ({percent}%)'**
  String resultConfidenceHigh(int percent);

  /// No description provided for @resultConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence ({percent}%)'**
  String resultConfidenceMedium(int percent);

  /// No description provided for @resultConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence ({percent}%)'**
  String resultConfidenceLow(int percent);

  /// No description provided for @resultLowHint.
  ///
  /// In en, this message translates to:
  /// **'Lighting or material may shift the color. Try again in daylight or pick another spot.'**
  String get resultLowHint;

  /// No description provided for @resultOffline.
  ///
  /// In en, this message translates to:
  /// **'Analyzed on this device in {ms} ms'**
  String resultOffline(int ms);

  /// No description provided for @resultAlternativesTitle.
  ///
  /// In en, this message translates to:
  /// **'Other close colors'**
  String get resultAlternativesTitle;

  /// No description provided for @screenAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get screenAbout;

  /// No description provided for @subtitleAbout.
  ///
  /// In en, this message translates to:
  /// **'Sources and credits'**
  String get subtitleAbout;

  /// No description provided for @aboutIntro.
  ///
  /// In en, this message translates to:
  /// **'ColorSense AI helps people with color vision deficiency identify colors with the phone camera. Color analysis runs on this device.'**
  String get aboutIntro;

  /// No description provided for @aboutColorSymTitle.
  ///
  /// In en, this message translates to:
  /// **'ColorSym color symbols'**
  String get aboutColorSymTitle;

  /// No description provided for @aboutColorSymBody.
  ///
  /// In en, this message translates to:
  /// **'Every color name in this app is shown with its ColorSym symbol. ColorSym is a free, open color-identification system created by Chris Eastridge and Luis Francisco (colorsym.com). The symbol shapes are unmodified. The app only matches the line color to the theme and enlarges them to make them easier to see.'**
  String get aboutColorSymBody;

  /// No description provided for @aboutColorSymLicense.
  ///
  /// In en, this message translates to:
  /// **'The symbols are licensed under CC BY-SA 4.0 (© 2026 ColorSym). You may share and adapt them with credit, and any adapted version must be shared under the same license.'**
  String get aboutColorSymLicense;

  /// No description provided for @aboutColorSymShadeNote.
  ///
  /// In en, this message translates to:
  /// **'ColorSym has one symbol per base or combined color and no separate light or dark symbols, so light and dark shades of a color share one symbol. The color name shown beside it gives the shade.'**
  String get aboutColorSymShadeNote;

  /// No description provided for @aboutColorScienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Color science'**
  String get aboutColorScienceTitle;

  /// No description provided for @aboutColorScienceBody.
  ///
  /// In en, this message translates to:
  /// **'Color differences use the CIEDE2000 formula, checked against the test data of Sharma, Wu and Dalal (2005), Color Research & Application 30(1).'**
  String get aboutColorScienceBody;

  /// No description provided for @aboutNotMedical.
  ///
  /// In en, this message translates to:
  /// **'This app helps identify colors. It is not a medical diagnosis.'**
  String get aboutNotMedical;

  /// No description provided for @speakResult.
  ///
  /// In en, this message translates to:
  /// **'This is {name}. {level}'**
  String speakResult(String name, String level);

  /// No description provided for @speakResultNear.
  ///
  /// In en, this message translates to:
  /// **'This looks close to {name}. {level}'**
  String speakResultNear(String name, String level);

  /// No description provided for @confidenceWordHigh.
  ///
  /// In en, this message translates to:
  /// **'I\'m pretty sure.'**
  String get confidenceWordHigh;

  /// No description provided for @confidenceWordMedium.
  ///
  /// In en, this message translates to:
  /// **'I think so.'**
  String get confidenceWordMedium;

  /// No description provided for @confidenceWordLow.
  ///
  /// In en, this message translates to:
  /// **'But I\'m not too sure. Try again in better light.'**
  String get confidenceWordLow;

  /// No description provided for @resultSpeakAgain.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get resultSpeakAgain;

  /// No description provided for @ttsThaiMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'This device has no Thai voice yet'**
  String get ttsThaiMissingTitle;

  /// No description provided for @ttsThaiMissingAndroid.
  ///
  /// In en, this message translates to:
  /// **'To install it: open Settings > System > Languages & input > Text-to-speech output, choose Speech Services by Google, open its settings > Install voice data, then download Thai. Menu names can differ by phone brand.'**
  String get ttsThaiMissingAndroid;

  /// No description provided for @ttsThaiMissingIos.
  ///
  /// In en, this message translates to:
  /// **'To install it: open Settings > Accessibility > Spoken Content > Voices, choose Thai, then download a voice.'**
  String get ttsThaiMissingIos;

  /// No description provided for @ttsHelpDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get ttsHelpDismiss;

  /// No description provided for @ttsEnglishMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'This device has no English voice yet'**
  String get ttsEnglishMissingTitle;

  /// No description provided for @ttsEnglishMissingAndroid.
  ///
  /// In en, this message translates to:
  /// **'To install it: open Settings > System > Languages & input > Text-to-speech output, choose Speech Services by Google, open its settings > Install voice data, then download English (United States). Menu names can differ by phone brand.'**
  String get ttsEnglishMissingAndroid;

  /// No description provided for @ttsEnglishMissingIos.
  ///
  /// In en, this message translates to:
  /// **'To install it: open Settings > Accessibility > Spoken Content > Voices, choose English, then download a voice.'**
  String get ttsEnglishMissingIos;

  /// No description provided for @ttsNoEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'This device has no text-to-speech app'**
  String get ttsNoEngineTitle;

  /// No description provided for @ttsNoEngineAndroid.
  ///
  /// In en, this message translates to:
  /// **'Install Speech Services by Google from the Play Store, then open Settings > System > Languages & input > Text-to-speech output and pick it as the preferred engine. Emulators such as BlueStacks usually do not include one.'**
  String get ttsNoEngineAndroid;

  /// No description provided for @ttsFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing was heard'**
  String get ttsFailedTitle;

  /// No description provided for @ttsFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check that media volume is turned up and the device is not muted, then try Test voice in Settings again. On an emulator such as BlueStacks, also check that the emulator itself is not muted and uses the right speaker on your computer.'**
  String get ttsFailedBody;

  /// No description provided for @voiceCommandButton.
  ///
  /// In en, this message translates to:
  /// **'Voice command'**
  String get voiceCommandButton;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'I\'m listening, go ahead'**
  String get voiceListening;

  /// No description provided for @voiceHeard.
  ///
  /// In en, this message translates to:
  /// **'Heard: “{text}”'**
  String voiceHeard(String text);

  /// No description provided for @voiceNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Oops, I didn\'t catch that. Try saying it again.'**
  String get voiceNotUnderstood;

  /// No description provided for @voiceAvailableCommands.
  ///
  /// In en, this message translates to:
  /// **'Commands you can say'**
  String get voiceAvailableCommands;

  /// No description provided for @voiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t hear anything. Try again.'**
  String get voiceNoSpeech;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice commands are not available. Check microphone permission and speech recognition in your phone settings.'**
  String get voiceUnavailable;

  /// No description provided for @voiceTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get voiceTryAgain;

  /// No description provided for @voiceOnlineNote.
  ///
  /// In en, this message translates to:
  /// **'Some phones recognize Thai speech only when online.'**
  String get voiceOnlineNote;

  /// No description provided for @orbListening.
  ///
  /// In en, this message translates to:
  /// **'I\'m listening… go ahead (tap me to stop)'**
  String get orbListening;

  /// No description provided for @orbHeardNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I heard “{text}” but I\'m not sure what to do. Try something like: {examples}'**
  String orbHeardNotUnderstood(String text, String examples);

  /// No description provided for @orbVoiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t hear anything. Hold me, wait for “Listening…”, then speak close to the mic.'**
  String get orbVoiceNoSpeech;

  /// No description provided for @orbVoiceNoService.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t listen to speech yet. Install or turn on the Google app (Speech Recognition and Synthesis by Google), then try again.'**
  String get orbVoiceNoService;

  /// No description provided for @orbVoiceNoPermission.
  ///
  /// In en, this message translates to:
  /// **'I can\'t use the microphone yet. Allow the microphone for ColorSense AI in your phone settings.'**
  String get orbVoiceNoPermission;

  /// No description provided for @orbVoiceNetwork.
  ///
  /// In en, this message translates to:
  /// **'This phone needs the internet to understand speech. Check your connection, or download the language for offline use, then try again.'**
  String get orbVoiceNetwork;

  /// No description provided for @orbVoiceLanguageMissing.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s speech recognition doesn\'t support the app language yet. Add the language under Settings > System > Languages (or Google app > Voice), then try again.'**
  String get orbVoiceLanguageMissing;

  /// No description provided for @orbVoiceFallback.
  ///
  /// In en, this message translates to:
  /// **'This phone has no Thai speech recognition, so it listened in {locale}. To speak Thai, add Thai under Settings > System > Languages > Speech recognition.'**
  String orbVoiceFallback(String locale);

  /// No description provided for @settingsAutoSpeak.
  ///
  /// In en, this message translates to:
  /// **'Read results aloud automatically'**
  String get settingsAutoSpeak;

  /// No description provided for @settingsSpeechRate.
  ///
  /// In en, this message translates to:
  /// **'Speech rate'**
  String get settingsSpeechRate;

  /// No description provided for @resultSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get resultSave;

  /// No description provided for @resultSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get resultSaved;

  /// No description provided for @lightTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the light like now?'**
  String get lightTitle;

  /// No description provided for @lightButton.
  ///
  /// In en, this message translates to:
  /// **'Light: {name}'**
  String lightButton(String name);

  /// No description provided for @lightButtonSemantics.
  ///
  /// In en, this message translates to:
  /// **'Current light: {name}. Tap to change.'**
  String lightButtonSemantics(String name);

  /// No description provided for @lightNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get lightNormal;

  /// No description provided for @lightNormalHint.
  ///
  /// In en, this message translates to:
  /// **'Use the colors as the camera sees them'**
  String get lightNormalHint;

  /// No description provided for @lightSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get lightSun;

  /// No description provided for @lightSunHint.
  ///
  /// In en, this message translates to:
  /// **'Outdoors in direct sunlight'**
  String get lightSunHint;

  /// No description provided for @lightShade.
  ///
  /// In en, this message translates to:
  /// **'Shade'**
  String get lightShade;

  /// No description provided for @lightShadeHint.
  ///
  /// In en, this message translates to:
  /// **'Under a tree or roof, or a cloudy day'**
  String get lightShadeHint;

  /// No description provided for @lightWarmBulb.
  ///
  /// In en, this message translates to:
  /// **'Orange bulb'**
  String get lightWarmBulb;

  /// No description provided for @lightWarmBulbHint.
  ///
  /// In en, this message translates to:
  /// **'Orange-looking lights at home or in restaurants'**
  String get lightWarmBulbHint;

  /// No description provided for @lightWhiteBulb.
  ///
  /// In en, this message translates to:
  /// **'White bulb'**
  String get lightWhiteBulb;

  /// No description provided for @lightWhiteBulbHint.
  ///
  /// In en, this message translates to:
  /// **'Classroom, office or convenience store lights'**
  String get lightWhiteBulbHint;

  /// No description provided for @whiteRefStart.
  ///
  /// In en, this message translates to:
  /// **'Compare with white in the photo (more accurate)'**
  String get whiteRefStart;

  /// No description provided for @whiteRefHint.
  ///
  /// In en, this message translates to:
  /// **'Use this when the photo has something you know is white, such as paper.'**
  String get whiteRefHint;

  /// No description provided for @whiteRefPick.
  ///
  /// In en, this message translates to:
  /// **'Tap something white in the photo, such as paper.'**
  String get whiteRefPick;

  /// No description provided for @whiteRefCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get whiteRefCancel;

  /// No description provided for @whiteRefClear.
  ///
  /// In en, this message translates to:
  /// **'Stop comparing with white'**
  String get whiteRefClear;

  /// No description provided for @whiteRefApplied.
  ///
  /// In en, this message translates to:
  /// **'The color name allows for the lighting. HEX and RGB are the real values from the photo.'**
  String get whiteRefApplied;

  /// No description provided for @whiteRefRejected.
  ///
  /// In en, this message translates to:
  /// **'This spot is too dark or too colorful. Try another white spot.'**
  String get whiteRefRejected;

  /// No description provided for @resultSaveImage.
  ///
  /// In en, this message translates to:
  /// **'Also save the photo'**
  String get resultSaveImage;

  /// No description provided for @resultSaveImageHint.
  ///
  /// In en, this message translates to:
  /// **'The photo stays on this device only.'**
  String get resultSaveImageHint;

  /// No description provided for @resultSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get resultSaveError;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by color name or type'**
  String get historySearchHint;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No history yet. Tap Save on a result to keep it here.'**
  String get historyEmpty;

  /// No description provided for @historyNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search.'**
  String get historyNoMatch;

  /// No description provided for @historyDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get historyDeleteAll;

  /// No description provided for @historyDeleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all history?'**
  String get historyDeleteAllTitle;

  /// No description provided for @historyDeleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All saved results and photos will be removed from this device. This cannot be undone.'**
  String get historyDeleteAllBody;

  /// No description provided for @historyDeleteOne.
  ///
  /// In en, this message translates to:
  /// **'Delete this item'**
  String get historyDeleteOne;

  /// No description provided for @historyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get historyDeleteTitle;

  /// No description provided for @historyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The result and its photo (if any) will be removed from this device. This cannot be undone.'**
  String get historyDeleteBody;

  /// No description provided for @historyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get historyDelete;

  /// No description provided for @historyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get historyCancel;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get historyDeleted;

  /// No description provided for @historyHasPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get historyHasPhoto;

  /// No description provided for @historySwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left on an item, or use its delete button, to remove it.'**
  String get historySwipeHint;

  /// No description provided for @screeningIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick setup'**
  String get screeningIntroTitle;

  /// No description provided for @screeningTipBrightness.
  ///
  /// In en, this message translates to:
  /// **'Turn screen brightness up high'**
  String get screeningTipBrightness;

  /// No description provided for @screeningTipFilter.
  ///
  /// In en, this message translates to:
  /// **'Turn off Night Light / Night Shift, eye comfort mode and any system color filters'**
  String get screeningTipFilter;

  /// No description provided for @screeningTipDistance.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone about 40 cm from your eyes in good light'**
  String get screeningTipDistance;

  /// No description provided for @screeningTipGlasses.
  ///
  /// In en, this message translates to:
  /// **'If you usually wear glasses, keep them on'**
  String get screeningTipGlasses;

  /// No description provided for @screeningTipAnswer.
  ///
  /// In en, this message translates to:
  /// **'There are {count} pictures, each with one number. If you don\'t see one, just tap \"No number\". There are no wrong answers'**
  String screeningTipAnswer(int count);

  /// No description provided for @screeningAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'These plates are generated by the app. Their accuracy has not been clinically validated, and colors differ between screens.'**
  String get screeningAccuracyNote;

  /// No description provided for @screeningStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get screeningStart;

  /// No description provided for @screeningSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip and pick my colors'**
  String get screeningSkip;

  /// No description provided for @screeningProgress.
  ///
  /// In en, this message translates to:
  /// **'Picture {current} of {total}'**
  String screeningProgress(int current, int total);

  /// No description provided for @screeningQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which number do you see?'**
  String get screeningQuestion;

  /// No description provided for @screeningCantSee.
  ///
  /// In en, this message translates to:
  /// **'No number'**
  String get screeningCantSee;

  /// No description provided for @screeningPlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Colored dot picture {current}'**
  String screeningPlateLabel(int current);

  /// No description provided for @screeningAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer {digit}'**
  String screeningAnswerLabel(int digit);

  /// No description provided for @screeningResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Colors that may suit you'**
  String get screeningResultTitle;

  /// No description provided for @screeningScore.
  ///
  /// In en, this message translates to:
  /// **'You read {correct} of {total} numbers'**
  String screeningScore(int correct, int total);

  /// No description provided for @screeningOutcomeNone.
  ///
  /// In en, this message translates to:
  /// **'You told these colors apart easily. The standard colors should work well'**
  String get screeningOutcomeNone;

  /// No description provided for @screeningOutcomeRedGreen.
  ///
  /// In en, this message translates to:
  /// **'Red and green may look close to each other for you. The app has colors that make them easier to tell apart'**
  String get screeningOutcomeRedGreen;

  /// No description provided for @screeningOutcomeRedGreenUnclear.
  ///
  /// In en, this message translates to:
  /// **'There are two color sets for red and green. Try both and keep the one that feels better.'**
  String get screeningOutcomeRedGreenUnclear;

  /// No description provided for @screeningOutcomeBlueYellow.
  ///
  /// In en, this message translates to:
  /// **'Blue and yellow may look close to each other for you. The app has colors that make them easier to tell apart'**
  String get screeningOutcomeBlueYellow;

  /// No description provided for @screeningOutcomeBroad.
  ///
  /// In en, this message translates to:
  /// **'Several colors may look close to each other for you. The app can use brightness and shapes to help'**
  String get screeningOutcomeBroad;

  /// No description provided for @screeningOutcomeInconclusive.
  ///
  /// In en, this message translates to:
  /// **'No suggestion this time. Turn the brightness up, turn off color filters and play again.'**
  String get screeningOutcomeInconclusive;

  /// No description provided for @screeningSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested colors: {profile}'**
  String screeningSuggested(String profile);

  /// No description provided for @screeningSeeDoctor.
  ///
  /// In en, this message translates to:
  /// **'To know more about your color vision, an eye doctor can do a full check'**
  String get screeningSeeDoctor;

  /// No description provided for @screeningUseProfile.
  ///
  /// In en, this message translates to:
  /// **'Use these colors'**
  String get screeningUseProfile;

  /// No description provided for @screeningChooseSelf.
  ///
  /// In en, this message translates to:
  /// **'I\'ll pick myself'**
  String get screeningChooseSelf;

  /// No description provided for @screeningRetry.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get screeningRetry;

  /// No description provided for @screeningApplied.
  ///
  /// In en, this message translates to:
  /// **'Switched to {profile}'**
  String screeningApplied(String profile);

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsSectionDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsSectionDisplay;

  /// No description provided for @settingsSectionSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSectionSound;

  /// No description provided for @settingsSectionAi.
  ///
  /// In en, this message translates to:
  /// **'AI analysis'**
  String get settingsSectionAi;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get settingsThemeMode;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @settingsProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'See descriptions and color samples'**
  String get settingsProfileDetails;

  /// No description provided for @settingsGradientTheme.
  ///
  /// In en, this message translates to:
  /// **'Experimental theme: Gradient'**
  String get settingsGradientTheme;

  /// No description provided for @settingsGradientThemeHint.
  ///
  /// In en, this message translates to:
  /// **'Rounded cards, with gradient buttons, tabs, sliders and charts that follow your vision profile. All text stays readable (contrast at least 4.5:1)'**
  String get settingsGradientThemeHint;

  /// No description provided for @settingsGradientThemeActiveNote.
  ///
  /// In en, this message translates to:
  /// **'While the experimental theme is on, its gradients follow your vision profile and the light/dark mode you chose, and this theme\'s accent replaces your chosen accent. Status colors stay the same as your vision profile\'s usual theme'**
  String get settingsGradientThemeActiveNote;

  /// No description provided for @settingsAccentNormalOnly.
  ///
  /// In en, this message translates to:
  /// **'Accent color can be chosen with \"Standard colors\"'**
  String get settingsAccentNormalOnly;

  /// No description provided for @settingsSpeechRateSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get settingsSpeechRateSlow;

  /// No description provided for @settingsSpeechRateFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get settingsSpeechRateFast;

  /// No description provided for @settingsTestSpeech.
  ///
  /// In en, this message translates to:
  /// **'Test voice'**
  String get settingsTestSpeech;

  /// No description provided for @settingsTestSpeechSample.
  ///
  /// In en, this message translates to:
  /// **'Hi, it\'s Inky! Does this voice sound nice? This is red. I\'m pretty sure.'**
  String get settingsTestSpeechSample;

  /// No description provided for @aiModeOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get aiModeOffline;

  /// No description provided for @aiModeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get aiModeOnline;

  /// No description provided for @aiModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get aiModeAuto;

  /// No description provided for @aiModeOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Analyzes on this device only. Photos never leave it.'**
  String get aiModeOfflineHint;

  /// No description provided for @aiModeOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Sends photos to a server for analysis. Needs internet.'**
  String get aiModeOnlineHint;

  /// No description provided for @aiModeAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Uses online when internet is available, otherwise offline.'**
  String get aiModeAutoHint;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsMetrics.
  ///
  /// In en, this message translates to:
  /// **'Collect usage metrics'**
  String get settingsMetrics;

  /// No description provided for @settingsMetricsHint.
  ///
  /// In en, this message translates to:
  /// **'Counts usage and processing time. Kept on this device only, no photos.'**
  String get settingsMetricsHint;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Data policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsDeleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete all history'**
  String get settingsDeleteHistory;

  /// No description provided for @settingsDeleteHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Removes saved results and photos. Settings stay.'**
  String get settingsDeleteHistoryHint;

  /// No description provided for @settingsHistoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'All history deleted'**
  String get settingsHistoryDeleted;

  /// No description provided for @settingsWipeAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all data and start over'**
  String get settingsWipeAll;

  /// No description provided for @settingsWipeAllHint.
  ///
  /// In en, this message translates to:
  /// **'Returns the app to a fresh install'**
  String get settingsWipeAllHint;

  /// No description provided for @wipeStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get wipeStep1Title;

  /// No description provided for @wipeStep1Body.
  ///
  /// In en, this message translates to:
  /// **'This removes history, saved photos, screening results, settings and all other app data on this device, then starts again from the welcome screen.'**
  String get wipeStep1Body;

  /// No description provided for @wipeStep1Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get wipeStep1Continue;

  /// No description provided for @wipeStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Final confirmation'**
  String get wipeStep2Title;

  /// No description provided for @wipeStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Deleted data cannot be recovered. Delete everything?'**
  String get wipeStep2Body;

  /// No description provided for @wipeStep2Confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get wipeStep2Confirm;

  /// No description provided for @wipeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the data. Please try again.'**
  String get wipeFailed;

  /// No description provided for @screenPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data policy'**
  String get screenPrivacy;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'ColorSense AI is designed to keep your data on your device.'**
  String get privacyIntro;

  /// No description provided for @privacyWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'What we store'**
  String get privacyWhatTitle;

  /// No description provided for @privacyWhatBody.
  ///
  /// In en, this message translates to:
  /// **'• Settings such as language, theme and text size\n• History you choose to save: color values, color names and times\n• Photos, only when \"Also save the photo\" is on\n• Color vision screening results\n• A random user ID created on the device, with no name, email or phone number\n• Usage metrics, only when turned on in Settings'**
  String get privacyWhatBody;

  /// No description provided for @privacyWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where it is stored'**
  String get privacyWhereTitle;

  /// No description provided for @privacyWhereBody.
  ///
  /// In en, this message translates to:
  /// **'Everything is kept in the app\'s own storage on this device: an SQLite database, key-value settings and the app\'s photo folder. The AI server token and a random device code for online mode go in the system\'s secure storage. Android automatic backup is turned off for this app. On iOS, app data may be included in your device backup (iCloud or computer) if you have it turned on.'**
  String get privacyWhereBody;

  /// No description provided for @privacySendTitle.
  ///
  /// In en, this message translates to:
  /// **'When anything leaves the device'**
  String get privacySendTitle;

  /// No description provided for @privacySendBody.
  ///
  /// In en, this message translates to:
  /// **'• By default colors are analyzed on the device, and no photos or history are sent anywhere\n• Photos are sent out only if you choose the online or automatic AI mode and allow it on the consent screen: a reduced copy goes to the app\'s server on Cloudflare, which passes it to Anthropic\'s Claude for analysis. The app\'s server keeps neither photos nor results\n• The statistics CSV leaves the device only when you export it yourself\n• Voice commands use the phone\'s speech recognition (Google or Apple), which may process audio on that provider\'s servers\n• Spoken results use the phone\'s text-to-speech. If you pick an online voice in Settings, the text being read is sent to that voice\'s provider'**
  String get privacySendBody;

  /// No description provided for @privacyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'How to delete it'**
  String get privacyDeleteTitle;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'• Delete single items in History (swipe or tap delete). Their photos are deleted too\n• Settings > Delete all history\n• Settings > Delete all data and start over: removes everything above\n• Uninstall the app: the system removes all of its data'**
  String get privacyDeleteBody;

  /// No description provided for @orbName.
  ///
  /// In en, this message translates to:
  /// **'Inky, the CS Orb'**
  String get orbName;

  /// No description provided for @orbSemantics.
  ///
  /// In en, this message translates to:
  /// **'Inky, the CS Orb: {state}'**
  String orbSemantics(String state);

  /// No description provided for @orbHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to chat or open shortcuts. Long-press to give a voice command.'**
  String get orbHint;

  /// No description provided for @orbStateIdle.
  ///
  /// In en, this message translates to:
  /// **'Ready to help'**
  String get orbStateIdle;

  /// No description provided for @orbStateListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get orbStateListening;

  /// No description provided for @orbStateProcessing.
  ///
  /// In en, this message translates to:
  /// **'Let me think…'**
  String get orbStateProcessing;

  /// No description provided for @orbStateSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking…'**
  String get orbStateSpeaking;

  /// No description provided for @orbStateOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get orbStateOffline;

  /// No description provided for @orbStateError.
  ///
  /// In en, this message translates to:
  /// **'A little problem'**
  String get orbStateError;

  /// No description provided for @orbOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'No internet. Color analysis works on the device as usual, but voice commands may not work.'**
  String get orbOfflineHint;

  /// No description provided for @orbShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'What can I do for you?'**
  String get orbShortcutsTitle;

  /// No description provided for @orbShortcutAnalyze.
  ///
  /// In en, this message translates to:
  /// **'What color is it?'**
  String get orbShortcutAnalyze;

  /// No description provided for @orbShortcutSpeakLast.
  ///
  /// In en, this message translates to:
  /// **'Hear the last color'**
  String get orbShortcutSpeakLast;

  /// No description provided for @orbShortcutHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get orbShortcutHistory;

  /// No description provided for @orbShortcutSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get orbShortcutSettings;

  /// No description provided for @orbShortcutVoice.
  ///
  /// In en, this message translates to:
  /// **'Long-press Inky to give a voice command. Drag Inky elsewhere if it covers a button.'**
  String get orbShortcutVoice;

  /// No description provided for @orbNoResult.
  ///
  /// In en, this message translates to:
  /// **'There\'s no color to read yet. Try checking a color first.'**
  String get orbNoResult;

  /// No description provided for @orbLastSaved.
  ///
  /// In en, this message translates to:
  /// **'The last one you saved is {name}'**
  String orbLastSaved(String name);

  /// No description provided for @orbNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t catch that. Try something like: {examples}'**
  String orbNotUnderstood(String examples);

  /// No description provided for @orbVoiceMissing.
  ///
  /// In en, this message translates to:
  /// **'No Thai voice on this phone yet. See Settings > Sound > Test voice for how to install it.'**
  String get orbVoiceMissing;

  /// No description provided for @fashionTitle.
  ///
  /// In en, this message translates to:
  /// **'Outfit color match'**
  String get fashionTitle;

  /// No description provided for @fashionModeDominant.
  ///
  /// In en, this message translates to:
  /// **'Using the main color in the center box. Tap the photo to pick a spot yourself.'**
  String get fashionModeDominant;

  /// No description provided for @fashionModePoint.
  ///
  /// In en, this message translates to:
  /// **'Using the color at the spot you tapped'**
  String get fashionModePoint;

  /// No description provided for @fashionUseDominant.
  ///
  /// In en, this message translates to:
  /// **'Use center main color'**
  String get fashionUseDominant;

  /// No description provided for @fashionGarmentColor.
  ///
  /// In en, this message translates to:
  /// **'Clothing color'**
  String get fashionGarmentColor;

  /// No description provided for @fashionMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Colors that go well'**
  String get fashionMatchesTitle;

  /// No description provided for @fashionRuleNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutrals'**
  String get fashionRuleNeutral;

  /// No description provided for @fashionRuleNeutralWhy.
  ///
  /// In en, this message translates to:
  /// **'White, grey, black, navy and beige go with every color. These differ most in lightness, so they stand out clearly.'**
  String get fashionRuleNeutralWhy;

  /// No description provided for @fashionRuleComplementary.
  ///
  /// In en, this message translates to:
  /// **'Complementary'**
  String get fashionRuleComplementary;

  /// No description provided for @fashionRuleComplementaryWhy.
  ///
  /// In en, this message translates to:
  /// **'Opposite on the color wheel, so both colors stand out. Best as a small accent.'**
  String get fashionRuleComplementaryWhy;

  /// No description provided for @fashionRuleAnalogous.
  ///
  /// In en, this message translates to:
  /// **'Analogous'**
  String get fashionRuleAnalogous;

  /// No description provided for @fashionRuleAnalogousWhy.
  ///
  /// In en, this message translates to:
  /// **'Next to each other on the color wheel, so they blend calmly.'**
  String get fashionRuleAnalogousWhy;

  /// No description provided for @fashionRuleMonochromatic.
  ///
  /// In en, this message translates to:
  /// **'Same tone'**
  String get fashionRuleMonochromatic;

  /// No description provided for @fashionRuleMonochromaticWhy.
  ///
  /// In en, this message translates to:
  /// **'The same color, lighter or darker. Looks tidy and coordinated.'**
  String get fashionRuleMonochromaticWhy;

  /// No description provided for @fashionRuleAccent.
  ///
  /// In en, this message translates to:
  /// **'Bright accent'**
  String get fashionRuleAccent;

  /// No description provided for @fashionRuleAccentWhy.
  ///
  /// In en, this message translates to:
  /// **'The clothing is a neutral, so almost any bright color works as one accent.'**
  String get fashionRuleAccentWhy;

  /// No description provided for @fashionNote.
  ///
  /// In en, this message translates to:
  /// **'Suggestions follow color theory rules. They are a guide only; your own taste matters most.'**
  String get fashionNote;

  /// No description provided for @trafficTitle.
  ///
  /// In en, this message translates to:
  /// **'Traffic assistant result'**
  String get trafficTitle;

  /// No description provided for @trafficHint.
  ///
  /// In en, this message translates to:
  /// **'Aim the small box at the lit lamp, or at the curb stripes, then take a photo.'**
  String get trafficHint;

  /// No description provided for @trafficAim.
  ///
  /// In en, this message translates to:
  /// **'Aiming box in the center'**
  String get trafficAim;

  /// No description provided for @trafficTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the photo to move the aiming box'**
  String get trafficTapHint;

  /// No description provided for @trafficModeSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal light'**
  String get trafficModeSignal;

  /// No description provided for @trafficModeCurb.
  ///
  /// In en, this message translates to:
  /// **'Curb marking'**
  String get trafficModeCurb;

  /// No description provided for @trafficRedLight.
  ///
  /// In en, this message translates to:
  /// **'Red light'**
  String get trafficRedLight;

  /// No description provided for @trafficYellowLight.
  ///
  /// In en, this message translates to:
  /// **'Yellow light'**
  String get trafficYellowLight;

  /// No description provided for @trafficGreenLight.
  ///
  /// In en, this message translates to:
  /// **'Green light'**
  String get trafficGreenLight;

  /// No description provided for @trafficUnknownLight.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read the light'**
  String get trafficUnknownLight;

  /// No description provided for @trafficRedAction.
  ///
  /// In en, this message translates to:
  /// **'STOP'**
  String get trafficRedAction;

  /// No description provided for @trafficYellowAction.
  ///
  /// In en, this message translates to:
  /// **'CAUTION'**
  String get trafficYellowAction;

  /// No description provided for @trafficGreenAction.
  ///
  /// In en, this message translates to:
  /// **'GO'**
  String get trafficGreenAction;

  /// No description provided for @trafficUnknownAction.
  ///
  /// In en, this message translates to:
  /// **'NOT SURE'**
  String get trafficUnknownAction;

  /// No description provided for @trafficUnknownHelp.
  ///
  /// In en, this message translates to:
  /// **'Don\'t rely on this result. Fill the box with the lit lamp and try again.'**
  String get trafficUnknownHelp;

  /// No description provided for @trafficPositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Usual lamp position'**
  String get trafficPositionTitle;

  /// No description provided for @trafficPositionTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get trafficPositionTop;

  /// No description provided for @trafficPositionMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get trafficPositionMiddle;

  /// No description provided for @trafficPositionBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get trafficPositionBottom;

  /// No description provided for @trafficPositionRed.
  ///
  /// In en, this message translates to:
  /// **'Top lamp (on horizontal signals, usually the leftmost)'**
  String get trafficPositionRed;

  /// No description provided for @trafficPositionYellow.
  ///
  /// In en, this message translates to:
  /// **'Middle lamp'**
  String get trafficPositionYellow;

  /// No description provided for @trafficPositionGreen.
  ///
  /// In en, this message translates to:
  /// **'Bottom lamp (on horizontal signals, usually the rightmost)'**
  String get trafficPositionGreen;

  /// No description provided for @trafficConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence {percent}%'**
  String trafficConfidence(int percent);

  /// No description provided for @trafficColorsFound.
  ///
  /// In en, this message translates to:
  /// **'Colors found'**
  String get trafficColorsFound;

  /// No description provided for @trafficSpoken.
  ///
  /// In en, this message translates to:
  /// **'{result}. {action}. Remember to always check the real signal too.'**
  String trafficSpoken(String result, String action);

  /// No description provided for @curbRedWhite.
  ///
  /// In en, this message translates to:
  /// **'Red and white curb'**
  String get curbRedWhite;

  /// No description provided for @curbRedWhiteMeaning.
  ///
  /// In en, this message translates to:
  /// **'No stopping or parking of any kind, including picking up or dropping off.'**
  String get curbRedWhiteMeaning;

  /// No description provided for @curbYellowWhite.
  ///
  /// In en, this message translates to:
  /// **'Yellow and white curb'**
  String get curbYellowWhite;

  /// No description provided for @curbYellowWhiteMeaning.
  ///
  /// In en, this message translates to:
  /// **'No parking, but a brief stop to pick up or drop off is allowed. Common at bus stops.'**
  String get curbYellowWhiteMeaning;

  /// No description provided for @curbBlackWhite.
  ///
  /// In en, this message translates to:
  /// **'Black and white curb'**
  String get curbBlackWhite;

  /// No description provided for @curbBlackWhiteMeaning.
  ///
  /// In en, this message translates to:
  /// **'Makes the curb or an obstacle easier to see. Parking is allowed if no sign forbids it; park close to the curb.'**
  String get curbBlackWhiteMeaning;

  /// No description provided for @curbYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow curb or line'**
  String get curbYellow;

  /// No description provided for @curbYellowMeaning.
  ///
  /// In en, this message translates to:
  /// **'Often divides traffic directions or marks a restriction. Check nearby signs.'**
  String get curbYellowMeaning;

  /// No description provided for @curbUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get curbUnknown;

  /// No description provided for @curbUnknownMeaning.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the stripes. Aim the box over several stripes of the curb and try again.'**
  String get curbUnknownMeaning;

  /// No description provided for @curbReference.
  ///
  /// In en, this message translates to:
  /// **'Reference information based on Thai traffic rules only. Signs, other markings and officers on site always take priority.'**
  String get curbReference;

  /// No description provided for @foodPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the food first'**
  String get foodPickTitle;

  /// No description provided for @foodPickHint.
  ///
  /// In en, this message translates to:
  /// **'Each food uses its own color rules'**
  String get foodPickHint;

  /// No description provided for @foodHint.
  ///
  /// In en, this message translates to:
  /// **'Aim the box at the {food} so its surface fills the box in good light, then take a photo.'**
  String foodHint(String food);

  /// No description provided for @foodAim.
  ///
  /// In en, this message translates to:
  /// **'Aiming box in the center'**
  String get foodAim;

  /// No description provided for @foodTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the photo to move the box'**
  String get foodTapHint;

  /// No description provided for @foodResultTitle.
  ///
  /// In en, this message translates to:
  /// **'{food} result'**
  String foodResultTitle(String food);

  /// No description provided for @foodStageUnripe.
  ///
  /// In en, this message translates to:
  /// **'Unripe'**
  String get foodStageUnripe;

  /// No description provided for @foodStageRipening.
  ///
  /// In en, this message translates to:
  /// **'Ripening'**
  String get foodStageRipening;

  /// No description provided for @foodStageRipe.
  ///
  /// In en, this message translates to:
  /// **'Ripe'**
  String get foodStageRipe;

  /// No description provided for @foodStageOverripe.
  ///
  /// In en, this message translates to:
  /// **'Overripe'**
  String get foodStageOverripe;

  /// No description provided for @foodStageUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get foodStageUnknown;

  /// No description provided for @foodUnknownHelp.
  ///
  /// In en, this message translates to:
  /// **'The colors in the box don\'t match the {food} rules. Aim the box on the skin in good light and try again.'**
  String foodUnknownHelp(String food);

  /// No description provided for @foodConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence {percent}%'**
  String foodConfidence(int percent);

  /// No description provided for @foodBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on the skin colors in the box'**
  String get foodBasedOn;

  /// No description provided for @foodRuleMin.
  ///
  /// In en, this message translates to:
  /// **'Rule for this stage: {colors} at least {percent}%'**
  String foodRuleMin(String colors, int percent);

  /// No description provided for @foodRuleMax.
  ///
  /// In en, this message translates to:
  /// **'and {colors} at most {percent}%'**
  String foodRuleMax(String colors, int percent);

  /// No description provided for @foodOtherColors.
  ///
  /// In en, this message translates to:
  /// **'Other colors not used {percent}%'**
  String foodOtherColors(int percent);

  /// No description provided for @meatMeasured.
  ///
  /// In en, this message translates to:
  /// **'Measured color (for reference)'**
  String get meatMeasured;

  /// No description provided for @meatCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check these yourself'**
  String get meatCheckTitle;

  /// No description provided for @meatCheckSmell.
  ///
  /// In en, this message translates to:
  /// **'Smell: there should be no sour, musty or sharp unusual smell.'**
  String get meatCheckSmell;

  /// No description provided for @meatCheckSlime.
  ///
  /// In en, this message translates to:
  /// **'Texture: it should not feel sticky or slimy; the meat should spring back when pressed.'**
  String get meatCheckSlime;

  /// No description provided for @meatCheckExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date: check the label; don\'t eat it after that date.'**
  String get meatCheckExpiry;

  /// No description provided for @meatCheckStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage: it should stay in the fridge or freezer, not at room temperature for long.'**
  String get meatCheckStorage;

  /// No description provided for @meatCheckColor.
  ///
  /// In en, this message translates to:
  /// **'Color: if it looks different from usual, dull, darkened or has odd spots, don\'t eat it.'**
  String get meatCheckColor;

  /// No description provided for @meatOnlineLater.
  ///
  /// In en, this message translates to:
  /// **'Online AI assessment will come in a later version, when online mode is on.'**
  String get meatOnlineLater;

  /// No description provided for @foodSpokenMeat.
  ///
  /// In en, this message translates to:
  /// **'No freshness level for this {food}. It measures as {color}. Check the smell, texture, expiry date and storage yourself.'**
  String foodSpokenMeat(String food, String color);

  /// No description provided for @metricsConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep usage statistics on this device?'**
  String get metricsConsentTitle;

  /// No description provided for @metricsConsentBody.
  ///
  /// In en, this message translates to:
  /// **'This helps measure how fast and accurate the app is. Only processing times, how often each feature is used, whether voice commands worked, and a rough device model are kept.\n\nNo photos, spoken words or personal details are kept. The data stays on this device unless you export a CSV yourself, and you can turn it off any time in Settings.'**
  String get metricsConsentBody;

  /// No description provided for @metricsConsentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get metricsConsentAllow;

  /// No description provided for @metricsConsentDeny.
  ///
  /// In en, this message translates to:
  /// **'Don\'t allow'**
  String get metricsConsentDeny;

  /// No description provided for @settingsUsageStats.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics'**
  String get settingsUsageStats;

  /// No description provided for @settingsUsageStatsHint.
  ///
  /// In en, this message translates to:
  /// **'Analysis times, counts and CSV export'**
  String get settingsUsageStatsHint;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics'**
  String get statsTitle;

  /// No description provided for @statsOffNotice.
  ///
  /// In en, this message translates to:
  /// **'Statistics are off. Nothing new is recorded.'**
  String get statsOffNotice;

  /// No description provided for @statsOnNotice.
  ///
  /// In en, this message translates to:
  /// **'Statistics are kept on this device, with no photos, spoken words or personal details.'**
  String get statsOnNotice;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No statistics yet'**
  String get statsEmpty;

  /// No description provided for @statsTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis time'**
  String get statsTimingTitle;

  /// No description provided for @statsTimingRow.
  ///
  /// In en, this message translates to:
  /// **'{count} times · mean {mean} ms · median {median} ms · max {max} ms'**
  String statsTimingRow(int count, String mean, String median, int max);

  /// No description provided for @statsSuccessRow.
  ///
  /// In en, this message translates to:
  /// **'{success} of {count} succeeded'**
  String statsSuccessRow(int success, int count);

  /// No description provided for @statsFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Times each feature was opened'**
  String get statsFeatureTitle;

  /// No description provided for @statsTimes.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String statsTimes(int count);

  /// No description provided for @statsVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice commands'**
  String get statsVoiceTitle;

  /// No description provided for @statsVoiceRate.
  ///
  /// In en, this message translates to:
  /// **'{success} of {total} succeeded ({percent}%)'**
  String statsVoiceRate(int success, int total, int percent);

  /// No description provided for @statsVoiceNone.
  ///
  /// In en, this message translates to:
  /// **'No voice commands yet'**
  String get statsVoiceNone;

  /// No description provided for @statsOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Other use'**
  String get statsOtherTitle;

  /// No description provided for @statsAppOpens.
  ///
  /// In en, this message translates to:
  /// **'App opened {count} times'**
  String statsAppOpens(int count);

  /// No description provided for @statsOrbUses.
  ///
  /// In en, this message translates to:
  /// **'CS Orb used {count} times'**
  String statsOrbUses(int count);

  /// No description provided for @statsProfileChanges.
  ///
  /// In en, this message translates to:
  /// **'Vision profile changed {count} times'**
  String statsProfileChanges(int count);

  /// No description provided for @statsDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Device (rough details)'**
  String get statsDeviceTitle;

  /// No description provided for @statsDeviceRam.
  ///
  /// In en, this message translates to:
  /// **'About {ram} GB RAM'**
  String statsDeviceRam(int ram);

  /// No description provided for @statsDeviceUnknown.
  ///
  /// In en, this message translates to:
  /// **'No device details yet'**
  String get statsDeviceUnknown;

  /// No description provided for @statsFeatureCurb.
  ///
  /// In en, this message translates to:
  /// **'Curb marking'**
  String get statsFeatureCurb;

  /// No description provided for @statsExport.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get statsExport;

  /// No description provided for @statsExportHint.
  ///
  /// In en, this message translates to:
  /// **'You choose where it goes, using your phone\'s share menu.'**
  String get statsExportHint;

  /// No description provided for @statsExportSubject.
  ///
  /// In en, this message translates to:
  /// **'ColorSense AI usage statistics'**
  String get statsExportSubject;

  /// No description provided for @statsExportError.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get statsExportError;

  /// No description provided for @statsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear statistics'**
  String get statsClear;

  /// No description provided for @statsClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all statistics?'**
  String get statsClearTitle;

  /// No description provided for @statsClearBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes all analysis times and usage events. Your analysis history is kept. This can\'t be undone.'**
  String get statsClearBody;

  /// No description provided for @statsCleared.
  ///
  /// In en, this message translates to:
  /// **'Statistics cleared'**
  String get statsCleared;

  /// No description provided for @aiModeNote.
  ///
  /// In en, this message translates to:
  /// **'Color values (HEX/RGB) are always measured on this device. Online mode adds the object type and a description. You\'ll be asked before the first photo is sent, and if sending fails the offline result is used.'**
  String get aiModeNote;

  /// No description provided for @onlineConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send photos for online analysis?'**
  String get onlineConsentTitle;

  /// No description provided for @onlineConsentIntro.
  ///
  /// In en, this message translates to:
  /// **'The mode you chose sends photos to an AI that describes what is in them. Please read this before you decide.'**
  String get onlineConsentIntro;

  /// No description provided for @onlineConsentWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the photo goes'**
  String get onlineConsentWhereTitle;

  /// No description provided for @onlineConsentWhereBody.
  ///
  /// In en, this message translates to:
  /// **'Over an encrypted connection to the app\'s server ({host}) on Cloudflare, which passes it to Anthropic\'s Claude for analysis.'**
  String onlineConsentWhereBody(String host);

  /// No description provided for @onlineConsentWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'What is sent'**
  String get onlineConsentWhatTitle;

  /// No description provided for @onlineConsentWhatBody.
  ///
  /// In en, this message translates to:
  /// **'Only a reduced copy (longest side up to 768 pixels) of the photo being analyzed, the feature name, the language and a random device code used for rate limiting. No name, account or location.'**
  String get onlineConsentWhatBody;

  /// No description provided for @onlineConsentKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos are not kept on the server'**
  String get onlineConsentKeepTitle;

  /// No description provided for @onlineConsentKeepBody.
  ///
  /// In en, this message translates to:
  /// **'The app\'s server uses the photo only to answer that request and keeps neither the photo nor the result. Anthropic processes it under Anthropic\'s data policy.'**
  String get onlineConsentKeepBody;

  /// No description provided for @onlineConsentColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Colors are still measured on the device'**
  String get onlineConsentColorsTitle;

  /// No description provided for @onlineConsentColorsBody.
  ///
  /// In en, this message translates to:
  /// **'The HEX/RGB values shown always come from measuring pixels on the device. The AI only adds the object type and a description.'**
  String get onlineConsentColorsBody;

  /// No description provided for @onlineConsentChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your choice'**
  String get onlineConsentChoiceTitle;

  /// No description provided for @onlineConsentChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t allow it, the app switches back to offline mode and keeps working. You can change this in Settings.'**
  String get onlineConsentChoiceBody;

  /// No description provided for @onlineConsentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow sending photos'**
  String get onlineConsentAllow;

  /// No description provided for @onlineConsentDeny.
  ///
  /// In en, this message translates to:
  /// **'Don\'t allow, stay offline'**
  String get onlineConsentDeny;

  /// No description provided for @onlineLoading.
  ///
  /// In en, this message translates to:
  /// **'Asking the AI for a description… the result above was measured on this device.'**
  String get onlineLoading;

  /// No description provided for @onlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Online result'**
  String get onlineBadge;

  /// No description provided for @offlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline result'**
  String get offlineBadge;

  /// No description provided for @onlineObjectType.
  ///
  /// In en, this message translates to:
  /// **'What the AI sees'**
  String get onlineObjectType;

  /// No description provided for @onlineConfidence.
  ///
  /// In en, this message translates to:
  /// **'AI confidence {percent}%'**
  String onlineConfidence(int percent);

  /// No description provided for @onlineSupplementNote.
  ///
  /// In en, this message translates to:
  /// **'The color values above were measured on this device. This is an extra description from the AI and may be wrong.'**
  String get onlineSupplementNote;

  /// No description provided for @offlineReasonDeclined.
  ///
  /// In en, this message translates to:
  /// **'Photo not sent. Using the on-device result.'**
  String get offlineReasonDeclined;

  /// No description provided for @offlineReasonNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This version of the app has no AI server set up, so the on-device result is used.'**
  String get offlineReasonNotConfigured;

  /// No description provided for @offlineReasonNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet, so the on-device result is used.'**
  String get offlineReasonNoNetwork;

  /// No description provided for @offlineReasonTimeout.
  ///
  /// In en, this message translates to:
  /// **'The AI didn\'t answer in time, so the on-device result is used.'**
  String get offlineReasonTimeout;

  /// No description provided for @offlineReasonServer.
  ///
  /// In en, this message translates to:
  /// **'The AI server had a problem, so the on-device result is used.'**
  String get offlineReasonServer;

  /// No description provided for @offlineReasonRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many AI requests. Wait a moment and try again. Using the on-device result for now.'**
  String get offlineReasonRateLimited;

  /// Text label next to a switch that is on
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get switchOn;

  /// Text label next to a switch that is off
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get switchOff;

  /// No description provided for @statsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading usage statistics…'**
  String get statsLoading;

  /// Short label of the live color on/off switch on the camera screen
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveColorToggle;

  /// No description provided for @liveColorSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'Live color: name the color at the aiming circle without taking a photo'**
  String get liveColorSwitchLabel;

  /// No description provided for @liveColorSearching.
  ///
  /// In en, this message translates to:
  /// **'Reading color…'**
  String get liveColorSearching;

  /// No description provided for @liveColorSemantics.
  ///
  /// In en, this message translates to:
  /// **'Live color: {name}. Tap to hear'**
  String liveColorSemantics(String name);

  /// No description provided for @liveColorSearchingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Live color: reading color'**
  String get liveColorSearchingSemantics;

  /// No description provided for @liveColorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live color isn\'t available on this device. You can still take a photo.'**
  String get liveColorUnavailable;

  /// Short text label drawn next to the movable live color sample box
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get liveTargetLabel;

  /// No description provided for @liveTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture to put the sample box on a far or small object. Take a photo for full details.'**
  String get liveTapHint;

  /// No description provided for @liveTargetSemantics.
  ///
  /// In en, this message translates to:
  /// **'Color sample box, {position}. Tap the camera picture to move it.'**
  String liveTargetSemantics(String position);

  /// No description provided for @liveTargetMoved.
  ///
  /// In en, this message translates to:
  /// **'Sample box moved: {position}'**
  String liveTargetMoved(String position);

  /// No description provided for @liveTargetReset.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get liveTargetReset;

  /// No description provided for @liveTargetResetSemantics.
  ///
  /// In en, this message translates to:
  /// **'Move the sample box back to the center'**
  String get liveTargetResetSemantics;

  /// No description provided for @liveSampleSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Box size'**
  String get liveSampleSizeLabel;

  /// No description provided for @liveSampleSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get liveSampleSizeSmall;

  /// No description provided for @liveSampleSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get liveSampleSizeMedium;

  /// No description provided for @liveSampleSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get liveSampleSizeLarge;

  /// No description provided for @liveSampleSizeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Sample box size: {size}'**
  String liveSampleSizeSemantics(String size);

  /// No description provided for @liveMixedHint.
  ///
  /// In en, this message translates to:
  /// **'Mixed colors in the box. Zoom in, or tap right on the object.'**
  String get liveMixedHint;

  /// No description provided for @livePosTopLeft.
  ///
  /// In en, this message translates to:
  /// **'top left'**
  String get livePosTopLeft;

  /// No description provided for @livePosTop.
  ///
  /// In en, this message translates to:
  /// **'top'**
  String get livePosTop;

  /// No description provided for @livePosTopRight.
  ///
  /// In en, this message translates to:
  /// **'top right'**
  String get livePosTopRight;

  /// No description provided for @livePosLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get livePosLeft;

  /// No description provided for @livePosCenter.
  ///
  /// In en, this message translates to:
  /// **'center'**
  String get livePosCenter;

  /// No description provided for @livePosRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get livePosRight;

  /// No description provided for @livePosBottomLeft.
  ///
  /// In en, this message translates to:
  /// **'bottom left'**
  String get livePosBottomLeft;

  /// No description provided for @livePosBottom.
  ///
  /// In en, this message translates to:
  /// **'bottom'**
  String get livePosBottom;

  /// No description provided for @livePosBottomRight.
  ///
  /// In en, this message translates to:
  /// **'bottom right'**
  String get livePosBottomRight;

  /// No description provided for @trafficModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Second opinion from the AI model (experimental)'**
  String get trafficModelTitle;

  /// No description provided for @trafficModelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the model…'**
  String get trafficModelLoading;

  /// No description provided for @trafficModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI model can\'t run on this device. The result above comes from the usual color analysis.'**
  String get trafficModelUnavailable;

  /// No description provided for @trafficModelSaysRed.
  ///
  /// In en, this message translates to:
  /// **'The model sees a red light'**
  String get trafficModelSaysRed;

  /// No description provided for @trafficModelSaysYellow.
  ///
  /// In en, this message translates to:
  /// **'The model sees a yellow light'**
  String get trafficModelSaysYellow;

  /// No description provided for @trafficModelSaysGreen.
  ///
  /// In en, this message translates to:
  /// **'The model sees a green light'**
  String get trafficModelSaysGreen;

  /// No description provided for @trafficModelNoLight.
  ///
  /// In en, this message translates to:
  /// **'The model found no traffic light in the photo'**
  String get trafficModelNoLight;

  /// No description provided for @trafficModelUnsure.
  ///
  /// In en, this message translates to:
  /// **'The model isn\'t sure, so it gives no answer (top confidence {percent}%, below the {threshold}% threshold)'**
  String trafficModelUnsure(int percent, int threshold);

  /// No description provided for @trafficModelAgree.
  ///
  /// In en, this message translates to:
  /// **'Matches the color analysis above'**
  String get trafficModelAgree;

  /// No description provided for @trafficModelDisagree.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t match the color analysis above. Look at the real signal yourself and wait until you\'re sure.'**
  String get trafficModelDisagree;

  /// No description provided for @trafficModelNote.
  ///
  /// In en, this message translates to:
  /// **'The model looks at the whole area around the chosen point and was trained on a limited set of photos. Use it only as extra information; the main result still comes from the color analysis in the aim box.'**
  String get trafficModelNote;

  /// No description provided for @settingsSectionExperimental.
  ///
  /// In en, this message translates to:
  /// **'Experimental features'**
  String get settingsSectionExperimental;

  /// No description provided for @experimentalBadge.
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get experimentalBadge;

  /// No description provided for @settingsLiveTrafficLock.
  ///
  /// In en, this message translates to:
  /// **'Live traffic light lock'**
  String get settingsLiveTrafficLock;

  /// No description provided for @settingsLiveTrafficLockHint.
  ///
  /// In en, this message translates to:
  /// **'On the traffic assistant camera, lock onto a lit traffic light and say which light it is without taking a photo.'**
  String get settingsLiveTrafficLockHint;

  /// No description provided for @settingsLiveTrafficLockWarning.
  ///
  /// In en, this message translates to:
  /// **'Experimental and may be wrong. Never rely on it instead of looking at the real signal. Always watch your surroundings.'**
  String get settingsLiveTrafficLockWarning;

  /// No description provided for @settingsLiveTrafficLockVoice.
  ///
  /// In en, this message translates to:
  /// **'Announce the locked light by voice'**
  String get settingsLiveTrafficLockVoice;

  /// No description provided for @trafficLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Live lock (experimental)'**
  String get trafficLockTitle;

  /// No description provided for @trafficLockSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for a lit traffic light. Aim the box at the lamp.'**
  String get trafficLockSearching;

  /// No description provided for @trafficLockLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked: {light}'**
  String trafficLockLocked(String light);

  /// No description provided for @trafficLockUnsure.
  ///
  /// In en, this message translates to:
  /// **'Not sure: the color check doesn\'t agree. Look at the real signal.'**
  String get trafficLockUnsure;

  /// No description provided for @trafficLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live lock isn\'t available on this device. You can still take a photo.'**
  String get trafficLockUnavailable;

  /// No description provided for @trafficLockFrame.
  ///
  /// In en, this message translates to:
  /// **'Highlight around the locked light'**
  String get trafficLockFrame;

  /// No description provided for @trafficLockSemantics.
  ///
  /// In en, this message translates to:
  /// **'Live lock: {light}. {action}. Always check the real signal too.'**
  String trafficLockSemantics(String light, String action);

  /// No description provided for @trafficLockUnsureSemantics.
  ///
  /// In en, this message translates to:
  /// **'Live lock not sure, possibly {light}. Look at the real signal.'**
  String trafficLockUnsureSemantics(String light);

  /// No description provided for @trafficLockMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe: {light}'**
  String trafficLockMaybe(String light);

  /// No description provided for @trafficLockHere.
  ///
  /// In en, this message translates to:
  /// **'{light} here'**
  String trafficLockHere(String light);

  /// No description provided for @trafficLockInAim.
  ///
  /// In en, this message translates to:
  /// **'{light} in the aim box'**
  String trafficLockInAim(String light);

  /// No description provided for @trafficLockZoomed.
  ///
  /// In en, this message translates to:
  /// **'Zoomed in on the light'**
  String get trafficLockZoomed;

  /// No description provided for @mangoModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Mango ripeness estimate (experimental)'**
  String get mangoModelTitle;

  /// No description provided for @mangoModelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading model…'**
  String get mangoModelLoading;

  /// No description provided for @mangoModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI model can\'t run on this device. The result above comes from the usual color analysis.'**
  String get mangoModelUnavailable;

  /// No description provided for @mangoModelUnripe.
  ///
  /// In en, this message translates to:
  /// **'The model thinks it is unripe'**
  String get mangoModelUnripe;

  /// No description provided for @mangoModelNearlyRipe.
  ///
  /// In en, this message translates to:
  /// **'The model thinks it is nearly ripe'**
  String get mangoModelNearlyRipe;

  /// No description provided for @mangoModelRipe.
  ///
  /// In en, this message translates to:
  /// **'The model thinks it is ripe'**
  String get mangoModelRipe;

  /// No description provided for @mangoModelOverripe.
  ///
  /// In en, this message translates to:
  /// **'The model thinks it is overripe'**
  String get mangoModelOverripe;

  /// No description provided for @mangoModelRotten.
  ///
  /// In en, this message translates to:
  /// **'The model thinks it may be rotten'**
  String get mangoModelRotten;

  /// No description provided for @mangoModelNoMango.
  ///
  /// In en, this message translates to:
  /// **'The model found no mango in the photo'**
  String get mangoModelNoMango;

  /// No description provided for @mangoModelUnsure.
  ///
  /// In en, this message translates to:
  /// **'The model is unsure, so it gives no answer (top confidence {percent}%, below the {threshold}% threshold)'**
  String mangoModelUnsure(int percent, int threshold);

  /// No description provided for @mangoModelUnripeHelp.
  ///
  /// In en, this message translates to:
  /// **'Most of the skin still looks unripe. The flesh is usually firm and sour.'**
  String get mangoModelUnripeHelp;

  /// No description provided for @mangoModelNearlyRipeHelp.
  ///
  /// In en, this message translates to:
  /// **'It is starting to ripen. Press gently; if it is still firm, wait a little longer.'**
  String get mangoModelNearlyRipeHelp;

  /// No description provided for @mangoModelRipeHelp.
  ///
  /// In en, this message translates to:
  /// **'Ready to eat. It should give slightly when pressed and smell sweet near the stem.'**
  String get mangoModelRipeHelp;

  /// No description provided for @mangoModelOverripeHelp.
  ///
  /// In en, this message translates to:
  /// **'Very ripe. The flesh may be mushy, so eat it soon or check the inside first.'**
  String get mangoModelOverripeHelp;

  /// No description provided for @mangoModelRottenHelp.
  ///
  /// In en, this message translates to:
  /// **'Parts may be rotten. Check the smell, bruises, mold and the flesh inside yourself.'**
  String get mangoModelRottenHelp;

  /// No description provided for @mangoModelNoMangoHelp.
  ///
  /// In en, this message translates to:
  /// **'Take a photo where the mango fills most of the frame, or tap on the mango in the photo.'**
  String get mangoModelNoMangoHelp;

  /// No description provided for @mangoModelUnsureHelp.
  ///
  /// In en, this message translates to:
  /// **'Try again in good light with the mango skin clearly visible.'**
  String get mangoModelUnsureHelp;

  /// No description provided for @mangoModelAgree.
  ///
  /// In en, this message translates to:
  /// **'Matches the color analysis above'**
  String get mangoModelAgree;

  /// No description provided for @mangoModelDisagree.
  ///
  /// In en, this message translates to:
  /// **'Does not match the color analysis above. Press it, smell it and check the flesh as well.'**
  String get mangoModelDisagree;

  /// No description provided for @mangoModelNote.
  ///
  /// In en, this message translates to:
  /// **'This is a rough estimate from a model trained on a limited set of photos. Use it only as a hint. Never rely on the rotten result alone to decide whether food is safe.'**
  String get mangoModelNote;

  /// No description provided for @settingsMangoModel.
  ///
  /// In en, this message translates to:
  /// **'AI mango ripeness estimate'**
  String get settingsMangoModel;

  /// No description provided for @settingsMangoModelHint.
  ///
  /// In en, this message translates to:
  /// **'Show a second opinion from an on-device AI model on the mango result page. Photos never leave the device.'**
  String get settingsMangoModelHint;

  /// No description provided for @meatModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Meat freshness level (preliminary, experimental)'**
  String get meatModelTitle;

  /// No description provided for @meatModelBeef.
  ///
  /// In en, this message translates to:
  /// **'Beef'**
  String get meatModelBeef;

  /// No description provided for @meatModelChickenPork.
  ///
  /// In en, this message translates to:
  /// **'Pork/Chicken'**
  String get meatModelChickenPork;

  /// No description provided for @meatModelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading model…'**
  String get meatModelLoading;

  /// No description provided for @meatModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI model can\'t run on this device.'**
  String get meatModelUnavailable;

  /// No description provided for @meatModelFresh.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: looks like raw meat with no visible signs of spoilage'**
  String get meatModelFresh;

  /// No description provided for @meatModelStartingToSpoil.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: may be starting to spoil'**
  String get meatModelStartingToSpoil;

  /// No description provided for @meatModelSpoiled.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: may be spoiled'**
  String get meatModelSpoiled;

  /// No description provided for @meatModelUncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain: no meat clearly visible in the photo'**
  String get meatModelUncertain;

  /// No description provided for @meatModelLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Uncertain: top confidence {percent}% is below the {threshold}% threshold, so no answer is given'**
  String meatModelLowConfidence(int percent, int threshold);

  /// No description provided for @meatModelFreshHelp.
  ///
  /// In en, this message translates to:
  /// **'A photo can\'t tell everything. Still smell it and check for slime, the expiry date and how it was stored.'**
  String get meatModelFreshHelp;

  /// No description provided for @meatModelStartingToSpoilHelp.
  ///
  /// In en, this message translates to:
  /// **'It may be starting to smell or get slimy. Smell and touch it yourself; if in doubt, throw it out.'**
  String get meatModelStartingToSpoilHelp;

  /// No description provided for @meatModelSpoiledHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the smell, slime and color yourself. If it smells bad or feels slimy, throw it out.'**
  String get meatModelSpoiledHelp;

  /// No description provided for @meatModelUncertainHelp.
  ///
  /// In en, this message translates to:
  /// **'Take a photo where the meat fills most of the frame, or tap on the meat, and pick the right meat type.'**
  String get meatModelUncertainHelp;

  /// No description provided for @meatModelLowConfidenceHelp.
  ///
  /// In en, this message translates to:
  /// **'Try again in good light with the meat surface clearly visible, and pick the right meat type.'**
  String get meatModelLowConfidenceHelp;

  /// No description provided for @meatLevelFresh.
  ///
  /// In en, this message translates to:
  /// **'Raw (fresh)'**
  String get meatLevelFresh;

  /// No description provided for @meatLevelStartingToSpoil.
  ///
  /// In en, this message translates to:
  /// **'Starting to spoil'**
  String get meatLevelStartingToSpoil;

  /// No description provided for @meatLevelSpoiled.
  ///
  /// In en, this message translates to:
  /// **'Spoiled'**
  String get meatLevelSpoiled;

  /// No description provided for @meatLevelUncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get meatLevelUncertain;

  /// No description provided for @meatTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Freshness level (not cooking doneness)'**
  String get meatTrackTitle;

  /// No description provided for @meatNoLevel.
  ///
  /// In en, this message translates to:
  /// **'No level estimate'**
  String get meatNoLevel;

  /// No description provided for @meatNoLevelOff.
  ///
  /// In en, this message translates to:
  /// **'The AI freshness estimate is turned off. You can turn it on in Settings > Experimental features.'**
  String get meatNoLevelOff;

  /// No description provided for @meatNoLevelHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the meat with the list below, and use the measured color as a hint.'**
  String get meatNoLevelHelp;

  /// No description provided for @meatSpokenLevel.
  ///
  /// In en, this message translates to:
  /// **'{food} freshness level: {level}, confidence {percent}%.'**
  String meatSpokenLevel(String food, String level, int percent);

  /// No description provided for @meatSpokenUncertain.
  ///
  /// In en, this message translates to:
  /// **'{food}: freshness level uncertain.'**
  String meatSpokenUncertain(String food);

  /// No description provided for @meatSpokenChecks.
  ///
  /// In en, this message translates to:
  /// **'Check the smell, texture, expiry date and storage yourself.'**
  String get meatSpokenChecks;

  /// No description provided for @meatModelCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get meatModelCaution;

  /// No description provided for @meatModelLowConfidenceBadge.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get meatModelLowConfidenceBadge;

  /// No description provided for @meatModelNote.
  ///
  /// In en, this message translates to:
  /// **'This is a preliminary estimate from a model trained on a limited set of photos. It cannot confirm that the food is safe. Always check the smell, texture and expiry date yourself.'**
  String get meatModelNote;

  /// No description provided for @settingsMeatModel.
  ///
  /// In en, this message translates to:
  /// **'AI meat freshness estimate'**
  String get settingsMeatModel;

  /// No description provided for @settingsMeatModelHint.
  ///
  /// In en, this message translates to:
  /// **'Show a preliminary freshness level from an on-device AI model on the pork/chicken and beef result pages. Photos never leave the device.'**
  String get settingsMeatModelHint;

  /// No description provided for @bananaModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Preliminary banana ripeness estimate (experimental)'**
  String get bananaModelTitle;

  /// No description provided for @bananaModelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading model…'**
  String get bananaModelLoading;

  /// No description provided for @bananaModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI model can\'t run on this device. The result above comes from the usual color analysis.'**
  String get bananaModelUnavailable;

  /// No description provided for @bananaModelUnripe.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: green banana, unripe'**
  String get bananaModelUnripe;

  /// No description provided for @bananaModelRipe.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: yellow banana, ripe'**
  String get bananaModelRipe;

  /// No description provided for @bananaModelOverripe.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: yellow-brown banana, overripe'**
  String get bananaModelOverripe;

  /// No description provided for @bananaModelRotten.
  ///
  /// In en, this message translates to:
  /// **'Preliminary estimate: dark brown to black banana, may be rotten'**
  String get bananaModelRotten;

  /// No description provided for @bananaModelUncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain: no banana clearly visible in the photo'**
  String get bananaModelUncertain;

  /// No description provided for @bananaModelUncertainShort.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get bananaModelUncertainShort;

  /// No description provided for @bananaModelLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Uncertain: top confidence {percent}% is below the {threshold}% threshold, so no answer is given'**
  String bananaModelLowConfidence(int percent, int threshold);

  /// No description provided for @bananaModelUnripeHelp.
  ///
  /// In en, this message translates to:
  /// **'The peel is still green. The flesh is usually firm and astringent; it may need a little longer.'**
  String get bananaModelUnripeHelp;

  /// No description provided for @bananaModelRipeHelp.
  ///
  /// In en, this message translates to:
  /// **'The peel is mostly yellow. The flesh is usually soft and sweet.'**
  String get bananaModelRipeHelp;

  /// No description provided for @bananaModelOverripeHelp.
  ///
  /// In en, this message translates to:
  /// **'The peel has brown spots or patches. The flesh is very soft and sweet, so check the inside first.'**
  String get bananaModelOverripeHelp;

  /// No description provided for @bananaModelRottenHelp.
  ///
  /// In en, this message translates to:
  /// **'Parts may be rotten. Check the smell, mold, leaking juice and the flesh inside yourself; if in doubt, throw it out.'**
  String get bananaModelRottenHelp;

  /// No description provided for @bananaModelUncertainHelp.
  ///
  /// In en, this message translates to:
  /// **'Take a photo where the banana fills most of the frame, or tap on the banana in the photo.'**
  String get bananaModelUncertainHelp;

  /// No description provided for @bananaModelLowConfidenceHelp.
  ///
  /// In en, this message translates to:
  /// **'Try again in good light with the banana peel clearly visible.'**
  String get bananaModelLowConfidenceHelp;

  /// No description provided for @bananaModelCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get bananaModelCaution;

  /// No description provided for @bananaModelLowConfidenceBadge.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get bananaModelLowConfidenceBadge;

  /// No description provided for @bananaModelNote.
  ///
  /// In en, this message translates to:
  /// **'This is a preliminary estimate from a model trained on a limited set of photos. It cannot confirm that the food is safe. Always check the peel, the flesh inside and the smell yourself.'**
  String get bananaModelNote;

  /// No description provided for @settingsBananaModel.
  ///
  /// In en, this message translates to:
  /// **'AI banana ripeness estimate'**
  String get settingsBananaModel;

  /// No description provided for @settingsBananaModelHint.
  ///
  /// In en, this message translates to:
  /// **'Use an on-device AI model as the main result on the banana page. Turn it off to use the usual color analysis. Photos never leave the device.'**
  String get settingsBananaModelHint;

  /// No description provided for @foodSpokenUnripe.
  ///
  /// In en, this message translates to:
  /// **'This {food} isn\'t ripe yet. Give it some time.'**
  String foodSpokenUnripe(String food);

  /// No description provided for @foodSpokenRipening.
  ///
  /// In en, this message translates to:
  /// **'This {food} is almost ripe. Just a little longer.'**
  String foodSpokenRipening(String food);

  /// No description provided for @foodSpokenRipe.
  ///
  /// In en, this message translates to:
  /// **'This {food} looks nicely ripe.'**
  String foodSpokenRipe(String food);

  /// No description provided for @foodSpokenOverripe.
  ///
  /// In en, this message translates to:
  /// **'This {food} may have gone bad. Smell it and check inside first.'**
  String foodSpokenOverripe(String food);

  /// No description provided for @foodSpokenUnknown.
  ///
  /// In en, this message translates to:
  /// **'I can\'t tell how ripe the {food} is. Try again in good light.'**
  String foodSpokenUnknown(String food);

  /// No description provided for @settingsVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get settingsVoice;

  /// No description provided for @settingsVoiceAuto.
  ///
  /// In en, this message translates to:
  /// **'Pick for me'**
  String get settingsVoiceAuto;

  /// No description provided for @settingsVoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Voice {number}'**
  String settingsVoiceNumber(int number);

  /// No description provided for @settingsVoiceOnline.
  ///
  /// In en, this message translates to:
  /// **'Voice {number} (online)'**
  String settingsVoiceOnline(int number);

  /// No description provided for @settingsVoiceOnlineNote.
  ///
  /// In en, this message translates to:
  /// **'Online voices often sound more human, but the text being read is sent to your phone\'s voice provider, such as Google.'**
  String get settingsVoiceOnlineNote;

  /// No description provided for @settingsSpeechPitch.
  ///
  /// In en, this message translates to:
  /// **'Voice tone'**
  String get settingsSpeechPitch;

  /// No description provided for @settingsSpeechPitchLow.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get settingsSpeechPitchLow;

  /// No description provided for @settingsSpeechPitchHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get settingsSpeechPitchHigh;

  /// No description provided for @profileSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'This is how the app will look'**
  String get profileSampleTitle;

  /// No description provided for @profileTryGame.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Play the number game'**
  String get profileTryGame;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'What shall we look at today?'**
  String get dashboardGreeting;

  /// No description provided for @dashboardBackAgain.
  ///
  /// In en, this message translates to:
  /// **'You\'re on Home. Press back again to leave the app.'**
  String get dashboardBackAgain;

  /// No description provided for @captureGridOn.
  ///
  /// In en, this message translates to:
  /// **'Grid: on'**
  String get captureGridOn;

  /// No description provided for @captureGridOff.
  ///
  /// In en, this message translates to:
  /// **'Grid: off'**
  String get captureGridOff;

  /// No description provided for @captureZoomTo.
  ///
  /// In en, this message translates to:
  /// **'Zoom {value} times'**
  String captureZoomTo(String value);

  /// No description provided for @captureZoomSliderShow.
  ///
  /// In en, this message translates to:
  /// **'Fine zoom'**
  String get captureZoomSliderShow;

  /// No description provided for @captureSampleSizeButton.
  ///
  /// In en, this message translates to:
  /// **'Color frame size'**
  String get captureSampleSizeButton;

  /// No description provided for @liveColorOn.
  ///
  /// In en, this message translates to:
  /// **'Live: on'**
  String get liveColorOn;

  /// No description provided for @liveColorOff.
  ///
  /// In en, this message translates to:
  /// **'Live: off'**
  String get liveColorOff;

  /// No description provided for @screenChat.
  ///
  /// In en, this message translates to:
  /// **'Chat with Inky'**
  String get screenChat;

  /// No description provided for @subtitleChat.
  ///
  /// In en, this message translates to:
  /// **'Have a chat, ask how things work'**
  String get subtitleChat;

  /// No description provided for @chatNote.
  ///
  /// In en, this message translates to:
  /// **'Inky answers on this phone, offline, and keeps no chat history. Inky only knows a set list of topics.'**
  String get chatNote;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type to Inky'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatMic.
  ///
  /// In en, this message translates to:
  /// **'Speak instead of typing'**
  String get chatMic;

  /// No description provided for @chatMicStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get chatMicStop;

  /// No description provided for @chatSpeak.
  ///
  /// In en, this message translates to:
  /// **'Hear this message'**
  String get chatSpeak;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String chatYou(String text);

  /// No description provided for @chatInky.
  ///
  /// In en, this message translates to:
  /// **'Inky: {text}'**
  String chatInky(String text);

  /// No description provided for @chatOpenFeature.
  ///
  /// In en, this message translates to:
  /// **'Open {feature}'**
  String chatOpenFeature(String feature);

  /// No description provided for @chatChipHelp.
  ///
  /// In en, this message translates to:
  /// **'What can you do?'**
  String get chatChipHelp;

  /// No description provided for @chatChipColor.
  ///
  /// In en, this message translates to:
  /// **'Help me check a color'**
  String get chatChipColor;

  /// No description provided for @chatChipFact.
  ///
  /// In en, this message translates to:
  /// **'Tell me a color fact'**
  String get chatChipFact;

  /// No description provided for @chatChipJoke.
  ///
  /// In en, this message translates to:
  /// **'Tell me a joke'**
  String get chatChipJoke;

  /// No description provided for @chatWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m Inky, the octopus with seven colors. Chat with me, or ask what this app can do.'**
  String get chatWelcome;

  /// No description provided for @chatGreeting1.
  ///
  /// In en, this message translates to:
  /// **'Hi there! Nice to see you. What color shall we check today?'**
  String get chatGreeting1;

  /// No description provided for @chatGreeting2.
  ///
  /// In en, this message translates to:
  /// **'Hello! I\'m waving all my arms at you.'**
  String get chatGreeting2;

  /// No description provided for @chatHowAreYou.
  ///
  /// In en, this message translates to:
  /// **'I\'m great, all my arms are wiggling. How about you?'**
  String get chatHowAreYou;

  /// No description provided for @chatWhoAreYou.
  ///
  /// In en, this message translates to:
  /// **'I\'m Inky, the helper in ColorSense. Colors are my thing. I have seven of them!'**
  String get chatWhoAreYou;

  /// No description provided for @chatAreYouAi.
  ///
  /// In en, this message translates to:
  /// **'I\'m a cartoon helper in this app, not a real person. I only know a set list of topics, so sorry if I miss the point.'**
  String get chatAreYouAi;

  /// No description provided for @chatCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Lots of things! I can help you name a color, see if fruit is ripe, match your outfit, check a traffic light, and keep results for later. Just ask about any of them.'**
  String get chatCapabilities;

  /// No description provided for @chatThanks.
  ///
  /// In en, this message translates to:
  /// **'You\'re welcome! Call me any time.'**
  String get chatThanks;

  /// No description provided for @chatBye.
  ///
  /// In en, this message translates to:
  /// **'Bye! Come chat again soon.'**
  String get chatBye;

  /// No description provided for @chatJoke1.
  ///
  /// In en, this message translates to:
  /// **'Why is an octopus never lonely? It has plenty of arms for a hug.'**
  String get chatJoke1;

  /// No description provided for @chatJoke2.
  ///
  /// In en, this message translates to:
  /// **'Which color is always cold? Blue. It\'s a cool tone.'**
  String get chatJoke2;

  /// No description provided for @chatJoke3.
  ///
  /// In en, this message translates to:
  /// **'I\'m good at writing, you know. I always carry my own ink.'**
  String get chatJoke3;

  /// No description provided for @chatFact1.
  ///
  /// In en, this message translates to:
  /// **'Did you know? Many octopuses can change color, yet most are thought not to see color the way people do.'**
  String get chatFact1;

  /// No description provided for @chatFact2.
  ///
  /// In en, this message translates to:
  /// **'Yellow is very bright next to other colors, so it stands out on black. That\'s why warning signs love that pair.'**
  String get chatFact2;

  /// No description provided for @chatFact3.
  ///
  /// In en, this message translates to:
  /// **'The same color can look different under different light. To be sure, check it in daylight.'**
  String get chatFact3;

  /// No description provided for @chatFavoriteColor.
  ///
  /// In en, this message translates to:
  /// **'Hard to choose! I love all seven on my arms, but my head is purple, so I\'m a bit biased.'**
  String get chatFavoriteColor;

  /// No description provided for @chatColorVision.
  ///
  /// In en, this message translates to:
  /// **'Our eyes have several kinds of color cells, and they work a little differently in each person. Most differences are there from birth. An eye doctor can tell you about yours for sure.'**
  String get chatColorVision;

  /// No description provided for @chatBored.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play! Find things around you in all seven of my colors, and check each one with the camera.'**
  String get chatBored;

  /// No description provided for @chatSad.
  ///
  /// In en, this message translates to:
  /// **'Sounds like a hard day. Take a little break, have some water, breathe slowly. If there\'s someone you trust, try telling them about it.'**
  String get chatSad;

  /// No description provided for @chatPraise.
  ///
  /// In en, this message translates to:
  /// **'Aw, you\'re making me blush. Thank you!'**
  String get chatPraise;

  /// No description provided for @chatHungry.
  ///
  /// In en, this message translates to:
  /// **'Got any fruit at home? The camera can help guess which one is ripe. Smell it and look inside before eating though, a photo can\'t tell if it\'s safe.'**
  String get chatHungry;

  /// No description provided for @chatPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The app normally checks colors right on this phone and photos stay here. They are only sent if you choose online AI and allow it yourself.'**
  String get chatPrivacy;

  /// No description provided for @chatOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet, no problem. Checking colors and chatting with me both work offline. Only voice commands may need the internet on some phones.'**
  String get chatOffline;

  /// No description provided for @chatCrisis.
  ///
  /// In en, this message translates to:
  /// **'I\'m really worried about you. I can\'t help with this myself, but people can. In Thailand, call the mental health hotline 1323, free, 24 hours. If you are in danger now, call 1669 or your local emergency number, or go to someone you trust.'**
  String get chatCrisis;

  /// No description provided for @chatFallback1.
  ///
  /// In en, this message translates to:
  /// **'I don\'t get that one yet. Try asking about colors, or what the app can do.'**
  String get chatFallback1;

  /// No description provided for @chatFallback2.
  ///
  /// In en, this message translates to:
  /// **'That\'s a bit beyond my reach. How about one of the topics below?'**
  String get chatFallback2;

  /// No description provided for @chatGuideAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at something and the app names its color. You can also take or pick a photo, then tap the spot you\'re curious about.'**
  String get chatGuideAnalyze;

  /// No description provided for @chatGuideFood.
  ///
  /// In en, this message translates to:
  /// **'Pick the food, then take a clear photo of its skin. The app guesses how ripe it is. A photo can\'t confirm that food is safe, so smell and check it yourself too.'**
  String get chatGuideFood;

  /// No description provided for @chatGuideFashion.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of one piece of clothing and the app suggests colors that go with it.'**
  String get chatGuideFashion;

  /// No description provided for @chatGuideTraffic.
  ///
  /// In en, this message translates to:
  /// **'Aim at the light and the app tells you its color. It\'s only an aid, so always look at the real signal and your surroundings before you go.'**
  String get chatGuideTraffic;

  /// No description provided for @chatGuideHistory.
  ///
  /// In en, this message translates to:
  /// **'Everything you saved is here. You can search it or delete items one by one.'**
  String get chatGuideHistory;

  /// No description provided for @chatGuideSettings.
  ///
  /// In en, this message translates to:
  /// **'Change the language, text size, voice and privacy options here.'**
  String get chatGuideSettings;

  /// No description provided for @chatGuideVision.
  ///
  /// In en, this message translates to:
  /// **'Choose the colors that feel best for you. The whole app changes as soon as you tap.'**
  String get chatGuideVision;

  /// No description provided for @chatGuideScreening.
  ///
  /// In en, this message translates to:
  /// **'It\'s a short find-the-number game that suggests colors for you. It is a basic screening, not a medical diagnosis.'**
  String get chatGuideScreening;

  /// No description provided for @chatGuideOther.
  ///
  /// In en, this message translates to:
  /// **'You can find that on the {feature} page.'**
  String chatGuideOther(String feature);

  /// No description provided for @screenLibrary.
  ///
  /// In en, this message translates to:
  /// **'Color library'**
  String get screenLibrary;

  /// No description provided for @subtitleLibrary.
  ///
  /// In en, this message translates to:
  /// **'Learn the ColorSym symbols'**
  String get subtitleLibrary;

  /// No description provided for @chatGuideLibrary.
  ///
  /// In en, this message translates to:
  /// **'The library has short books on reading ColorSym color symbols. Start with just 3, then mix them for the rest. There is a small game too.'**
  String get chatGuideLibrary;

  /// No description provided for @libraryWelcome.
  ///
  /// In en, this message translates to:
  /// **'Make yourself comfortable and pick any book. They are all short.'**
  String get libraryWelcome;

  /// No description provided for @libraryBookNumber.
  ///
  /// In en, this message translates to:
  /// **'Book {number}'**
  String libraryBookNumber(int number);

  /// No description provided for @libraryBookIntro.
  ///
  /// In en, this message translates to:
  /// **'What is ColorSym?'**
  String get libraryBookIntro;

  /// No description provided for @libraryBookBasics.
  ///
  /// In en, this message translates to:
  /// **'The basic symbols'**
  String get libraryBookBasics;

  /// No description provided for @libraryBookMixing.
  ///
  /// In en, this message translates to:
  /// **'Mixing symbols'**
  String get libraryBookMixing;

  /// No description provided for @libraryBookSymbols.
  ///
  /// In en, this message translates to:
  /// **'All the symbols'**
  String get libraryBookSymbols;

  /// No description provided for @libraryBookQuiz.
  ///
  /// In en, this message translates to:
  /// **'Color mixing game'**
  String get libraryBookQuiz;

  /// No description provided for @libraryRead.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get libraryRead;

  /// No description provided for @libraryStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get libraryStopReading;

  /// No description provided for @libraryNextBook.
  ///
  /// In en, this message translates to:
  /// **'Next book: {title}'**
  String libraryNextBook(String title);

  /// No description provided for @libraryIntroWhat.
  ///
  /// In en, this message translates to:
  /// **'ColorSym is a set of symbols that stand for colors. Each color has its own shape, so knowing the shape tells you the color without having to tell colors apart by eye.'**
  String get libraryIntroWhat;

  /// No description provided for @libraryIntroWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'How it helps'**
  String get libraryIntroWhyTitle;

  /// No description provided for @libraryIntroWhy.
  ///
  /// In en, this message translates to:
  /// **'Some colors look very alike to people who see color differently, such as red and green. With a symbol beside them, they are easy to tell apart.'**
  String get libraryIntroWhy;

  /// No description provided for @libraryIntroAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Where you will see it'**
  String get libraryIntroAppTitle;

  /// No description provided for @libraryIntroApp.
  ///
  /// In en, this message translates to:
  /// **'Whenever the app names a color, its symbol sits in front of it, like this.'**
  String get libraryIntroApp;

  /// No description provided for @libraryCreditTitle.
  ///
  /// In en, this message translates to:
  /// **'Who made it'**
  String get libraryCreditTitle;

  /// No description provided for @libraryBasicsLead.
  ///
  /// In en, this message translates to:
  /// **'Learn these 3 shapes first. Other colors are made by combining them.'**
  String get libraryBasicsLead;

  /// No description provided for @libraryNeutralTitle.
  ///
  /// In en, this message translates to:
  /// **'White and black'**
  String get libraryNeutralTitle;

  /// No description provided for @libraryNeutralLead.
  ///
  /// In en, this message translates to:
  /// **'These two have their own large circle.'**
  String get libraryNeutralLead;

  /// No description provided for @libraryMixingLead.
  ///
  /// In en, this message translates to:
  /// **'Mix the colors and you combine their shapes. Red is a dot and yellow is a line, so orange has both a dot and a line.'**
  String get libraryMixingLead;

  /// No description provided for @libraryMixSpoken.
  ///
  /// In en, this message translates to:
  /// **'{parts} makes {result}'**
  String libraryMixSpoken(String parts, String result);

  /// No description provided for @librarySymbolsLead.
  ///
  /// In en, this message translates to:
  /// **'All 11 symbols. Light and dark shades of a color share one symbol, and the name beside it tells you the shade.'**
  String get librarySymbolsLead;

  /// No description provided for @librarySameSymbol.
  ///
  /// In en, this message translates to:
  /// **'Other colors with this symbol'**
  String get librarySameSymbol;

  /// No description provided for @symShapeR.
  ///
  /// In en, this message translates to:
  /// **'One solid dot'**
  String get symShapeR;

  /// No description provided for @symShapeY.
  ///
  /// In en, this message translates to:
  /// **'One horizontal line'**
  String get symShapeY;

  /// No description provided for @symShapeB.
  ///
  /// In en, this message translates to:
  /// **'A point facing up, like a roof'**
  String get symShapeB;

  /// No description provided for @symShapeW.
  ///
  /// In en, this message translates to:
  /// **'A large hollow circle'**
  String get symShapeW;

  /// No description provided for @symShapeK.
  ///
  /// In en, this message translates to:
  /// **'A large solid circle with a slanted line'**
  String get symShapeK;

  /// No description provided for @symShapeO.
  ///
  /// In en, this message translates to:
  /// **'A dot above a line'**
  String get symShapeO;

  /// No description provided for @symShapeG.
  ///
  /// In en, this message translates to:
  /// **'A roof above a line'**
  String get symShapeG;

  /// No description provided for @symShapeV.
  ///
  /// In en, this message translates to:
  /// **'A roof above a dot'**
  String get symShapeV;

  /// No description provided for @symShapeN.
  ///
  /// In en, this message translates to:
  /// **'A roof, a dot and a line, all three shapes'**
  String get symShapeN;

  /// No description provided for @symShapeP.
  ///
  /// In en, this message translates to:
  /// **'A dot inside a hollow circle'**
  String get symShapeP;

  /// No description provided for @symShapeA.
  ///
  /// In en, this message translates to:
  /// **'A hollow circle with a slanted line'**
  String get symShapeA;

  /// No description provided for @libraryQuizProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String libraryQuizProgress(int number, int total);

  /// No description provided for @libraryQuizQuestion.
  ///
  /// In en, this message translates to:
  /// **'What color do they make?'**
  String get libraryQuizQuestion;

  /// No description provided for @libraryQuizRight.
  ///
  /// In en, this message translates to:
  /// **'That\'s it!'**
  String get libraryQuizRight;

  /// No description provided for @libraryQuizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Look at the shapes being combined and try again.'**
  String get libraryQuizWrong;

  /// No description provided for @libraryQuizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get libraryQuizNext;

  /// No description provided for @libraryQuizDone.
  ///
  /// In en, this message translates to:
  /// **'All done, well played!'**
  String get libraryQuizDone;

  /// No description provided for @libraryQuizScore.
  ///
  /// In en, this message translates to:
  /// **'Right on the first try: {right} of {total}'**
  String libraryQuizScore(int right, int total);

  /// No description provided for @libraryQuizAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get libraryQuizAgain;

  /// No description provided for @screenGame.
  ///
  /// In en, this message translates to:
  /// **'Game mode'**
  String get screenGame;

  /// No description provided for @subtitleGame.
  ///
  /// In en, this message translates to:
  /// **'3 mini games, earn coins for goodies'**
  String get subtitleGame;

  /// No description provided for @chatGuideGame.
  ///
  /// In en, this message translates to:
  /// **'Game mode has 3 games: pick ripe fruit, catch the right ride and read the traffic lights. Finish a round to earn coins for themes and outfits for me!'**
  String get chatGuideGame;

  /// No description provided for @gameEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter game mode?'**
  String get gameEnterTitle;

  /// No description provided for @gameEnterBody.
  ///
  /// In en, this message translates to:
  /// **'This opens full-screen games (in Thai). Tap Exit game at the top right whenever you want to come back.'**
  String get gameEnterBody;

  /// No description provided for @gameEnterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play'**
  String get gameEnterConfirm;

  /// No description provided for @gameEnterCancel.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get gameEnterCancel;

  /// No description provided for @gameExitButton.
  ///
  /// In en, this message translates to:
  /// **'Exit game'**
  String get gameExitButton;

  /// No description provided for @gameExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave game mode?'**
  String get gameExitTitle;

  /// No description provided for @gameExitBody.
  ///
  /// In en, this message translates to:
  /// **'Your coins and unlocked items are safe, but the round you are playing will not be saved.'**
  String get gameExitBody;

  /// No description provided for @gameExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit game'**
  String get gameExitConfirm;

  /// No description provided for @gameExitCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get gameExitCancel;

  /// No description provided for @gameFailed.
  ///
  /// In en, this message translates to:
  /// **'The game could not be opened. Please leave and try again.'**
  String get gameFailed;

  /// No description provided for @screenGuide.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get screenGuide;

  /// No description provided for @guideIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap a topic. Each one takes a few seconds.'**
  String get guideIntro;

  /// No description provided for @guideOpen.
  ///
  /// In en, this message translates to:
  /// **'Go to {feature}'**
  String guideOpen(String feature);

  /// No description provided for @guideGroupStart.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get guideGroupStart;

  /// No description provided for @guideGroupHelpers.
  ///
  /// In en, this message translates to:
  /// **'Helpers'**
  String get guideGroupHelpers;

  /// No description provided for @guideGroupMore.
  ///
  /// In en, this message translates to:
  /// **'Settings and more'**
  String get guideGroupMore;

  /// No description provided for @guideAnalyzeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find out a color'**
  String get guideAnalyzeTitle;

  /// No description provided for @guideAnalyze1.
  ///
  /// In en, this message translates to:
  /// **'Tap the camera button in the middle of the bottom bar on the home page.'**
  String get guideAnalyze1;

  /// No description provided for @guideAnalyze2.
  ///
  /// In en, this message translates to:
  /// **'Point the circle at the color and take a photo, or pick one from your phone.'**
  String get guideAnalyze2;

  /// No description provided for @guideAnalyze3.
  ///
  /// In en, this message translates to:
  /// **'Tap another spot on the photo to check its color.'**
  String get guideAnalyze3;

  /// No description provided for @guideCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera buttons'**
  String get guideCameraTitle;

  /// No description provided for @guideCameraLive.
  ///
  /// In en, this message translates to:
  /// **'Live color: names the color without taking a photo.'**
  String get guideCameraLive;

  /// No description provided for @guideCameraSize.
  ///
  /// In en, this message translates to:
  /// **'Frame size: use a small frame for small things.'**
  String get guideCameraSize;

  /// No description provided for @guideCameraTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight: turn it on in dark places.'**
  String get guideCameraTorch;

  /// No description provided for @guideCameraGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid: helps you line up the photo.'**
  String get guideCameraGrid;

  /// No description provided for @guideResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Read the result'**
  String get guideResultTitle;

  /// No description provided for @guideResult1.
  ///
  /// In en, this message translates to:
  /// **'Read the color name. The mark in front of it is its ColorSym symbol.'**
  String get guideResult1;

  /// No description provided for @guideResult2.
  ///
  /// In en, this message translates to:
  /// **'If the confidence is low, try again in better light.'**
  String get guideResult2;

  /// No description provided for @guideResult3.
  ///
  /// In en, this message translates to:
  /// **'Retake, Save and Gallery are in the bar at the bottom.'**
  String get guideResult3;

  /// No description provided for @guideFood1.
  ///
  /// In en, this message translates to:
  /// **'Choose the kind of food first.'**
  String get guideFood1;

  /// No description provided for @guideFood2.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the surface in good light.'**
  String get guideFood2;

  /// No description provided for @guideFashion1.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of one piece of clothing.'**
  String get guideFashion1;

  /// No description provided for @guideFashion2.
  ///
  /// In en, this message translates to:
  /// **'See which colors the app suggests wearing with it.'**
  String get guideFashion2;

  /// No description provided for @guideTraffic1.
  ///
  /// In en, this message translates to:
  /// **'Point the frame at the lit signal and take a photo.'**
  String get guideTraffic1;

  /// No description provided for @guideTraffic2.
  ///
  /// In en, this message translates to:
  /// **'The app tells you the light in words, shapes and sound.'**
  String get guideTraffic2;

  /// No description provided for @guideHistory1.
  ///
  /// In en, this message translates to:
  /// **'Tap Save on a result, then find it again in History.'**
  String get guideHistory1;

  /// No description provided for @guideHistory2.
  ///
  /// In en, this message translates to:
  /// **'Search by color name, or delete items one at a time.'**
  String get guideHistory2;

  /// No description provided for @guideSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get guideSettingsTitle;

  /// No description provided for @guideSettings1.
  ///
  /// In en, this message translates to:
  /// **'Tap Settings at the top right of the home page.'**
  String get guideSettings1;

  /// No description provided for @guideSettings2.
  ///
  /// In en, this message translates to:
  /// **'Change the language, text size, and light or dark mode.'**
  String get guideSettings2;

  /// No description provided for @guideSettings3.
  ///
  /// In en, this message translates to:
  /// **'Choose the voice and speed, or turn off automatic reading.'**
  String get guideSettings3;

  /// No description provided for @guideVision1.
  ///
  /// In en, this message translates to:
  /// **'Pick the colors that look best to you. The whole app changes right away.'**
  String get guideVision1;

  /// No description provided for @guideVision2.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Play the number game and the app will suggest one.'**
  String get guideVision2;

  /// No description provided for @guideOrbTitle.
  ///
  /// In en, this message translates to:
  /// **'What the octopus can do'**
  String get guideOrbTitle;

  /// No description provided for @guideOrb1.
  ///
  /// In en, this message translates to:
  /// **'Tap the octopus to open shortcuts.'**
  String get guideOrb1;

  /// No description provided for @guideOrb2.
  ///
  /// In en, this message translates to:
  /// **'Press and hold to use your voice, for example \"analyze color\".'**
  String get guideOrb2;

  /// No description provided for @guideOrb3.
  ///
  /// In en, this message translates to:
  /// **'In the way? Drag it elsewhere, or tap it and choose Hide. Turn it back on in Settings.'**
  String get guideOrb3;

  /// No description provided for @guideLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Library and games'**
  String get guideLearnTitle;

  /// No description provided for @guideLearn1.
  ///
  /// In en, this message translates to:
  /// **'The color library teaches ColorSym symbols step by step.'**
  String get guideLearn1;

  /// No description provided for @guideLearn2.
  ///
  /// In en, this message translates to:
  /// **'Game mode has 3 games. Earn coins to trade for decorations.'**
  String get guideLearn2;

  /// No description provided for @guidePrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your photos and data'**
  String get guidePrivacyTitle;

  /// No description provided for @orbHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the octopus'**
  String get orbHide;

  /// No description provided for @orbHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'Octopus hidden. Turn it back on in Settings.'**
  String get orbHiddenNote;

  /// No description provided for @orbShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Bring back'**
  String get orbShowAgain;

  /// No description provided for @settingsSectionOrb.
  ///
  /// In en, this message translates to:
  /// **'Inky the octopus'**
  String get settingsSectionOrb;

  /// No description provided for @settingsOrbVisible.
  ///
  /// In en, this message translates to:
  /// **'Show Inky on screen'**
  String get settingsOrbVisible;

  /// No description provided for @settingsOrbVisibleHint.
  ///
  /// In en, this message translates to:
  /// **'When off, you can still chat from the Learn topic, but not use voice commands.'**
  String get settingsOrbVisibleHint;

  /// No description provided for @homeTabHelpers.
  ///
  /// In en, this message translates to:
  /// **'Helpers'**
  String get homeTabHelpers;

  /// No description provided for @homeTabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get homeTabLearn;

  /// No description provided for @homeTabMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get homeTabMine;

  /// No description provided for @simTitle.
  ///
  /// In en, this message translates to:
  /// **'Color blindness simulation'**
  String get simTitle;

  /// No description provided for @simHint.
  ///
  /// In en, this message translates to:
  /// **'The camera view and photos look roughly the way a color-blind person sees them. Color names and values still come from the real colors. Not used on the traffic light screen.'**
  String get simHint;

  /// No description provided for @simType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get simType;

  /// No description provided for @simSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get simSeverity;

  /// No description provided for @simSeverityMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get simSeverityMild;

  /// No description provided for @simSeverityFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get simSeverityFull;

  /// No description provided for @simSeverityValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String simSeverityValue(int percent);

  /// No description provided for @simPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get simPreview;

  /// No description provided for @simPreviewReal.
  ///
  /// In en, this message translates to:
  /// **'Real colors'**
  String get simPreviewReal;

  /// No description provided for @simPreviewSimulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated'**
  String get simPreviewSimulated;

  /// No description provided for @simNote.
  ///
  /// In en, this message translates to:
  /// **'This is an approximation. Everyone sees color differently, and this is not a medical diagnosis.'**
  String get simNote;

  /// No description provided for @simShortProtan.
  ///
  /// In en, this message translates to:
  /// **'red is hard to see'**
  String get simShortProtan;

  /// No description provided for @simShortDeutan.
  ///
  /// In en, this message translates to:
  /// **'green is hard to see'**
  String get simShortDeutan;

  /// No description provided for @simShortTritan.
  ///
  /// In en, this message translates to:
  /// **'blue is hard to see'**
  String get simShortTritan;

  /// No description provided for @simShortMono.
  ///
  /// In en, this message translates to:
  /// **'mostly grays'**
  String get simShortMono;

  /// No description provided for @simBadge.
  ///
  /// In en, this message translates to:
  /// **'Simulated: {type} {percent}%'**
  String simBadge(String type, int percent);

  /// No description provided for @simBadgeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Showing a simulated view, {type}, {percent} percent. Tap to turn off and see the real colors'**
  String simBadgeSemantics(String type, int percent);

  /// No description provided for @homeLastColor.
  ///
  /// In en, this message translates to:
  /// **'Last color you checked'**
  String get homeLastColor;

  /// No description provided for @homeLastColorSaved.
  ///
  /// In en, this message translates to:
  /// **'Last color you saved'**
  String get homeLastColorSaved;

  /// No description provided for @homeLastColorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No color yet. Tap the camera button below and take a photo.'**
  String get homeLastColorEmpty;

  /// No description provided for @homeLastColorSpeak.
  ///
  /// In en, this message translates to:
  /// **'Hear the color name'**
  String get homeLastColorSpeak;

  /// No description provided for @homeShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get homeShortcuts;

  /// No description provided for @homeShortcutsEditing.
  ///
  /// In en, this message translates to:
  /// **'Tap one to change it'**
  String get homeShortcutsEditing;

  /// No description provided for @homeShortcutsEdit.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get homeShortcutsEdit;

  /// No description provided for @homeShortcutsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get homeShortcutsDone;

  /// No description provided for @homeShortcutsTapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change'**
  String get homeShortcutsTapToChange;

  /// No description provided for @homeShortcutsPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a feature for shortcut {slot}'**
  String homeShortcutsPick(int slot);

  /// No description provided for @homeShortcutsSwap.
  ///
  /// In en, this message translates to:
  /// **'Already shortcut {slot}. Choose it to swap.'**
  String homeShortcutsSwap(int slot);

  /// No description provided for @guideAnalyze4.
  ///
  /// In en, this message translates to:
  /// **'Hold the camera button to check something else, like fruit or meat.'**
  String get guideAnalyze4;

  /// No description provided for @cameraMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to check?'**
  String get cameraMenuTitle;

  /// No description provided for @cameraMenuHint.
  ///
  /// In en, this message translates to:
  /// **'choose what to check'**
  String get cameraMenuHint;

  /// No description provided for @cameraMenuMango.
  ///
  /// In en, this message translates to:
  /// **'Is the mango ripe?'**
  String get cameraMenuMango;

  /// No description provided for @cameraMenuBanana.
  ///
  /// In en, this message translates to:
  /// **'Is the banana ripe?'**
  String get cameraMenuBanana;

  /// No description provided for @cameraMenuPork.
  ///
  /// In en, this message translates to:
  /// **'Check pork or chicken'**
  String get cameraMenuPork;

  /// No description provided for @cameraMenuBeef.
  ///
  /// In en, this message translates to:
  /// **'Check beef'**
  String get cameraMenuBeef;

  /// No description provided for @cameraMenuTraffic.
  ///
  /// In en, this message translates to:
  /// **'What color is the traffic light?'**
  String get cameraMenuTraffic;

  /// No description provided for @cameraHoldTip.
  ///
  /// In en, this message translates to:
  /// **'Hold to choose what to check'**
  String get cameraHoldTip;

  /// No description provided for @cameraHoldTipClose.
  ///
  /// In en, this message translates to:
  /// **'Close tip'**
  String get cameraHoldTipClose;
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
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
