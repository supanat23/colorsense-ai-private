import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/features/food/application/banana_ripeness_model.dart';
import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// ผลของโมเดลต้นฉบับ (น้ำหนักจากไฟล์ TF.js ของ Teachable Machine โหลดเข้า Keras
/// ด้วย tools/convert_tm_to_tflite.py) กับภาพทดสอบสังเคราะห์ 224x224
/// ใช้ยืนยันว่าไฟล์ TFLite ที่แปลงแล้วให้ผลเท่ากับต้นฉบับ (ภาพไม่ใช่กล้วยจริง)
/// ลำดับ: เขียวดิบ เหลืองสุก เหลือง-น้ำตาลสุกงอม น้ำตาลเข้ม-ดำเน่า ไม่พบกล้วย
const kerasReference = {
  'mango_spotted.png': [
    0.00713710393756628,
    0.09204178303480148,
    0.052652087062597275,
    0.8351241946220398,
    0.013044796884059906,
  ],
  'mango_yellowgreen.png': [
    0.5300151705741882,
    0.2045341283082962,
    0.02432733029127121,
    0.15695713460445404,
    0.08416620641946793,
  ],
  'noise.png': [
    0.19194623827934265,
    0.22803182899951935,
    0.3216874897480011,
    0.1301002949476242,
    0.1282341480255127,
  ],
};

void main() {
  test('ลำดับคลาสตรงกับ metadata ของ Teachable Machine', () {
    final meta = jsonDecode(
      File('assets/models/banana_ripeness_metadata.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    // TM เขียน "นํ้า" (นิคหิต + สระอา) จึงเทียบตามที่ไฟล์เขียนไว้
    expect(meta['labels'], [
      'กล้วยเขียว ดิบ',
      'กล้วยเหลือง สุก',
      'กล้วยเหลือง-นํ้าตาล สุกงอม',
      'กล้วยนํ้าตาลเข้ม-ดำ เน่า',
      'ไม่พบกล้วย',
    ]);
    expect(meta['imageSize'], tmInputSize);
    expect(BananaClass.values, [
      BananaClass.unripe,
      BananaClass.ripe,
      BananaClass.overripe,
      BananaClass.rotten,
      BananaClass.noBanana,
    ]);
  });

  group('การแปลผล', () {
    BananaRipenessResult top(int i, [double p = 0.9]) {
      final probs = List<double>.filled(5, 0.0);
      probs[i] = p;
      return BananaRipenessRunner.interpret(probs);
    }

    test('แต่ละตำแหน่งแปลเป็นผลและระดับความสุกที่ถูกต้อง', () {
      expect(top(0).verdict, BananaVerdict.unripe);
      expect(top(0).stage, RipenessStage.unripe);
      expect(top(1).verdict, BananaVerdict.ripe);
      expect(top(1).stage, RipenessStage.ripe);
      expect(top(2).verdict, BananaVerdict.overripe);
      expect(top(2).stage, RipenessStage.overripe);
      expect(top(3).verdict, BananaVerdict.rotten);
      expect(top(3).stage, RipenessStage.overripe);
      expect(top(3).isWarning, isTrue);
      expect(top(2).isWarning, isFalse);
    });

    test('ไม่พบกล้วย = ไม่แน่ใจ แม้มั่นใจสูง', () {
      final r = top(4, 0.99);
      expect(r.verdict, BananaVerdict.uncertain);
      expect(r.top, BananaClass.noBanana);
      expect(r.decided, isFalse);
      expect(r.stage, RipenessStage.unknown);
    });

    test('ต่ำกว่าเกณฑ์ 70% = ความมั่นใจต่ำ แต่จำคลาสสูงสุดไว้', () {
      expect(BananaRipenessRunner.minConfidence, 0.7);
      final r = BananaRipenessRunner.interpret([0.1, 0.65, 0.1, 0.1, 0.05]);
      expect(r.verdict, BananaVerdict.lowConfidence);
      expect(r.top, BananaClass.ripe);
      expect(r.decided, isFalse);
      expect(r.stage, RipenessStage.unknown);
    });

    test('เท่ากับเกณฑ์พอดีถือว่าผ่าน, NaN ถือว่าความมั่นใจต่ำ', () {
      expect(
        BananaRipenessRunner.interpret([0, 0, 0.3, 0.7, 0]).verdict,
        BananaVerdict.rotten,
      );
      expect(
        BananaRipenessRunner.interpret(List.filled(5, double.nan)).verdict,
        BananaVerdict.lowConfidence,
      );
    });

    test('จำนวนคลาสผิด = error', () {
      expect(
        () => BananaRipenessRunner.interpret([0.5, 0.5, 0, 0]),
        throwsArgumentError,
      );
    });
  });

  group('ไฟล์ TFLite ที่แปลงแล้ว ให้ผลเท่ากับต้นฉบับ', () {
    late LiteRtTmClassifier model;

    setUpAll(() {
      model = LiteRtTmClassifier.fromBuffer(
        File(bananaRipenessModelAsset).readAsBytesSync(),
        classCount: BananaRipenessRunner.classCount,
      );
    });
    tearDownAll(() => model.close());

    for (final entry in kerasReference.entries) {
      test(entry.key, () {
        final image = img.decodePng(
          File('test/fixtures/mango/${entry.key}').readAsBytesSync(),
        )!;
        final probs = model.predict(tmPreprocess(image));
        expect(probs.length, 5);
        for (var i = 0; i < 5; i++) {
          expect(probs[i], closeTo(entry.value[i], 1e-3), reason: 'class $i');
        }
        expect(probs.reduce((a, b) => a + b), closeTo(1, 1e-4));
      });
    }

    test('สัญญาณรบกวน (คะแนนกระจาย) = ความมั่นใจต่ำ ไม่ฟันธง', () {
      final image = img.decodePng(
        File('test/fixtures/mango/noise.png').readAsBytesSync(),
      )!;
      expect(
        BananaRipenessRunner.run(model, image).verdict,
        BananaVerdict.lowConfidence,
      );
    });

    test('โมเดลรูปร่างผิด (โมเดลมะม่วง 6 คลาส) = โหลดไม่ผ่าน', () {
      expect(
        () => LiteRtTmClassifier.fromBuffer(
          File('assets/models/mango_ripeness.tflite').readAsBytesSync(),
          classCount: BananaRipenessRunner.classCount,
        ),
        throwsStateError,
      );
    });
  });
}
