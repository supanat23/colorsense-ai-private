import 'package:image/image.dart' as img;

import '../../../core/ai/offline/hsv.dart';

/// สัญญาณไฟจราจร
enum TrafficSignal { red, yellow, green, unknown }

class TrafficSignalResult {
  const TrafficSignalResult(
    this.signal,
    this.confidence, {
    required this.litFraction,
  });

  final TrafficSignal signal;

  /// ความมั่นใจ 0..1 (unknown ก็มีค่า: คือความมั่นใจของสีที่ใกล้ที่สุด)
  final double confidence;

  /// สัดส่วนพิกเซลในกรอบที่สว่างและอิ่มตัวสูง (ดวงไฟที่ติดอยู่)
  final double litFraction;
}

/// จำแนกสีดวงไฟจราจรในกรอบเล็ง (ออฟไลน์ ผู้ใช้เล็งเอง)
///
/// 1. นับเฉพาะพิกเซลที่สว่างและอิ่มตัวสูง (ดวงไฟที่ติด) ตัดตัวโคม ท้องฟ้า และแสงขาวออก
/// 2. จัดพิกเซลเหล่านั้นตามช่วง hue เป็นแดง เหลือง เขียว ช่วงก้ำกึ่งไม่นับให้สีใด
/// 3. ถ้าดวงไฟเล็กเกินไป หรือสีไม่เด่นพอ หรือความมั่นใจต่ำ ตอบ unknown (ไม่เดา)
class TrafficSignalClassifier {
  const TrafficSignalClassifier();

  /// ขนาดกรอบเล็ง: สัดส่วนของด้านสั้นของภาพ
  static const double aimFraction = 0.18;

  static const double minSaturation = 0.4;
  static const double minValue = 0.5;

  /// ดวงไฟต้องกินพื้นที่อย่างน้อยเท่านี้ของกรอบ
  static const double minLitFraction = 0.03;

  /// ต่ำกว่านี้ตอบ unknown
  static const double minConfidence = 0.7;

  /// ช่วง hue (องศา) ของแต่ละสี ช่วงที่อยู่ระหว่างกลางถือว่าก้ำกึ่ง
  static TrafficSignal? hueClass(double h) {
    if (h >= 335 || h < 15) return TrafficSignal.red;
    if (h >= 25 && h < 70) return TrafficSignal.yellow;
    if (h >= 90 && h < 200) return TrafficSignal.green;
    return null;
  }

  TrafficSignalResult classify(
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
    double aim = aimFraction,
  }) {
    final region = AimRegion.of(image, cx, cy, aim);
    var total = 0;
    var lit = 0;
    final weight = {for (final s in TrafficSignal.values) s: 0.0};
    var litWeight = 0.0;
    for (final p in region.sample(image)) {
      total++;
      if (p.s < minSaturation || p.v < minValue) continue;
      lit++;
      // ให้น้ำหนักพิกเซลที่สว่างและสดมากกว่า
      final w = p.s * p.v;
      litWeight += w;
      final c = hueClass(p.h);
      if (c != null) weight[c] = weight[c]! + w;
    }
    final litFraction = total == 0 ? 0.0 : lit / total;
    if (lit == 0 || litFraction < minLitFraction) {
      return TrafficSignalResult(
        TrafficSignal.unknown,
        0,
        litFraction: litFraction,
      );
    }
    var best = TrafficSignal.red;
    for (final s in [TrafficSignal.yellow, TrafficSignal.green]) {
      if (weight[s]! > weight[best]!) best = s;
    }
    // สัดส่วนของแสงที่เป็นสีนี้ ลดลงเมื่อดวงไฟเล็กมาก
    final share = weight[best]! / litWeight;
    final size = (litFraction / 0.08).clamp(0.0, 1.0);
    final confidence = share * (0.8 + 0.2 * size);
    return TrafficSignalResult(
      confidence >= minConfidence ? best : TrafficSignal.unknown,
      confidence,
      litFraction: litFraction,
    );
  }
}
