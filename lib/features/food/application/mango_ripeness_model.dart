import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/ai/offline/tm_image_input.dart';
import 'ripeness_rules.dart';

/// คลาสของโมเดล Teachable Machine ตามลำดับ `labels` ใน
/// assets/models/mango_ripeness_metadata.json
/// (ยังไม่สุก, เกือบสุก, สุกกำลังดี, สุกเกินไป, เน่าแล้ว, ไม่พบมะม่วง) ห้ามสลับลำดับ
enum MangoClass { unripe, nearlyRipe, ripe, overripe, rotten, noMango }

/// คำตอบของโมเดลหลังผ่านเกณฑ์ความมั่นใจ
enum MangoVerdict {
  unripe,
  nearlyRipe,
  ripe,
  overripe,
  rotten,
  noMango,
  unsure,
}

class MangoRipenessResult {
  const MangoRipenessResult({
    required this.verdict,
    required this.top,
    required this.confidence,
    required this.probabilities,
  });

  final MangoVerdict verdict;

  /// คลาสที่ได้คะแนนสูงสุด (แม้ verdict เป็น unsure)
  final MangoClass top;

  /// ความน่าจะเป็นของ [top] 0..1
  final double confidence;

  /// ความน่าจะเป็นทุกคลาส ตามลำดับ [MangoClass.values]
  final List<double> probabilities;

  /// ระดับความสุกตามกฎสีที่ใกล้เคียงกับคำตอบของโมเดล ใช้เทียบกับผลวิเคราะห์สี
  /// (เน่าแล้วนับเป็นสุกเกินไป, null เมื่อไม่พบมะม่วงหรือไม่แน่ใจ)
  RipenessStage? get stage => switch (verdict) {
    MangoVerdict.unripe => RipenessStage.unripe,
    MangoVerdict.nearlyRipe => RipenessStage.ripening,
    MangoVerdict.ripe => RipenessStage.ripe,
    MangoVerdict.overripe || MangoVerdict.rotten => RipenessStage.overripe,
    _ => null,
  };
}

/// ประเมินความสุกมะม่วงด้วยโมเดล Teachable Machine (MobileNet 224x224)
/// เป็นความเห็นเสริม ผลหลักของหน้าผลไม้ยังมาจากกฎสีใน ripeness_rules.json
class MangoRipenessRunner {
  const MangoRipenessRunner._();

  static const int classCount = 6;

  /// ต่ำกว่านี้ถือว่าไม่แน่ใจ ไม่ฟันธง
  static const double minConfidence = 0.7;

  static MangoRipenessResult interpret(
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
    final top = MangoClass.values[best];
    final confidence = probabilities[best];
    final verdict = !(confidence >= threshold)
        ? MangoVerdict.unsure
        : MangoVerdict.values[top.index];
    return MangoRipenessResult(
      verdict: verdict,
      top: top,
      confidence: confidence,
      probabilities: List.unmodifiable(probabilities),
    );
  }

  /// ตัดจัตุรัสรอบจุดที่เลือก ย่อเป็น 224x224 normalize -1..1 แล้วรันโมเดล
  static MangoRipenessResult run(
    TmClassifier model,
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
  }) => interpret(model.predict(tmPreprocess(image, cx: cx, cy: cy)));
}

const mangoRipenessModelAsset = 'assets/models/mango_ripeness.tflite';

/// โหลดโมเดลครั้งแรกที่ใช้ ถ้าโหลดไม่ได้ (เช่น เครื่องไม่รองรับ) คืน null
/// หน้าผลไม้ยังใช้การวิเคราะห์สีได้ตามปกติ
final mangoRipenessModelProvider = FutureProvider<TmClassifier?>((ref) async {
  try {
    final data = await rootBundle.load(mangoRipenessModelAsset);
    final model = LiteRtTmClassifier.fromBuffer(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      classCount: MangoRipenessRunner.classCount,
    );
    ref.onDispose(model.close);
    return model;
  } catch (e) {
    debugPrint('mango ripeness model unavailable: $e');
    return null;
  }
});
