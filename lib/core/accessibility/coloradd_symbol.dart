import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';

/// สร้าง painter ของสัญลักษณ์หนึ่งตัว โดยรับสีเส้นจากธีม
typedef ColorAddPainterFactory = CustomPainter Function(Color stroke);

/// สัญลักษณ์ ColorADD ที่วาดตามคู่มือทางการแล้ว (code → painter)
///
/// ยังว่างอยู่: กำลังขออนุญาตและรอคู่มือทางการจาก ColorADD
/// ห้ามเพิ่มรูปที่เดาเอง ให้เพิ่มเฉพาะที่วาดตามไฟล์ใน `assets/coloradd/source/`
const Map<String, ColorAddPainterFactory> colorAddSymbols = {};

/// มีสัญลักษณ์ของ [code] ในคู่มือแล้วหรือไม่
bool hasColorAddSymbol(String code) => colorAddSymbols.containsKey(code);

/// รายชื่อ code ที่ยังไม่มีรูปสัญลักษณ์ (เรียงตามตัวอักษร ไม่ซ้ำ)
List<String> missingColorAddCodes(Iterable<String> codes) =>
    (codes.where((c) => !hasColorAddSymbol(c)).toSet().toList()..sort());

/// code ที่เตือนไปแล้ว (เตือนครั้งเดียวต่อ code)
final Set<String> _warnedCodes = {};

@visibleForTesting
Set<String> get warnedColorAddCodes => Set.unmodifiable(_warnedCodes);

@visibleForTesting
void resetColorAddWarnings() => _warnedCodes.clear();

/// สัญลักษณ์ ColorADD ของ [code] ขนาด [size] x [size]
///
/// เส้นใช้ `textPrimary` ของธีมเพื่อให้ contrast ผ่าน
/// ถ้ายังไม่มี code นี้ในคู่มือ จะคืนช่องว่างขนาดเท่าเดิม (ไม่เดารูป) และ log เตือน
class ColorAddSymbol extends StatelessWidget {
  const ColorAddSymbol({super.key, required this.code, this.size = 32});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final factory = colorAddSymbols[code];
    if (factory == null) {
      if (_warnedCodes.add(code)) {
        debugPrint(
          'ColorADD: ยังไม่มีสัญลักษณ์ของ "$code" ในคู่มือ แสดงช่องว่างแทน',
        );
      }
      return SizedBox(
        key: ValueKey('colorAddMissing_$code'),
        width: size,
        height: size,
      );
    }
    return ExcludeSemantics(
      child: CustomPaint(
        key: ValueKey('colorAdd_$code'),
        size: Size.square(size),
        painter: factory(context.tokens.textPrimary),
      ),
    );
  }
}
