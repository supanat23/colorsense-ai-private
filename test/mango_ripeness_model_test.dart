import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/features/food/application/mango_ripeness_model.dart';
import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// ผลของโมเดลต้นฉบับ (TF.js 1.7.4 ในเบราว์เซอร์) กับภาพทดสอบสังเคราะห์ 224x224
/// ใช้ยืนยันว่าไฟล์ TFLite ที่แปลงแล้วให้ผลเท่ากับต้นฉบับ (ภาพไม่ใช่มะม่วงจริง)
/// ลำดับ: ยังไม่สุก เกือบสุก สุกกำลังดี สุกเกินไป เน่าแล้ว ไม่พบมะม่วง
const tfjsReference = {
  'mango_spotted.png': [
    1.2849376673784718e-08,
    2.2412285916040275e-10,
    5.199146926315734e-06,
    0.9807697534561157,
    1.7398140698787756e-05,
    0.019207576289772987,
  ],
  'mango_yellowgreen.png': [
    0.9061118960380554,
    9.737534389930858e-11,
    1.3485562703863252e-05,
    0.0019750245846807957,
    1.4639786058978643e-06,
    0.09189821779727936,
  ],
  'noise.png': [
    0.0029277391731739044,
    2.0242909570811207e-08,
    1.763682320188309e-07,
    0.018370332196354866,
    2.5965327949961647e-05,
    0.9786756634712219,
  ],
  'mango_rotten.png': [
    9.059802437150211e-07,
    9.998968835134292e-07,
    3.313213892397471e-05,
    0.3520265221595764,
    0.0009514454286545515,
    0.6469869613647461,
  ],
};

void main() {
  test('ลำดับคลาสตรงกับ metadata ของ Teachable Machine', () {
    final meta = jsonDecode(
      File('assets/models/mango_ripeness_metadata.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    // TM เขียน "เน่าเเล้ว" ด้วยสระเอสองตัว จึงเทียบตามที่ไฟล์เขียนไว้
    expect(meta['labels'], [
      'ยังไม่สุก',
      'เกือบสุก',
      'สุกกำลังดี',
      'สุกเกินไป',
      'เน่าเเล้ว',
      'ไม่พบมะม่วง',
    ]);
    expect(meta['imageSize'], tmInputSize);
    expect(MangoClass.values, [
      MangoClass.unripe,
      MangoClass.nearlyRipe,
      MangoClass.ripe,
      MangoClass.overripe,
      MangoClass.rotten,
      MangoClass.noMango,
    ]);
  });

  group('เกณฑ์ความมั่นใจ', () {
    test('ทุกคลาสอยู่ตำแหน่งที่ถูกต้อง', () {
      for (final c in MangoClass.values) {
        final p = List<double>.filled(6, 0.02);
        p[c.index] = 0.9;
        final r = MangoRipenessRunner.interpret(p);
        expect(r.top, c);
        expect(r.verdict.name, c.name);
        expect(r.confidence, closeTo(0.9, 1e-9));
      }
    });

    test('เทียบกับระดับความสุกจากกฎสี (เน่าแล้วนับเป็นสุกเกินไป)', () {
      MangoRipenessResult top(int i) {
        final p = List<double>.filled(6, 0.0);
        p[i] = 1;
        return MangoRipenessRunner.interpret(p);
      }

      expect(top(0).stage, RipenessStage.unripe);
      expect(top(1).stage, RipenessStage.ripening);
      expect(top(2).stage, RipenessStage.ripe);
      expect(top(3).stage, RipenessStage.overripe);
      expect(top(4).stage, RipenessStage.overripe);
      expect(top(5).stage, isNull);
    });

    test('ต่ำกว่าเกณฑ์ = ไม่แน่ใจ ไม่ฟันธง แต่ยังจำคลาสสูงสุดไว้', () {
      final r = MangoRipenessRunner.interpret([
        0.1,
        0.1,
        0.65,
        0.1,
        0.03,
        0.02,
      ]);
      expect(r.verdict, MangoVerdict.unsure);
      expect(r.top, MangoClass.ripe);
      expect(r.stage, isNull);
    });

    test('เท่ากับเกณฑ์พอดีถือว่าผ่าน, NaN ถือว่าไม่แน่ใจ', () {
      expect(
        MangoRipenessRunner.interpret([0, 0, 0, 0, 0.7, 0.3]).verdict,
        MangoVerdict.rotten,
      );
      expect(
        MangoRipenessRunner.interpret(List.filled(6, double.nan)).verdict,
        MangoVerdict.unsure,
      );
    });

    test('จำนวนคลาสผิด = error', () {
      expect(
        () => MangoRipenessRunner.interpret([0.5, 0.5, 0, 0]),
        throwsArgumentError,
      );
    });
  });

  test('อินพุต normalize เป็น -1..1 ตามลำดับ R G B และไม่แก้ภาพต้นฉบับ', () {
    final image = img.Image(width: 300, height: 200)
      ..clear(img.ColorRgb8(255, 0, 51));
    final before = List<int>.of(image.toUint8List());
    final x = tmPreprocess(image, cx: 0.8, cy: 0.3);
    expect(x.length, 224 * 224 * 3);
    expect(x[0], closeTo(1, 1e-6));
    expect(x[1], closeTo(-1, 1e-6));
    expect(x[2], closeTo((51 - 127.5) / 127.5, 1e-6));
    expect(image.toUint8List(), before);
  });

  group('ไฟล์ TFLite ที่แปลงแล้ว ให้ผลเท่ากับโมเดล TF.js ต้นฉบับ', () {
    late LiteRtTmClassifier model;

    setUpAll(() {
      model = LiteRtTmClassifier.fromBuffer(
        File(mangoRipenessModelAsset).readAsBytesSync(),
        classCount: MangoRipenessRunner.classCount,
      );
    });
    tearDownAll(() => model.close());

    for (final entry in tfjsReference.entries) {
      test(entry.key, () {
        final image = img.decodePng(
          File('test/fixtures/mango/${entry.key}').readAsBytesSync(),
        )!;
        final probs = model.predict(tmPreprocess(image));
        expect(probs.length, 6);
        for (var i = 0; i < 6; i++) {
          expect(probs[i], closeTo(entry.value[i], 1e-3), reason: 'class $i');
        }
        expect(probs.reduce((a, b) => a + b), closeTo(1, 1e-4));
      });
    }

    test('ภาพที่ไม่ใช่มะม่วง (สัญญาณรบกวน) = ไม่พบมะม่วง', () {
      final image = img.decodePng(
        File('test/fixtures/mango/noise.png').readAsBytesSync(),
      )!;
      expect(
        MangoRipenessRunner.run(model, image).verdict,
        MangoVerdict.noMango,
      );
    });

    test('ภาพที่โมเดลก้ำกึ่ง (65%) = ไม่แน่ใจ', () {
      final image = img.decodePng(
        File('test/fixtures/mango/mango_rotten.png').readAsBytesSync(),
      )!;
      expect(
        MangoRipenessRunner.run(model, image).verdict,
        MangoVerdict.unsure,
      );
    });

    test('โมเดลรูปร่างผิด (โมเดลไฟจราจร 4 คลาส) = โหลดไม่ผ่าน', () {
      expect(
        () => LiteRtTmClassifier.fromBuffer(
          File('assets/models/traffic_light.tflite').readAsBytesSync(),
          classCount: MangoRipenessRunner.classCount,
        ),
        throwsStateError,
      );
    });
  });
}
