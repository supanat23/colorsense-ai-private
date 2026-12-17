import 'dart:math' as math;
import 'dart:ui' show Color;

/// คำนวณ Contrast ตาม WCAG 2.x ให้ได้ผลเดียวกับ tools/contrast_check.py

/// แปลง HEX `#RRGGBB` เป็นค่า (r, g, b) แบบ 8 บิต
(int, int, int) hexToRgb(String hex) {
  final h = hex.startsWith('#') ? hex.substring(1) : hex;
  if (h.length != 6) {
    throw FormatException('ต้องเป็น HEX 6 หลัก เช่น #1F5FA8', hex);
  }
  final v = int.parse(h, radix: 16);
  return ((v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF);
}

/// แปลง HEX `#RRGGBB` เป็น [Color] ที่ทึบแสง
Color colorFromHex(String hex) {
  final (r, g, b) = hexToRgb(hex);
  return Color.fromARGB(0xFF, r, g, b);
}

/// แปลง [Color] เป็น HEX `#RRGGBB` (ไม่รวม alpha)
String colorToHex(Color c) {
  String two(double v) =>
      (v * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${two(c.r)}${two(c.g)}${two(c.b)}'.toUpperCase();
}

double _linearize(int channel) {
  final c = channel / 255.0;
  return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

/// Relative luminance ของสี HEX ตาม WCAG 2.x (ค่า 0 ถึง 1)
double relativeLuminance(String hex) {
  final (r, g, b) = hexToRgb(hex);
  return 0.2126 * _linearize(r) + 0.7152 * _linearize(g) + 0.0722 * _linearize(b);
}

/// Contrast ratio ระหว่างสอง HEX (1 ถึง 21) ลำดับของสีไม่มีผล
double contrastRatio(String a, String b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Contrast ratio ระหว่างสอง [Color]
double contrastRatioOf(Color a, Color b) =>
    contrastRatio(colorToHex(a), colorToHex(b));

/// คู่สีที่ต้องตรวจในทุกธีม
class ContrastCheck {
  const ContrastCheck(this.foreground, this.background, this.minimum, this.kind);

  /// ชื่อ token ของสีหน้า
  final String foreground;

  /// ชื่อ token ของสีพื้น
  final String background;

  /// เกณฑ์ขั้นต่ำ เช่น 4.5 หรือ 3.0
  final double minimum;

  /// ประเภทของคู่สี (ใช้ในรายงาน)
  final String kind;

  @override
  String toString() => '$foreground / $background';
}

/// รายการเดียวกับ CHECKS ใน tools/contrast_check.py (26 คู่ต่อธีม)
const List<ContrastCheck> contrastChecks = [
  ContrastCheck('textPrimary', 'background', 4.5, 'text'),
  ContrastCheck('textPrimary', 'surface', 4.5, 'text'),
  ContrastCheck('textPrimary', 'surfaceVariant', 4.5, 'text'),
  ContrastCheck('textSecondary', 'background', 4.5, 'text'),
  ContrastCheck('textSecondary', 'surface', 4.5, 'text'),
  ContrastCheck('textSecondary', 'surfaceVariant', 4.5, 'text'),
  ContrastCheck('primary', 'background', 4.5, 'text/link'),
  ContrastCheck('primary', 'surface', 4.5, 'text/link'),
  ContrastCheck('secondary', 'background', 4.5, 'text'),
  ContrastCheck('secondary', 'surface', 4.5, 'text'),
  ContrastCheck('buttonText', 'button', 4.5, 'button text'),
  ContrastCheck('button', 'background', 3.0, 'ui: button'),
  ContrastCheck('button', 'surface', 3.0, 'ui: button'),
  ContrastCheck('accent', 'background', 3.0, 'ui: orb/highlight'),
  ContrastCheck('accent', 'surface', 3.0, 'ui: orb/highlight'),
  ContrastCheck('border', 'background', 3.0, 'ui: border'),
  ContrastCheck('border', 'surface', 3.0, 'ui: border'),
  ContrastCheck('focus', 'background', 3.0, 'ui: focus ring'),
  ContrastCheck('focus', 'surface', 3.0, 'ui: focus ring'),
  ContrastCheck('success', 'background', 4.5, 'status text'),
  ContrastCheck('success', 'surface', 4.5, 'status text'),
  ContrastCheck('warning', 'background', 4.5, 'status text'),
  ContrastCheck('warning', 'surface', 4.5, 'status text'),
  ContrastCheck('error', 'background', 4.5, 'status text'),
  ContrastCheck('error', 'surface', 4.5, 'status text'),
  ContrastCheck('disabled', 'surface', 3.0, 'disabled (own target)'),
];
