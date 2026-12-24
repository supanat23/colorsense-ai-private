import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';

/// สัญลักษณ์ ColorSym (https://colorsym.com) สัญญาอนุญาต CC BY-SA 4.0
///
/// ไฟล์ SVG อยู่ใน `assets/colorsym/` ใช้ตามต้นฉบับ ไม่วาดใหม่ ไม่แก้รูปทรง
/// มีเพียงการเปลี่ยนสีเส้นตอนแสดงผล (ดู [ColorSymSymbol])
///
/// รหัสเป็นตัวอักษรเดียวตามระบบ ColorSym:
/// สีหลัก R แดง, Y เหลือง, B น้ำเงิน, K ดำ, W ขาว
/// สีผสม O ส้ม, G เขียว, N น้ำตาล, V ม่วง, P ชมพู, A เทา
const Map<String, String> colorSymSymbols = {
  'R': 'assets/colorsym/icon_R.svg',
  'Y': 'assets/colorsym/icon_Y.svg',
  'B': 'assets/colorsym/icon_B.svg',
  'K': 'assets/colorsym/icon_K.svg',
  'W': 'assets/colorsym/icon_W.svg',
  'O': 'assets/colorsym/icon_O.svg',
  'G': 'assets/colorsym/icon_G.svg',
  'N': 'assets/colorsym/icon_N.svg',
  'V': 'assets/colorsym/icon_V.svg',
  'P': 'assets/colorsym/icon_P.svg',
  'A': 'assets/colorsym/icon_A.svg',
};

/// มีสัญลักษณ์ของ [code] แล้วหรือไม่
bool hasColorSymSymbol(String code) => colorSymSymbols.containsKey(code);

/// รายชื่อ code ที่ยังไม่มีรูปสัญลักษณ์ (เรียงตามตัวอักษร ไม่ซ้ำ)
List<String> missingColorSymCodes(Iterable<String> codes) =>
    (codes.where((c) => !hasColorSymSymbol(c)).toSet().toList()..sort());

/// code ที่เตือนไปแล้ว (เตือนครั้งเดียวต่อ code)
final Set<String> _warnedCodes = {};

@visibleForTesting
Set<String> get warnedColorSymCodes => Set.unmodifiable(_warnedCodes);

@visibleForTesting
void resetColorSymWarnings() => _warnedCodes.clear();

/// รูปในไฟล์ต้นฉบับกินที่แค่ครึ่งกลางของภาพ จึงขยายทั้งภาพเท่ากันทุกด้าน
/// ให้เส้นใหญ่ขึ้นโดยรูปทรงและตำแหน่งในกรอบไม่เปลี่ยน
const double colorSymArtScale = 1.35;

/// สัญลักษณ์ ColorSym ของ [code] ในกรอบสี่เหลี่ยมมน ขนาด [size] x [size]
///
/// กรอบช่วยให้รู้ว่าเป็นสัญลักษณ์ ไม่ใช่เครื่องหมายหรือไอคอนปุ่ม
/// และช่วยให้เห็นว่าจุดหรือขีดอยู่บน กลาง หรือล่าง
/// เส้นใช้ `textPrimary` ของธีมเพื่อให้ contrast ผ่าน
/// ถ้าไม่มี code นี้ จะคืนช่องว่างขนาดเท่าเดิม (ไม่เดารูป) และ log เตือน
class ColorSymSymbol extends StatelessWidget {
  const ColorSymSymbol({super.key, required this.code, this.size = 32});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = colorSymSymbols[code];
    if (asset == null) {
      if (_warnedCodes.add(code)) {
        debugPrint('ColorSym: ไม่มีสัญลักษณ์ของ "$code" แสดงช่องว่างแทน');
      }
      return SizedBox(
        key: ValueKey('colorSymMissing_$code'),
        width: size,
        height: size,
      );
    }
    final t = context.tokens;
    final art = size * colorSymArtScale;
    return ExcludeSemantics(
      child: Container(
        key: ValueKey('colorSymFrame_$code'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(size * 0.22),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.22),
          border: Border.all(
            color: t.textPrimary,
            width: (size * 0.05).clamp(1.5, 3.0),
          ),
        ),
        child: OverflowBox(
          maxWidth: art,
          maxHeight: art,
          child: SvgPicture.asset(
            asset,
            key: ValueKey('colorSym_$code'),
            width: art,
            height: art,
            colorFilter: ColorFilter.mode(t.textPrimary, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
