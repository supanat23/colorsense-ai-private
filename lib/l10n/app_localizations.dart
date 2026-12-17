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

  /// No description provided for @openThemePreview.
  ///
  /// In en, this message translates to:
  /// **'Theme preview'**
  String get openThemePreview;

  /// No description provided for @themePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme preview (temporary)'**
  String get themePreviewTitle;

  /// No description provided for @visionProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Vision profile'**
  String get visionProfileLabel;

  /// No description provided for @profileNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal vision'**
  String get profileNormal;

  /// No description provided for @profileProtanopia.
  ///
  /// In en, this message translates to:
  /// **'Protanopia (red-weak)'**
  String get profileProtanopia;

  /// No description provided for @profileDeuteranopia.
  ///
  /// In en, this message translates to:
  /// **'Deuteranopia (green-weak)'**
  String get profileDeuteranopia;

  /// No description provided for @profileTritanopia.
  ///
  /// In en, this message translates to:
  /// **'Tritanopia (blue-weak)'**
  String get profileTritanopia;

  /// No description provided for @profileMonochromacy.
  ///
  /// In en, this message translates to:
  /// **'Monochromacy (no color)'**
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
