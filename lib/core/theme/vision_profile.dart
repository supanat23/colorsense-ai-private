/// รูปแบบการมองเห็นสีที่แอปรองรับ ใช้เลือกชุดสีของ UI เท่านั้น
/// (ไม่มีผลกับค่าสีที่วัดได้จากภาพ)
enum VisionProfile { normal, protanopia, deuteranopia, tritanopia, monochromacy }

/// โหมดความสว่างที่ผู้ใช้เลือก แยกจาก [VisionProfile]
enum AppThemeMode { light, dark, system }

/// สีเน้น (accent) ที่ผู้ใช้ Normal Vision เลือกได้
///
/// ทุกตัวเลือกใช้สีที่อยู่ในชุด normal อยู่แล้วและผ่านเกณฑ์ contrast
/// ของคู่ accent (3:1 บน background และ surface) ทั้ง Light และ Dark
enum NormalAccent {
  /// ฟ้า: ใช้ค่า primary ของธีม normal
  blue,

  /// เขียวน้ำทะเล: ใช้ค่า secondary ของธีม normal
  teal,

  /// ม่วง: ค่า accent เดิมของธีม normal (ค่าเริ่มต้น)
  purple,
}
