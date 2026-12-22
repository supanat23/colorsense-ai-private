import 'package:material_ui/material_ui.dart';

/// สีประจำตัวของน้องหมึก (มาสคอตของ CS Orb)
///
/// เป็นสีของภาพประกอบ ไม่ใช่สีของ UI จึงคงเดิมทุกธีมและทุกรูปแบบการมองเห็น
/// และไม่ใช้สื่อความหมายใด ๆ (สถานะของ Orb สื่อด้วยไอคอน ข้อความ และท่าทาง)
abstract final class MascotPalette {
  static const Color headLight = Color(0xFF9A8CFF);
  static const Color head = Color(0xFF6A5AE0);
  static const Color headDark = Color(0xFF4A3BB5);
  static const Color ink = Color(0xFF1E1840);
  static const Color cheek = Color(0xFFFF8FB8);
  static const Color glint = Color(0xFFFFFFFF);
  static const Color mouth = Color(0xFFB23A6B);

  /// หนวด 7 เส้น 7 สี เรียงแบบสายรุ้งจากซ้ายไปขวา
  static const List<Color> tentacles = [
    Color(0xFFFF4D5E),
    Color(0xFFFF9330),
    Color(0xFFFFD23F),
    Color(0xFF45C96B),
    Color(0xFF2FB7E8),
    Color(0xFF4C6FFF),
    Color(0xFFB05CF0),
  ];
}
