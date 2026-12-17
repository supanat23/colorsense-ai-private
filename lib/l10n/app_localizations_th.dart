// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'ColorSense AI';

  @override
  String get openThemePreview => 'ดูตัวอย่างธีม';

  @override
  String get themePreviewTitle => 'ตัวอย่างธีม (ชั่วคราว)';

  @override
  String get visionProfileLabel => 'รูปแบบการมองเห็นสี';

  @override
  String get profileNormal => 'การมองเห็นปกติ';

  @override
  String get profileProtanopia => 'Protanopia (บกพร่องสีแดง)';

  @override
  String get profileDeuteranopia => 'Deuteranopia (บกพร่องสีเขียว)';

  @override
  String get profileTritanopia => 'Tritanopia (บกพร่องสีน้ำเงิน)';

  @override
  String get profileMonochromacy => 'Monochromacy (ไม่เห็นสี)';

  @override
  String get darkModeLabel => 'โหมดมืด';

  @override
  String get accentLabel => 'สีเน้น';

  @override
  String get accentBlue => 'ฟ้า';

  @override
  String get accentTeal => 'เขียวน้ำทะเล';

  @override
  String get accentPurple => 'ม่วง';

  @override
  String get sampleCardTitle => 'การ์ดตัวอย่าง';

  @override
  String get samplePrimaryText => 'ข้อความหลัก: อ่านง่ายในทุกธีม';

  @override
  String get sampleSecondaryText => 'ข้อความรอง: ใช้กับคำอธิบายและคำแนะนำ';

  @override
  String get sampleLinkText => 'ข้อความสีหลัก';

  @override
  String get buttonEnabled => 'ปุ่ม';

  @override
  String get buttonDisabled => 'ปุ่มที่กดไม่ได้';

  @override
  String get statusSectionTitle => 'สถานะ';

  @override
  String get statusSuccess => 'สำเร็จ';

  @override
  String get statusWarning => 'คำเตือน';

  @override
  String get statusError => 'ผิดพลาด';

  @override
  String get tokensSectionTitle => 'Color token';
}
