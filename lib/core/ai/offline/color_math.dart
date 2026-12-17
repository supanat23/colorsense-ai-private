import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show immutable;

/// คณิตศาสตร์ของสี: sRGB → linear → XYZ (D65) → CIELAB และ CIEDE2000
///
/// อ้างอิง:
/// - sRGB: IEC 61966-2-1 (เมทริกซ์ RGB → XYZ ของจุดขาว D65)
/// - CIELAB: CIE 15 (ε = 216/24389, κ = 24389/27)
/// - CIEDE2000: G. Sharma, W. Wu, E. N. Dalal (2005), "The CIEDE2000
///   color-difference formula: Implementation notes, supplementary test data,
///   and mathematical observations", Color Research & Application 30(1)

/// ค่าสีในระบบ CIELAB
@immutable
class Lab {
  const Lab(this.l, this.a, this.b);

  final double l;
  final double a;
  final double b;

  List<double> toList() => [l, a, b];

  @override
  bool operator ==(Object other) =>
      other is Lab && other.l == l && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(l, a, b);

  @override
  String toString() =>
      'Lab(${l.toStringAsFixed(2)}, ${a.toStringAsFixed(2)}, ${b.toStringAsFixed(2)})';
}

/// ค่าสีในระบบ CIE XYZ (Y ของสีขาว = 1)
@immutable
class Xyz {
  const Xyz(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  @override
  String toString() => 'Xyz($x, $y, $z)';
}

/// จุดขาวอ้างอิง D65 (2°) ที่สอดคล้องกับเมทริกซ์ sRGB
const Xyz d65White = Xyz(0.95047, 1.0, 1.08883);

/// แปลงค่าช่องสี sRGB (0..1) ที่ผ่าน gamma แล้ว เป็นค่าเชิงเส้น (0..1)
double srgbToLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

/// แปลงค่า RGB 0..255 เป็น CIE XYZ (D65)
Xyz rgbToXyz(int r, int g, int b) {
  final rl = srgbToLinear(r / 255);
  final gl = srgbToLinear(g / 255);
  final bl = srgbToLinear(b / 255);
  return Xyz(
    0.4124564 * rl + 0.3575761 * gl + 0.1804375 * bl,
    0.2126729 * rl + 0.7151522 * gl + 0.0721750 * bl,
    0.0193339 * rl + 0.1191920 * gl + 0.9503041 * bl,
  );
}

const double _epsilon = 216 / 24389;
const double _kappa = 24389 / 27;

double _labF(double t) =>
    t > _epsilon ? math.pow(t, 1 / 3).toDouble() : (_kappa * t + 16) / 116;

/// แปลง XYZ เป็น CIELAB โดยใช้จุดขาว [white]
Lab xyzToLab(Xyz xyz, {Xyz white = d65White}) {
  final fx = _labF(xyz.x / white.x);
  final fy = _labF(xyz.y / white.y);
  final fz = _labF(xyz.z / white.z);
  return Lab(116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

/// แปลงค่า RGB 0..255 (sRGB) เป็น CIELAB (D65)
Lab rgbToLab(int r, int g, int b) => xyzToLab(rgbToXyz(r, g, b));

double _deg(double rad) => rad * 180 / math.pi;
double _rad(double deg) => deg * math.pi / 180;

/// ความต่างของสี CIEDE2000 (ΔE00) ระหว่าง [lab1] และ [lab2]
///
/// [kL], [kC], [kH] คือ parametric factor (ค่ามาตรฐาน = 1)
/// เขียนตามขั้นตอนในบทความของ Sharma et al. (2005) สมการ (1)–(22)
double ciede2000(
  Lab lab1,
  Lab lab2, {
  double kL = 1,
  double kC = 1,
  double kH = 1,
}) {
  // ขั้นที่ 1: C'ᵢ และ h'ᵢ
  final c1 = math.sqrt(lab1.a * lab1.a + lab1.b * lab1.b);
  final c2 = math.sqrt(lab2.a * lab2.a + lab2.b * lab2.b);
  final cBar = (c1 + c2) / 2;
  final cBar7 = math.pow(cBar, 7).toDouble();
  final g = 0.5 * (1 - math.sqrt(cBar7 / (cBar7 + math.pow(25, 7))));

  final a1p = (1 + g) * lab1.a;
  final a2p = (1 + g) * lab2.a;
  final c1p = math.sqrt(a1p * a1p + lab1.b * lab1.b);
  final c2p = math.sqrt(a2p * a2p + lab2.b * lab2.b);

  double hueAngle(double b, double ap) {
    if (b == 0 && ap == 0) return 0;
    final h = _deg(math.atan2(b, ap));
    return h < 0 ? h + 360 : h;
  }

  final h1p = hueAngle(lab1.b, a1p);
  final h2p = hueAngle(lab2.b, a2p);

  // ขั้นที่ 2: ΔL', ΔC', ΔH'
  final dLp = lab2.l - lab1.l;
  final dCp = c2p - c1p;

  double dhp;
  if (c1p * c2p == 0) {
    dhp = 0;
  } else {
    dhp = h2p - h1p;
    if (dhp > 180) {
      dhp -= 360;
    } else if (dhp < -180) {
      dhp += 360;
    }
  }
  final dHp = 2 * math.sqrt(c1p * c2p) * math.sin(_rad(dhp / 2));

  // ขั้นที่ 3: ค่าเฉลี่ยและฟังก์ชันถ่วงน้ำหนัก
  final lBarP = (lab1.l + lab2.l) / 2;
  final cBarP = (c1p + c2p) / 2;

  double hBarP;
  if (c1p * c2p == 0) {
    hBarP = h1p + h2p;
  } else if ((h1p - h2p).abs() <= 180) {
    hBarP = (h1p + h2p) / 2;
  } else if (h1p + h2p < 360) {
    hBarP = (h1p + h2p + 360) / 2;
  } else {
    hBarP = (h1p + h2p - 360) / 2;
  }

  final t =
      1 -
      0.17 * math.cos(_rad(hBarP - 30)) +
      0.24 * math.cos(_rad(2 * hBarP)) +
      0.32 * math.cos(_rad(3 * hBarP + 6)) -
      0.20 * math.cos(_rad(4 * hBarP - 63));

  final dTheta = 30 * math.exp(-math.pow((hBarP - 275) / 25, 2));
  final cBarP7 = math.pow(cBarP, 7).toDouble();
  final rc = 2 * math.sqrt(cBarP7 / (cBarP7 + math.pow(25, 7)));
  final lMinus50Sq = math.pow(lBarP - 50, 2);
  final sl = 1 + 0.015 * lMinus50Sq / math.sqrt(20 + lMinus50Sq);
  final sc = 1 + 0.045 * cBarP;
  final sh = 1 + 0.015 * cBarP * t;
  final rt = -math.sin(_rad(2 * dTheta)) * rc;

  final lTerm = dLp / (kL * sl);
  final cTerm = dCp / (kC * sc);
  final hTerm = dHp / (kH * sh);
  return math.sqrt(
    lTerm * lTerm + cTerm * cTerm + hTerm * hTerm + rt * cTerm * hTerm,
  );
}
