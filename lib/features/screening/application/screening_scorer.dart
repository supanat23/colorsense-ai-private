import '../../../core/theme/vision_profile.dart';
import 'plate_generator.dart';

/// คำตอบของแผ่นหนึ่งแผ่น ([answer] เป็น null เมื่อผู้ใช้กด "มองไม่เห็น")
class PlateAnswer {
  const PlateAnswer(this.plate, this.answer);

  final PlateSpec plate;
  final int? answer;

  bool get correct => answer == plate.digit;

  Map<String, Object?> toJson() => {
    'plate': plate.id,
    'kind': plate.kind.name,
    'expected': plate.digit,
    'answer': answer,
    'correct': correct,
  };
}

/// แนวโน้มที่พบจากแบบคัดกรอง (ไม่ใช่การวินิจฉัย)
enum ScreeningOutcome {
  /// ไม่พบสัญญาณว่าแยกสีในแผ่นทดสอบได้ยาก
  noDifficulty,

  /// อาจแยกแดง-เขียวได้ยาก ใกล้แบบ protan
  redGreenProtan,

  /// อาจแยกแดง-เขียวได้ยาก ใกล้แบบ deutan
  redGreenDeutan,

  /// อาจแยกแดง-เขียวได้ยาก แต่แยกไม่ได้ชัดว่าแบบไหน
  redGreenUnclear,

  /// อาจแยกน้ำเงิน-เหลืองได้ยาก
  blueYellow,

  /// อาจแยกสีได้ยากหลายโทน
  broad,

  /// สรุปไม่ได้ เพราะตอบแผ่นควบคุมไม่ตรง
  inconclusive,
}

class ScreeningResult {
  const ScreeningResult({
    required this.answers,
    required this.outcome,
    required this.suggestedProfile,
  });

  final List<PlateAnswer> answers;
  final ScreeningOutcome outcome;

  /// โปรไฟล์ที่ "อาจเหมาะ" (null เมื่อสรุปไม่ได้)
  final VisionProfile? suggestedProfile;

  int get total => answers.length;
  int get correct => answers.where((a) => a.correct).length;

  /// ควรแนะนำให้ปรึกษาจักษุแพทย์หรือไม่
  bool get suggestEyeDoctor => outcome != ScreeningOutcome.noDifficulty;

  int missesOf(PlateKind kind) =>
      answers.where((a) => a.plate.kind == kind && !a.correct).length;
}

/// เกณฑ์สรุปผล (สำหรับชุด 10 แผ่น: ควบคุม 2, protan 3, deutan 3, tritan 2)
///
/// 1. ตอบแผ่นควบคุมผิดแม้แผ่นเดียว: สรุปไม่ได้ (อาจเป็นเพราะจอ แสง หรือกดพลาด)
/// 2. ผิดแผ่นทดสอบตั้งแต่ [broadMisses] แผ่น: อาจแยกสีได้ยากหลายโทน
/// 3. ผิดแผ่นแดง-เขียว (protan + deutan) ตั้งแต่ 2 แผ่น และผิดแผ่น tritan ครบ: หลายโทน
/// 4. ผิดแผ่นแดง-เขียวตั้งแต่ 2 แผ่น: ดูว่าผิด protan หรือ deutan มากกว่า
///    ถ้าเท่ากันแนะนำ Deuteranopia (พบบ่อยกว่า) และบอกว่าแยกไม่ชัด
/// 5. ผิดแผ่น tritan ครบทุกแผ่น: อาจแยกน้ำเงิน-เหลืองได้ยาก
/// 6. นอกนั้น (ผิดเล็กน้อย): ไม่พบสัญญาณ
ScreeningResult scoreScreening(List<PlateAnswer> answers) {
  int misses(PlateKind k) =>
      answers.where((a) => a.plate.kind == k && !a.correct).length;
  int count(PlateKind k) => answers.where((a) => a.plate.kind == k).length;

  final control = misses(PlateKind.control);
  final protan = misses(PlateKind.protan);
  final deutan = misses(PlateKind.deutan);
  final tritan = misses(PlateKind.tritan);
  final redGreen = protan + deutan;
  final tritanAll =
      count(PlateKind.tritan) > 0 && tritan == count(PlateKind.tritan);
  final testPlates = answers.length - count(PlateKind.control);
  final broadMisses = (testPlates * 0.85).ceil();

  final (outcome, profile) = switch (null) {
    _ when control > 0 => (ScreeningOutcome.inconclusive, null),
    _ when testPlates > 0 && redGreen + tritan >= broadMisses => (
      ScreeningOutcome.broad,
      VisionProfile.monochromacy,
    ),
    _ when redGreen >= 2 && tritanAll => (
      ScreeningOutcome.broad,
      VisionProfile.monochromacy,
    ),
    _ when redGreen >= 2 && protan > deutan => (
      ScreeningOutcome.redGreenProtan,
      VisionProfile.protanopia,
    ),
    _ when redGreen >= 2 && deutan > protan => (
      ScreeningOutcome.redGreenDeutan,
      VisionProfile.deuteranopia,
    ),
    _ when redGreen >= 2 => (
      ScreeningOutcome.redGreenUnclear,
      VisionProfile.deuteranopia,
    ),
    _ when tritanAll => (ScreeningOutcome.blueYellow, VisionProfile.tritanopia),
    _ => (ScreeningOutcome.noDifficulty, VisionProfile.normal),
  };
  return ScreeningResult(
    answers: List.unmodifiable(answers),
    outcome: outcome,
    suggestedProfile: profile,
  );
}
