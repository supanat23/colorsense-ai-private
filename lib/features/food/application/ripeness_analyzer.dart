import 'package:image/image.dart' as img;

import '../../../core/ai/offline/hsv.dart';
import 'ripeness_rules.dart';

/// ผลประเมินความสุกจากสีผิว
class RipenessResult {
  const RipenessResult({
    required this.food,
    required this.stage,
    required this.confidence,
    required this.shares,
    required this.coverage,
    this.rule,
  });

  final FoodType food;
  final RipenessStage stage;

  /// ความมั่นใจ 0..1
  final double confidence;

  /// สัดส่วนของแต่ละกลุ่มสีในกรอบ (id → 0..1)
  final Map<String, double> shares;

  /// สัดส่วนพิกเซลที่อยู่ในกลุ่มสีที่รู้จัก
  final double coverage;

  /// กฎที่ใช้ตัดสิน (null = ไม่มีกฎที่ตรง หรือสีที่รู้จักน้อยเกินไป)
  final RipenessRule? rule;

  /// กลุ่มสีที่พบอย่างน้อย [minShare] เรียงจากมากไปน้อย
  List<MapEntry<SkinColorClass, double>> found({double minShare = 0.03}) => [
    for (final c in food.classes)
      if ((shares[c.id] ?? 0) >= minShare) MapEntry(c, shares[c.id]!),
  ]..sort((a, b) => b.value.compareTo(a.value));
}

/// ประเมินความสุกของผลไม้จากสัดส่วนสีผิวในกรอบกลางภาพ (ออฟไลน์)
///
/// อ่านพิกเซลอย่างเดียว ไม่แก้ไขภาพต้นฉบับ
class RipenessAnalyzer {
  const RipenessAnalyzer();

  RipenessResult analyze(
    img.Image image,
    FoodType food, {
    double cx = 0.5,
    double cy = 0.5,
  }) {
    final counts = {for (final c in food.classes) c.id: 0};
    var total = 0;
    var known = 0;
    for (final p in AimRegion.of(image, cx, cy, food.aim).sample(image)) {
      total++;
      for (final c in food.classes) {
        if (c.matches(p)) {
          counts[c.id] = counts[c.id]! + 1;
          known++;
          break;
        }
      }
    }
    final shares = {
      for (final e in counts.entries) e.key: total == 0 ? 0.0 : e.value / total,
    };
    final coverage = total == 0 ? 0.0 : known / total;
    if (food.classes.isEmpty || coverage < food.minCoverage) {
      return RipenessResult(
        food: food,
        stage: RipenessStage.unknown,
        confidence: 0,
        shares: shares,
        coverage: coverage,
      );
    }
    for (final rule in food.rules) {
      final margin = rule.margin(shares);
      if (margin < 0) continue;
      // ใกล้เกณฑ์มาก = มั่นใจน้อยลง, สีที่ไม่รู้จักมาก = มั่นใจน้อยลง
      final distance = (margin / 0.2).clamp(0.0, 1.0);
      return RipenessResult(
        food: food,
        stage: rule.stage,
        confidence: coverage * (0.6 + 0.4 * distance),
        shares: shares,
        coverage: coverage,
        rule: rule,
      );
    }
    return RipenessResult(
      food: food,
      stage: RipenessStage.unknown,
      confidence: 0,
      shares: shares,
      coverage: coverage,
    );
  }
}
