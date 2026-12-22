import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/features/food/application/meat_freshness_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// ผลของโมเดลต้นฉบับ (น้ำหนักจากไฟล์ TF.js ของ Teachable Machine โหลดเข้า Keras
/// ด้วย tools/convert_tm_to_tflite.py) กับภาพทดสอบสังเคราะห์ 224x224
/// ใช้ยืนยันว่าไฟล์ TFLite ที่แปลงแล้วให้ผลเท่ากับต้นฉบับ (ภาพไม่ใช่เนื้อจริง)
const kerasReference = {
  MeatModelKind.beef: {
    // ดิบ เน่า ไม่พบเนื้อ
    'mango_spotted.png': [
      0.9988571405410767,
      6.530317477881908e-05,
      0.0010775902774184942,
    ],
    'noise.png': [
      0.0025556031614542007,
      0.32618778944015503,
      0.6712566018104553,
    ],
  },
  MeatModelKind.chickenPork: {
    // ไก่/หมูเน่า ไก่/หมูเริ่มเน่า ไก่/หมูดิบ ไม่พบไก่/หมู
    'mango_spotted.png': [
      0.03298943489789963,
      0.06632164120674133,
      0.20059068500995636,
      0.7000982761383057,
    ],
    'mango_yellowgreen.png': [
      0.008061155676841736,
      0.0076811485923826694,
      0.7236189842224121,
      0.2606387138366699,
    ],
  },
};

void main() {
  group('ลำดับคลาสตรงกับ metadata ของ Teachable Machine', () {
    test('เนื้อวัว: ดิบ, เน่า, ไม่พบเนื้อ', () {
      final meta = jsonDecode(
        File(MeatModelKind.beef.metadataAsset).readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(meta['labels'], ['ดิบ', 'เน่า', 'ไม่พบเนื้อ']);
      expect(meta['imageSize'], tmInputSize);
      expect(MeatModelKind.beef.classes, [
        MeatClass.fresh,
        MeatClass.spoiled,
        MeatClass.notFound,
      ]);
    });

    test('ไก่/หมู: เน่า, เริ่มเน่า, ดิบ, ไม่พบ', () {
      final meta = jsonDecode(
        File(MeatModelKind.chickenPork.metadataAsset).readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(meta['labels'], [
        'ไก่/หมูเน่า',
        'ไก่/หมูเริ่มเน่า',
        'ไก่/หมูดิบ',
        'ไม่พบไก่/หมู',
      ]);
      expect(meta['imageSize'], tmInputSize);
      expect(MeatModelKind.chickenPork.classes, [
        MeatClass.spoiled,
        MeatClass.startingToSpoil,
        MeatClass.fresh,
        MeatClass.notFound,
      ]);
    });
  });

  group('การแปลผล', () {
    MeatFreshnessResult top(MeatModelKind kind, int i, [double p = 0.9]) {
      final probs = List<double>.filled(kind.classCount, 0.0);
      probs[i] = p;
      return MeatFreshnessRunner.interpret(kind, probs);
    }

    test('เนื้อวัว: แต่ละตำแหน่งแปลเป็นผลที่ถูกต้อง', () {
      expect(top(MeatModelKind.beef, 0).verdict, MeatVerdict.fresh);
      expect(top(MeatModelKind.beef, 1).verdict, MeatVerdict.spoiled);
      expect(top(MeatModelKind.beef, 2).verdict, MeatVerdict.uncertain);
      expect(top(MeatModelKind.beef, 1).isWarning, isTrue);
      expect(top(MeatModelKind.beef, 0).isWarning, isFalse);
    });

    test('ไก่/หมู: แต่ละตำแหน่งแปลเป็นผลที่ถูกต้อง', () {
      const k = MeatModelKind.chickenPork;
      expect(top(k, 0).verdict, MeatVerdict.spoiled);
      expect(top(k, 1).verdict, MeatVerdict.startingToSpoil);
      expect(top(k, 2).verdict, MeatVerdict.fresh);
      expect(top(k, 3).verdict, MeatVerdict.uncertain);
      expect(top(k, 1).isWarning, isTrue);
    });

    test('ไม่พบเนื้อ = ไม่แน่ใจ แม้มั่นใจสูง (ไม่ใช่ผล)', () {
      final r = top(MeatModelKind.beef, 2, 0.99);
      expect(r.verdict, MeatVerdict.uncertain);
      expect(r.top, MeatClass.notFound);
      expect(r.isWarning, isFalse);
    });

    test('ต่ำกว่าเกณฑ์ 70% = ความมั่นใจต่ำ ไม่ฟันธง แต่จำคลาสสูงสุดไว้', () {
      final r = MeatFreshnessRunner.interpret(MeatModelKind.chickenPork, [
        0.6,
        0.2,
        0.1,
        0.1,
      ]);
      expect(MeatFreshnessRunner.minConfidence, 0.7);
      expect(r.verdict, MeatVerdict.lowConfidence);
      expect(r.top, MeatClass.spoiled);
      expect(r.isWarning, isFalse);
    });

    test('เท่ากับเกณฑ์พอดีถือว่าผ่าน, NaN ถือว่าความมั่นใจต่ำ', () {
      expect(
        MeatFreshnessRunner.interpret(MeatModelKind.beef, [
          0.3,
          0.7,
          0,
        ]).verdict,
        MeatVerdict.spoiled,
      );
      expect(
        MeatFreshnessRunner.interpret(
          MeatModelKind.beef,
          List.filled(3, double.nan),
        ).verdict,
        MeatVerdict.lowConfidence,
      );
    });

    test('จำนวนคลาสผิด = error', () {
      expect(
        () => MeatFreshnessRunner.interpret(MeatModelKind.beef, [0.5, 0.5]),
        throwsArgumentError,
      );
      expect(
        () => MeatFreshnessRunner.interpret(MeatModelKind.chickenPork, [
          0.5,
          0.3,
          0.2,
        ]),
        throwsArgumentError,
      );
    });
  });

  for (final kind in MeatModelKind.values) {
    group('ไฟล์ TFLite ${kind.name} ที่แปลงแล้ว', () {
      late LiteRtTmClassifier model;

      setUpAll(() {
        model = LiteRtTmClassifier.fromBuffer(
          File(kind.modelAsset).readAsBytesSync(),
          classCount: kind.classCount,
        );
      });
      tearDownAll(() => model.close());

      for (final entry in kerasReference[kind]!.entries) {
        test('ให้ผลเท่าต้นฉบับ: ${entry.key}', () {
          final image = img.decodePng(
            File('test/fixtures/mango/${entry.key}').readAsBytesSync(),
          )!;
          final probs = model.predict(tmPreprocess(image));
          expect(probs.length, kind.classCount);
          for (var i = 0; i < kind.classCount; i++) {
            expect(probs[i], closeTo(entry.value[i], 1e-3), reason: 'class $i');
          }
          expect(probs.reduce((a, b) => a + b), closeTo(1, 1e-4));
        });
      }

      test('จำนวนคลาสผิด = โหลดไม่ผ่าน', () {
        expect(
          () => LiteRtTmClassifier.fromBuffer(
            File(kind.modelAsset).readAsBytesSync(),
            classCount: kind.classCount + 1,
          ),
          throwsStateError,
        );
      });
    });
  }
}
