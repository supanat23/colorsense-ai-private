// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ColorSense AI';

  @override
  String get openThemePreview => 'Theme preview';

  @override
  String get themePreviewTitle => 'Theme preview (temporary)';

  @override
  String get visionProfileLabel => 'Vision profile';

  @override
  String get profileNormal => 'Normal vision';

  @override
  String get profileProtanopia => 'Protanopia (red-weak)';

  @override
  String get profileDeuteranopia => 'Deuteranopia (green-weak)';

  @override
  String get profileTritanopia => 'Tritanopia (blue-weak)';

  @override
  String get profileMonochromacy => 'Monochromacy (no color)';

  @override
  String get darkModeLabel => 'Dark mode';

  @override
  String get accentLabel => 'Accent color';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentPurple => 'Purple';

  @override
  String get sampleCardTitle => 'Sample card';

  @override
  String get samplePrimaryText => 'Primary text: easy to read on every theme.';

  @override
  String get sampleSecondaryText =>
      'Secondary text: for descriptions and hints.';

  @override
  String get sampleLinkText => 'Primary color text';

  @override
  String get buttonEnabled => 'Button';

  @override
  String get buttonDisabled => 'Disabled button';

  @override
  String get statusSectionTitle => 'Status';

  @override
  String get statusSuccess => 'Success';

  @override
  String get statusWarning => 'Warning';

  @override
  String get statusError => 'Error';

  @override
  String get tokensSectionTitle => 'Color tokens';
}
