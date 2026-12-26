import 'package:material_ui/material_ui.dart';

/// ระยะเวลาและ curve ของ microinteraction ทั้งแอป (ใช้ที่เดียวกันทุกหน้า)
///
/// ผู้ใช้เปิด "ลดการเคลื่อนไหว" ของระบบ ([MediaQueryData.disableAnimations])
/// แล้ว [of] คืน [Duration.zero] ให้ทุก animation จบทันที ส่วน haptic ยังทำงานตามปกติ
abstract final class Motion {
  /// กดปุ่ม / ย่อขยายสั้น ๆ
  static const Duration fast = Duration(milliseconds: 120);

  /// แสดงหรือซ่อนองค์ประกอบ เช่น การ์ดผลลัพธ์ แบนเนอร์
  static const Duration medium = Duration(milliseconds: 280);

  /// เด้งของป้าย เปิด/ปิด
  static const Duration bounce = Duration(milliseconds: 320);

  /// แสงแฟลชเมื่อถ่ายภาพ
  static const Duration flash = Duration(milliseconds: 220);

  /// เวลาที่ตัวบอกระดับซูมค้างอยู่ก่อนจางหาย
  static const Duration zoomIndicatorHold = Duration(milliseconds: 1500);

  /// กล้องเลื่อนซูมเข้า/ออกเองอัตโนมัติ (เช่น ล็อกไฟจราจร)
  static const Duration cameraZoom = Duration(milliseconds: 380);

  /// หน้าจอขยายออกจากปุ่มที่กด และหดกลับเมื่อย้อน
  static const Duration reveal = Duration(milliseconds: 320);
  static const Curve revealCurve = Curves.easeInOutCubic;

  /// curve ของการเลื่อนซูมกล้อง: ออกตัวและหยุดนุ่ม ๆ ไม่กระชาก
  static const Curve cameraZoomCurve = Curves.easeInOutCubic;

  /// ระยะห่างของ animation ที่ทยอยแสดง (stagger)
  static const Duration stagger = Duration(milliseconds: 60);

  /// ความเร็วของ skeleton shimmer หนึ่งรอบ
  static const Duration shimmer = Duration(milliseconds: 1300);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// ผู้ใช้ขอให้ลดการเคลื่อนไหวหรือไม่
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// ระยะเวลาจริงที่ควรใช้ ([Duration.zero] เมื่อลดการเคลื่อนไหว)
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
