import 'dart:math' as math;

/// ประเภทของแผ่นภาพคัดกรอง
///
/// - [control] แผ่นควบคุม ต่างกันที่ความสว่าง ทุกคนควรอ่านได้
/// - [protan] ตัวเลขต่างจากพื้นเฉพาะการกระตุ้นเซลล์รูปกรวย L
/// - [deutan] ต่างเฉพาะเซลล์รูปกรวย M
/// - [tritan] ต่างเฉพาะเซลล์รูปกรวย S
enum PlateKind { control, protan, deutan, tritan }

/// ข้อกำหนดของแผ่นภาพหนึ่งแผ่น
class PlateSpec {
  const PlateSpec({
    required this.id,
    required this.kind,
    required this.digit,
    required this.seed,
    required this.contrast,
  });

  final String id;
  final PlateKind kind;

  /// ตัวเลข 1 หลักที่ซ่อนอยู่ (0–9)
  final int digit;

  /// seed คงที่ ทำให้ภาพเหมือนเดิมทุกครั้ง
  final int seed;

  /// สำหรับแผ่นแนวสับสน: cone contrast ของตัวเลขเทียบกับพื้น (เช่น 0.12 = 12%)
  /// สำหรับแผ่นควบคุม: สัดส่วนความสว่างของตัวเลขเทียบกับพื้น
  final double contrast;
}

/// จุดหนึ่งจุดบนแผ่น พิกัดอยู่ในกรอบ 0..1 (ศูนย์กลางแผ่น 0.5, 0.5 รัศมีแผ่น 0.5)
class PlateDot {
  const PlateDot(
    this.x,
    this.y,
    this.radius,
    this.figure,
    this.r,
    this.g,
    this.b,
  );

  final double x;
  final double y;
  final double radius;

  /// อยู่ในตัวเลขหรือไม่
  final bool figure;

  /// ค่าสี sRGB 8 บิต (สิ่งเร้าทดสอบ คงที่ ไม่ขึ้นกับธีม)
  final int r;
  final int g;
  final int b;
}

/// สีพื้นของแผ่น (เหมือนกระดาษ) เป็นสิ่งเร้าทดสอบ ไม่ขึ้นกับธีม
const plateBackgroundRgb = (r: 0xF2, g: 0xEF, b: 0xE8);

/// ชุดแผ่นภาพคัดกรอง 10 แผ่น สลับประเภทกันเพื่อไม่ให้เดาได้
///
/// แผ่นทั้งหมดสร้างขึ้นเองด้วยโค้ด (ไม่ได้ใช้ภาพ Ishihara ต้นฉบับ)
/// และยังไม่ผ่านการตรวจสอบความแม่นยำทางคลินิก
const List<PlateSpec> screeningPlates = [
  PlateSpec(
    id: 'c1',
    kind: PlateKind.control,
    digit: 7,
    seed: 1101,
    contrast: 0.45,
  ),
  PlateSpec(
    id: 'p1',
    kind: PlateKind.protan,
    digit: 5,
    seed: 2201,
    contrast: 0.14,
  ),
  PlateSpec(
    id: 'd1',
    kind: PlateKind.deutan,
    digit: 6,
    seed: 3301,
    contrast: 0.14,
  ),
  PlateSpec(
    id: 't1',
    kind: PlateKind.tritan,
    digit: 4,
    seed: 4401,
    contrast: 0.60,
  ),
  PlateSpec(
    id: 'p2',
    kind: PlateKind.protan,
    digit: 2,
    seed: 2202,
    contrast: 0.11,
  ),
  PlateSpec(
    id: 'd2',
    kind: PlateKind.deutan,
    digit: 3,
    seed: 3302,
    contrast: 0.11,
  ),
  PlateSpec(
    id: 't2',
    kind: PlateKind.tritan,
    digit: 9,
    seed: 4402,
    contrast: 0.45,
  ),
  PlateSpec(
    id: 'p3',
    kind: PlateKind.protan,
    digit: 8,
    seed: 2203,
    contrast: 0.09,
  ),
  PlateSpec(
    id: 'd3',
    kind: PlateKind.deutan,
    digit: 0,
    seed: 3303,
    contrast: 0.09,
  ),
  PlateSpec(
    id: 'c2',
    kind: PlateKind.control,
    digit: 1,
    seed: 1102,
    contrast: 0.45,
  ),
];

// ---------------------------------------------------------------------------
// สีตามแนวสับสน (confusion line)
//
// แปลง linear sRGB เป็นการกระตุ้นเซลล์รูปกรวย LMS ด้วยเมทริกซ์ของ
// Viénot, Brettel & Mollon (1999) แล้วให้สีตัวเลขต่างจากพื้นเฉพาะแกนเดียว
// (L สำหรับ protan, M สำหรับ deutan, S สำหรับ tritan) ผู้ที่ขาดเซลล์ชนิดนั้น
// จะเห็นสองสีนี้เป็นสีเดียวกัน ส่วนผู้มองเห็นปกติแยกได้
// ---------------------------------------------------------------------------

const List<List<double>> rgbToLmsMatrix = [
  [17.8824, 43.5161, 4.11935],
  [3.45565, 27.1554, 3.86714],
  [0.0299566, 0.184309, 1.46709],
];

final List<List<double>> lmsToRgbMatrix = _invert3(rgbToLmsMatrix);

List<double> linearRgbToLms(List<double> rgb) => _mul(rgbToLmsMatrix, rgb);
List<double> lmsToLinearRgb(List<double> lms) => _mul(lmsToRgbMatrix, lms);

/// สีพื้น (linear sRGB) ของแต่ละประเภท เลือกให้สีตัวเลขยังอยู่ในขอบเขตสีของจอ
const Map<PlateKind, List<double>> _baseLinear = {
  PlateKind.control: [0.30, 0.22, 0.10],
  PlateKind.protan: [0.20, 0.20, 0.12],
  PlateKind.deutan: [0.20, 0.20, 0.12],
  PlateKind.tritan: [0.18, 0.20, 0.10],
};

/// ความสว่างที่สุ่มรายจุด (±12%) เพื่อไม่ให้แยกตัวเลขได้ด้วยความสว่าง
const double luminanceJitter = 0.12;

/// สีพื้นและสีตัวเลข (linear sRGB) ก่อนสุ่มความสว่าง
({List<double> background, List<double> figure}) plateColors(PlateSpec spec) {
  final base = _baseLinear[spec.kind]!;
  if (spec.kind == PlateKind.control) {
    return (
      background: base,
      figure: [for (final c in base) c * spec.contrast],
    );
  }
  final lms = linearRgbToLms(base);
  final axis = switch (spec.kind) {
    PlateKind.protan => 0,
    PlateKind.deutan => 1,
    _ => 2,
  };
  final shifted = [...lms]..[axis] = lms[axis] * (1 + spec.contrast);
  return (background: base, figure: lmsToLinearRgb(shifted));
}

int _toSrgb8(double linear) {
  final c = linear.clamp(0.0, 1.0);
  final s = c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return (s * 255).round().clamp(0, 255);
}

// ---------------------------------------------------------------------------
// ตำแหน่งจุดและรูปตัวเลข
// ---------------------------------------------------------------------------

/// เส้นของตัวเลขแต่ละตัวในกรอบ 0..1 (ลากต่อกันเป็นเส้นหนา)
final Map<int, List<List<(double, double)>>> _digitStrokes = {
  0: [_ellipse(0.5, 0.5, 0.30, 0.44)],
  1: [
    [(0.32, 0.22), (0.55, 0.05), (0.55, 0.95)],
  ],
  2: [
    [
      (0.18, 0.26),
      (0.32, 0.08),
      (0.66, 0.08),
      (0.82, 0.26),
      (0.76, 0.46),
      (0.18, 0.94),
      (0.86, 0.94),
    ],
  ],
  3: [
    [
      (0.18, 0.10),
      (0.80, 0.10),
      (0.46, 0.44),
      (0.74, 0.54),
      (0.82, 0.76),
      (0.62, 0.94),
      (0.32, 0.94),
      (0.16, 0.84),
    ],
  ],
  4: [
    [(0.66, 0.95), (0.66, 0.05), (0.14, 0.66), (0.88, 0.66)],
  ],
  5: [
    [
      (0.82, 0.07),
      (0.28, 0.07),
      (0.22, 0.46),
      (0.58, 0.40),
      (0.82, 0.58),
      (0.78, 0.84),
      (0.52, 0.95),
      (0.18, 0.88),
    ],
  ],
  6: [
    [
      (0.76, 0.08),
      (0.44, 0.10),
      (0.24, 0.36),
      (0.20, 0.70),
      (0.34, 0.93),
      (0.66, 0.93),
      (0.82, 0.72),
      (0.66, 0.50),
      (0.36, 0.52),
      (0.22, 0.66),
    ],
  ],
  7: [
    [(0.14, 0.07), (0.86, 0.07), (0.40, 0.95)],
  ],
  8: [_ellipse(0.5, 0.27, 0.22, 0.20), _ellipse(0.5, 0.71, 0.28, 0.23)],
  9: [
    [
      for (final p in [
        (0.76, 0.08),
        (0.44, 0.10),
        (0.24, 0.36),
        (0.20, 0.70),
        (0.34, 0.93),
        (0.66, 0.93),
        (0.82, 0.72),
        (0.66, 0.50),
        (0.36, 0.52),
        (0.22, 0.66),
      ])
        (1 - p.$1, 1 - p.$2),
    ],
  ],
};

List<(double, double)> _ellipse(double cx, double cy, double rx, double ry) => [
  for (var i = 0; i <= 36; i++)
    (
      cx + rx * math.cos(i * math.pi / 18),
      cy + ry * math.sin(i * math.pi / 18),
    ),
];

/// กรอบของตัวเลขบนแผ่น และความหนาครึ่งหนึ่งของเส้น (หน่วยเดียวกับพิกัดจุด)
const double _digitLeft = 0.29,
    _digitTop = 0.19,
    _digitWidth = 0.42,
    _digitHeight = 0.62;
const double _strokeHalfWidth = 0.055;

/// จุด (x, y) บนแผ่นอยู่ในเส้นของตัวเลข [digit] หรือไม่
bool isInDigit(int digit, double x, double y) {
  for (final stroke in _digitStrokes[digit]!) {
    for (var i = 0; i + 1 < stroke.length; i++) {
      final a = stroke[i], b = stroke[i + 1];
      final d = _distanceToSegment(
        x,
        y,
        _digitLeft + a.$1 * _digitWidth,
        _digitTop + a.$2 * _digitHeight,
        _digitLeft + b.$1 * _digitWidth,
        _digitTop + b.$2 * _digitHeight,
      );
      if (d < _strokeHalfWidth) return true;
    }
  }
  return false;
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final dx = bx - ax, dy = by - ay;
  final len2 = dx * dx + dy * dy;
  final t = len2 == 0
      ? 0.0
      : (((px - ax) * dx + (py - ay) * dy) / len2).clamp(0.0, 1.0);
  final cx = ax + t * dx - px, cy = ay + t * dy - py;
  return math.sqrt(cx * cx + cy * cy);
}

/// ขนาดจุด (รัศมี) วางจากใหญ่ไปเล็ก
const List<double> _dotRadii = [0.028, 0.022, 0.018, 0.014, 0.011, 0.008];
const double _dotGap = 0.003;
const double _plateRadius = 0.49;

final Map<String, List<PlateDot>> _cache = {};

/// สร้างจุดทั้งหมดของแผ่น ผลเหมือนเดิมทุกครั้งสำหรับ spec เดิม
List<PlateDot> generatePlate(PlateSpec spec) => _cache.putIfAbsent(
  '${spec.id}|${spec.seed}|${spec.digit}|${spec.contrast}',
  () => _generate(spec),
);

List<PlateDot> _generate(PlateSpec spec) {
  final rnd = math.Random(spec.seed);
  final colors = plateColors(spec);
  final placed = <(double, double, double)>[];
  for (final r in _dotRadii) {
    for (var attempt = 0; attempt < 5000; attempt++) {
      final x = 0.5 + (rnd.nextDouble() * 2 - 1) * _plateRadius;
      final y = 0.5 + (rnd.nextDouble() * 2 - 1) * _plateRadius;
      final fromCenter = math.sqrt(
        (x - 0.5) * (x - 0.5) + (y - 0.5) * (y - 0.5),
      );
      if (fromCenter + r > _plateRadius) continue;
      var free = true;
      for (final p in placed) {
        final dx = p.$1 - x, dy = p.$2 - y, min = p.$3 + r + _dotGap;
        if (dx * dx + dy * dy < min * min) {
          free = false;
          break;
        }
      }
      if (free) placed.add((x, y, r));
    }
  }
  return [for (final p in placed) _dot(p, spec, colors, rnd)];
}

PlateDot _dot(
  (double, double, double) p,
  PlateSpec spec,
  ({List<double> background, List<double> figure}) colors,
  math.Random rnd,
) {
  final figure = isInDigit(spec.digit, p.$1, p.$2);
  final base = figure ? colors.figure : colors.background;
  final k = 1 + (rnd.nextDouble() * 2 - 1) * luminanceJitter;
  return PlateDot(
    p.$1,
    p.$2,
    p.$3,
    figure,
    _toSrgb8(base[0] * k),
    _toSrgb8(base[1] * k),
    _toSrgb8(base[2] * k),
  );
}

List<double> _mul(List<List<double>> m, List<double> v) => [
  for (final row in m) row[0] * v[0] + row[1] * v[1] + row[2] * v[2],
];

List<List<double>> _invert3(List<List<double>> m) {
  final a = m[0][0], b = m[0][1], c = m[0][2];
  final d = m[1][0], e = m[1][1], f = m[1][2];
  final g = m[2][0], h = m[2][1], i = m[2][2];
  final det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g);
  return [
    [(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det],
    [(f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det],
    [(d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det],
  ];
}
