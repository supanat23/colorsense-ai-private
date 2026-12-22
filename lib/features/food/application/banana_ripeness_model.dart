import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/ai/offline/tm_image_input.dart';
import 'ripeness_rules.dart';

/// คลาสของโมเดล Teachable Machine ตามลำดับ `labels` ใน
/// assets/models/banana_ripeness_metadata.json
/// (กล้วยเขียว ดิบ, กล้วยเหลือง สุก, กล้วยเหลือง-น้ำตาล สุกงอม,
/// กล้วยน้ำตาลเข้ม-ดำ เน่า, ไม่พบกล้วย) ห้ามสลับลำดับ
enum BananaClass { unripe, ripe, overripe, rotten, noBanana }

/// คำตอบของโมเดลหลังผ่านเกณฑ์ความมั่นใจ
///
/// คลาส "ไม่พบกล้วย" ไม่ใช่ผล จึงแสดงเป็น [uncertain]
/// ความมั่นใจต่ำกว่าเกณฑ์เป็น [lowConfidence] (ไม่ฟันธง แสดงคำเตือน)
enum BananaVerdict { unripe, ripe, overripe, rotten, uncertain, lowConfidence }

class BananaRipenessResult {
  const BananaRipenessResult({
    required this.verdict,
    required this.top,
    required this.confidence,
    required this.probabilities,
  });

  final BananaVerdict verdict;

  /// คลาสที่ได้คะแนนสูงสุด (แม้ verdict เป็นไม่แน่ใจ)
  final BananaClass top;

  /// ความน่าจะเป็นของ [top] 0..1
  final double confidence;

  /// ความน่าจะเป็นทุกคลาส ตามลำดับ [BananaClass.values]
  final List<double> probabilities;

  /// โมเดลตอบได้ (ไม่ใช่ไม่แน่ใจ)
  bool get decided =>
      verdict != BananaVerdict.uncertain &&
      verdict != BananaVerdict.lowConfidence;

  /// เน่า: แสดงแบบคำเตือน
  bool get isWarning => verdict == BananaVerdict.rotten;

  /// ระดับความสุกในชุดเดียวกับกฎสี (เน่านับเป็นสุกเกินไป, ไม่แน่ใจ = unknown)
  RipenessStage get stage => switch (verdict) {
    BananaVerdict.unripe => RipenessStage.unripe,
    BananaVerdict.ripe => RipenessStage.ripe,
    BananaVerdict.overripe || BananaVerdict.rotten => RipenessStage.overripe,
    _ => RipenessStage.unknown,
  };
}

/// ประเมินความสุกกล้วยด้วยโมเดล Teachable Machine (MobileNet 224x224)
/// เป็นผลหลักของหน้าผลกล้วยเมื่อเปิดในตั้งค่า (ปิดแล้วใช้กฎสีใน ripeness_rules.json)
class BananaRipenessRunner {
  const BananaRipenessRunner._();

  static const int classCount = 5;

  /// ต่ำกว่านี้ถือว่าไม่แน่ใจ ไม่ฟันธง (เกณฑ์เดียวกับการ์ดมะม่วง)
  static const double minConfidence = 0.7;

  static BananaRipenessResult interpret(
    List<double> probabilities, {
    double threshold = minConfidence,
  }) {
    if (probabilities.length != classCount) {
      throw ArgumentError.value(probabilities.length, 'probabilities');
    }
    var best = 0;
    for (var i = 1; i < classCount; i++) {
      if (probabilities[i] > probabilities[best]) best = i;
    }
    final top = BananaClass.values[best];
    final confidence = probabilities[best];
    final verdict = top == BananaClass.noBanana
        ? BananaVerdict.uncertain
        : !(confidence >= threshold)
        ? BananaVerdict.lowConfidence
        : BananaVerdict.values[top.index];
    return BananaRipenessResult(
      verdict: verdict,
      top: top,
      confidence: confidence,
      probabilities: List.unmodifiable(probabilities),
    );
  }

  /// ตัดจัตุรัสรอบจุดที่เลือก ย่อเป็น 224x224 normalize -1..1 แล้วรันโมเดล
  static BananaRipenessResult run(
    TmClassifier model,
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
  }) => interpret(model.predict(tmPreprocess(image, cx: cx, cy: cy)));
}

const bananaRipenessModelAsset = 'assets/models/banana_ripeness.tflite';

/// โหลดโมเดลครั้งแรกที่ใช้ ถ้าโหลดไม่ได้ (เช่น เครื่องไม่รองรับ) คืน null
/// หน้าผลกล้วยจะกลับไปใช้การวิเคราะห์สีตามกฎเดิม
final bananaRipenessModelProvider = FutureProvider<TmClassifier?>((ref) async {
  try {
    final data = await rootBundle.load(bananaRipenessModelAsset);
    final model = LiteRtTmClassifier.fromBuffer(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      classCount: BananaRipenessRunner.classCount,
    );
    ref.onDispose(model.close);
    return model;
  } catch (e) {
    debugPrint('banana ripeness model unavailable: $e');
    return null;
  }
});
