import 'package:image/image.dart' as img;

import '../../../core/ai/offline/hsv.dart';

/// เครื่องหมายสีขอบทางเท้า (ข้อมูลอ้างอิงตามกฎจราจรไทย)
enum CurbMarking { redWhite, yellowWhite, blackWhite, yellow, unknown }

/// สีพื้นฐานที่พบบนขอบทาง
enum CurbColor { white, black, red, yellow, other }

class CurbMarkingResult {
  const CurbMarkingResult(this.marking, this.confidence, this.shares);

  final CurbMarking marking;

  /// สัดส่วนพื้นที่ของสีที่ใช้ตัดสิน 0..1
  final double confidence;

  /// สัดส่วนของแต่ละสีในกรอบเล็ง
  final Map<CurbColor, double> shares;

  /// สีที่ประกอบเป็นเครื่องหมายนี้ (ใช้แสดงชื่อสีพร้อม ColorADD)
  List<CurbColor> get colors => switch (marking) {
    CurbMarking.redWhite => const [CurbColor.red, CurbColor.white],
    CurbMarking.yellowWhite => const [CurbColor.yellow, CurbColor.white],
    CurbMarking.blackWhite => const [CurbColor.black, CurbColor.white],
    CurbMarking.yellow => const [CurbColor.yellow],
    CurbMarking.unknown => const [],
  };
}

/// วิเคราะห์สีของขอบทางเท้า/เส้นที่เล็ง แล้วจับคู่กับเครื่องหมายที่รู้จัก
///
/// ไม่ชัด (สีไม่ครบคู่ ปนกันหลายแบบ หรือพื้นที่สีน้อย) ตอบ unknown
class CurbMarkingAnalyzer {
  const CurbMarkingAnalyzer();

  /// กรอบเล็งของขอบทางใหญ่กว่าของไฟ เพื่อให้ครอบแถบสีได้หลายช่วง
  static const double aimFraction = 0.3;

  /// แต่ละสีของคู่ต้องมีอย่างน้อยเท่านี้
  static const double minPart = 0.15;

  /// สีของเครื่องหมายรวมกันต้องมีอย่างน้อยเท่านี้
  static const double minCoverage = 0.5;

  static CurbColor colorOf(Hsv p) {
    if (p.v < 0.3) return CurbColor.black;
    if (p.s < 0.25 && p.v > 0.65) return CurbColor.white;
    if (p.s >= 0.4 && (p.h >= 335 || p.h < 15)) return CurbColor.red;
    final isYellow = p.s >= 0.4 && p.v >= 0.45 && p.h >= 35 && p.h < 70;
    if (isYellow) return CurbColor.yellow;
    return CurbColor.other;
  }

  CurbMarkingResult analyze(
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
    double aim = aimFraction,
  }) {
    final counts = {for (final c in CurbColor.values) c: 0};
    var total = 0;
    for (final p in AimRegion.of(image, cx, cy, aim).sample(image)) {
      total++;
      final c = colorOf(p);
      counts[c] = counts[c]! + 1;
    }
    final shares = {
      for (final c in CurbColor.values)
        c: total == 0 ? 0.0 : counts[c]! / total,
    };
    final white = shares[CurbColor.white]!;
    final black = shares[CurbColor.black]!;
    final red = shares[CurbColor.red]!;
    final yellow = shares[CurbColor.yellow]!;

    final candidates = <CurbMarking, double>{
      if (red >= minPart && white >= minPart) CurbMarking.redWhite: red + white,
      if (yellow >= minPart && white >= minPart)
        CurbMarking.yellowWhite: yellow + white,
      if (black >= minPart && white >= minPart && red < 0.05 && yellow < 0.05)
        CurbMarking.blackWhite: black + white,
      if (yellow >= minCoverage && white < minPart && red < 0.05)
        CurbMarking.yellow: yellow,
    };
    // ไม่พบ หรือพบมากกว่าหนึ่งแบบ (เช่น มีทั้งแดงและเหลือง): ไม่เดา
    if (candidates.length != 1) {
      final best = candidates.values.fold(0.0, (a, b) => a > b ? a : b);
      return CurbMarkingResult(CurbMarking.unknown, best, shares);
    }
    final entry = candidates.entries.single;
    return CurbMarkingResult(
      entry.value >= minCoverage ? entry.key : CurbMarking.unknown,
      entry.value.clamp(0.0, 1.0),
      shares,
    );
  }
}
