import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/ai/offline/tm_image_input.dart';
import '../../../core/storage/app_settings.dart';

/// ระดับความสดที่โมเดลเนื้อสัตว์ทั้งสองตัวบอกได้ (รวมคลาส "ไม่พบเนื้อ")
enum MeatClass { fresh, startingToSpoil, spoiled, notFound }

/// คำตอบหลังผ่านเกณฑ์ความมั่นใจ
///
/// คลาส "ไม่พบเนื้อ" ไม่ใช่ผล จึงแสดงเป็น [uncertain]
/// ความมั่นใจต่ำกว่าเกณฑ์เป็น [lowConfidence] (ไม่ฟันธง แสดงคำเตือน)
enum MeatVerdict { fresh, startingToSpoil, spoiled, uncertain, lowConfidence }

/// โมเดลของแต่ละหน้าอาหาร: หน้าเนื้อวัว (id beef) ใช้โมเดลเนื้อวัว
/// หน้าเนื้อหมู/ไก่ (id pork เดิม ประวัติเก่ายังเปิดได้) ใช้โมเดลไก่/หมู
MeatModelKind meatKindForFood(String foodId) =>
    foodId == 'beef' ? MeatModelKind.beef : MeatModelKind.chickenPork;

extension MeatModelKindModel on MeatModelKind {
  /// คลาสตามลำดับ `labels` ในไฟล์ metadata ของแต่ละโมเดล ห้ามสลับลำดับ
  /// - เนื้อวัว: ดิบ, เน่า, ไม่พบเนื้อ
  /// - ไก่/หมู: ไก่/หมูเน่า, ไก่/หมูเริ่มเน่า, ไก่/หมูดิบ, ไม่พบไก่/หมู
  List<MeatClass> get classes => switch (this) {
    MeatModelKind.beef => const [
      MeatClass.fresh,
      MeatClass.spoiled,
      MeatClass.notFound,
    ],
    MeatModelKind.chickenPork => const [
      MeatClass.spoiled,
      MeatClass.startingToSpoil,
      MeatClass.fresh,
      MeatClass.notFound,
    ],
  };

  int get classCount => classes.length;

  String get modelAsset => switch (this) {
    MeatModelKind.beef => 'assets/models/beef_freshness.tflite',
    MeatModelKind.chickenPork => 'assets/models/chicken_pork_freshness.tflite',
  };

  String get metadataAsset =>
      modelAsset.replaceFirst('.tflite', '_metadata.json');
}

class MeatFreshnessResult {
  const MeatFreshnessResult({
    required this.kind,
    required this.verdict,
    required this.top,
    required this.confidence,
    required this.probabilities,
  });

  final MeatModelKind kind;
  final MeatVerdict verdict;

  /// คลาสที่ได้คะแนนสูงสุด (แม้ verdict เป็นไม่แน่ใจ)
  final MeatClass top;

  /// ความน่าจะเป็นของ [top] 0..1
  final double confidence;

  /// ความน่าจะเป็นทุกคลาส ตามลำดับ [MeatModelKindModel.classes] ของโมเดล
  final List<double> probabilities;

  /// เน่าหรือเริ่มเน่า: แสดงแบบคำเตือน
  bool get isWarning =>
      verdict == MeatVerdict.spoiled || verdict == MeatVerdict.startingToSpoil;
}

/// ประเมินความสดของเนื้อสัตว์เบื้องต้นด้วยโมเดล Teachable Machine (MobileNet 224x224)
/// เป็นความเห็นเสริมเท่านั้น ยืนยันความปลอดภัยของอาหารไม่ได้
class MeatFreshnessRunner {
  const MeatFreshnessRunner._();

  /// ต่ำกว่านี้ถือว่าไม่แน่ใจ (เกณฑ์เดียวกับการ์ดมะม่วง)
  static const double minConfidence = 0.7;

  static MeatFreshnessResult interpret(
    MeatModelKind kind,
    List<double> probabilities, {
    double threshold = minConfidence,
  }) {
    final classes = kind.classes;
    if (probabilities.length != classes.length) {
      throw ArgumentError.value(probabilities.length, 'probabilities');
    }
    var best = 0;
    for (var i = 1; i < classes.length; i++) {
      if (probabilities[i] > probabilities[best]) best = i;
    }
    final top = classes[best];
    final confidence = probabilities[best];
    final verdict = top == MeatClass.notFound
        ? MeatVerdict.uncertain
        : !(confidence >= threshold)
        ? MeatVerdict.lowConfidence
        : switch (top) {
            MeatClass.fresh => MeatVerdict.fresh,
            MeatClass.startingToSpoil => MeatVerdict.startingToSpoil,
            MeatClass.spoiled => MeatVerdict.spoiled,
            MeatClass.notFound => MeatVerdict.uncertain,
          };
    return MeatFreshnessResult(
      kind: kind,
      verdict: verdict,
      top: top,
      confidence: confidence,
      probabilities: List.unmodifiable(probabilities),
    );
  }

  /// ตัดจัตุรัสรอบจุดที่เลือก ย่อเป็น 224x224 normalize -1..1 แล้วรันโมเดล
  static MeatFreshnessResult run(
    MeatModelKind kind,
    TmClassifier model,
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
  }) => interpret(kind, model.predict(tmPreprocess(image, cx: cx, cy: cy)));
}

Future<TmClassifier?> _load(Ref ref, MeatModelKind kind) async {
  try {
    final data = await rootBundle.load(kind.modelAsset);
    final model = LiteRtTmClassifier.fromBuffer(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      classCount: kind.classCount,
    );
    ref.onDispose(model.close);
    return model;
  } catch (e) {
    debugPrint('${kind.name} freshness model unavailable: $e');
    return null;
  }
}

/// โหลดโมเดลเนื้อวัวครั้งแรกที่ใช้ ถ้าโหลดไม่ได้คืน null
final beefFreshnessModelProvider = FutureProvider<TmClassifier?>(
  (ref) => _load(ref, MeatModelKind.beef),
);

/// โหลดโมเดลไก่/หมูครั้งแรกที่ใช้ ถ้าโหลดไม่ได้คืน null
final chickenPorkFreshnessModelProvider = FutureProvider<TmClassifier?>(
  (ref) => _load(ref, MeatModelKind.chickenPork),
);

FutureProvider<TmClassifier?> meatFreshnessModelProvider(MeatModelKind kind) =>
    switch (kind) {
      MeatModelKind.beef => beefFreshnessModelProvider,
      MeatModelKind.chickenPork => chickenPorkFreshnessModelProvider,
    };
