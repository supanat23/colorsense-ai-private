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

  @override
  String get languageLabel => 'ภาษา';

  @override
  String get languageSystem => 'ตามภาษาของเครื่อง';

  @override
  String get languageThai => 'ไทย';

  @override
  String get languageEnglish => 'English';

  @override
  String get fontScaleLabel => 'ขนาดตัวอักษร';

  @override
  String get fontScaleNormal => 'ปกติ';

  @override
  String get fontScaleLarge => 'ใหญ่';

  @override
  String get fontScaleExtraLarge => 'ใหญ่มาก';

  @override
  String get screenWelcome => 'ยินดีต้อนรับและเลือกภาษา';

  @override
  String get screenScreening => 'คัดกรองสายตาเบื้องต้น';

  @override
  String get screenVisionProfile => 'รูปแบบการมองเห็นสี';

  @override
  String get screenDashboard => 'หน้าหลัก';

  @override
  String get screenAnalyze => 'วิเคราะห์สี';

  @override
  String get screenFood => 'ความสุกและความสดของอาหาร';

  @override
  String get screenFashion => 'จับคู่สีเสื้อผ้า';

  @override
  String get screenTraffic => 'ผู้ช่วยสัญญาณไฟจราจร';

  @override
  String get screenHistory => 'ประวัติ';

  @override
  String get screenSettings => 'ตั้งค่า';

  @override
  String get subtitleAnalyze => 'ถ่ายภาพหรือเลือกภาพเพื่อบอกชื่อสี';

  @override
  String get subtitleFood => 'ดูความสุกของผลไม้จากสี';

  @override
  String get subtitleFashion => 'หาสีที่เข้ากัน';

  @override
  String get subtitleTraffic => 'ช่วยอ่านสีสัญญาณไฟจราจร';

  @override
  String get subtitleHistory => 'ผลที่บันทึกไว้';

  @override
  String get subtitleSettings => 'ภาษา การแสดงผล เสียง และความเป็นส่วนตัว';

  @override
  String get dashboardMainMenu => 'เมนูหลัก';

  @override
  String get dashboardMoreMenu => 'เมนูเพิ่มเติม';

  @override
  String dashboardCurrentProfile(String profile) {
    return 'รูปแบบการมองเห็น: $profile';
  }

  @override
  String get placeholderBody => 'หน้านี้จะพร้อมใช้งานในขั้นตอนถัดไป';

  @override
  String get disclaimerScreening =>
      'นี่เป็นการคัดกรองเบื้องต้นเท่านั้น ไม่ใช่การวินิจฉัยทางการแพทย์';

  @override
  String get disclaimerFood =>
      'ผลจากภาพไม่สามารถยืนยันความปลอดภัยของอาหารได้ หากสงสัยไม่ควรรับประทาน';

  @override
  String get disclaimerTraffic =>
      'ใช้ประกอบการตัดสินใจเท่านั้น ต้องสังเกตสภาพแวดล้อมและสัญญาณจริงทุกครั้ง';

  @override
  String get offlineFoodLimitation =>
      'การประเมินเนื้อหมูด้วย AI ต้องใช้อินเทอร์เน็ต ส่วนผลไม้ใช้งานออฟไลน์ได้';
}
