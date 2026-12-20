import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/features/traffic/application/traffic_light_model.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_signal_classifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// ผลของโมเดลต้นฉบับ (TF.js 1.7.4 ในเบราว์เซอร์) กับภาพทดสอบสังเคราะห์ 224x224
/// ใช้ยืนยันว่าไฟล์ TFLite ที่แปลงแล้วให้ผลเท่ากับต้นฉบับ
/// ลำดับ: เขียว แดง เหลือง ไม่พบไฟ
const tfjsReference = {
  'synth_red.png': [
    8.344066770860081e-8,
    0.9999796152114868,
    0.000013625036444864236,
    0.000006662785835942486,
  ],
  'synth_yellow.png': [
    0.00005772891017841175,
    0.8861261606216431,
    0.11137476563453674,
    0.0024414684157818556,
  ],
  'noise.png': [
    0.000011912576155737042,
    0.000029263823307701387,
    0.0004995091585442424,
    0.9994593262672424,
  ],
  'sky.png': [
    0.2614358961582184,
    0.04202694073319435,
    0.0038168192841112614,
    0.692720353603363,
  ],
};

img.Image solid(int w, int h, int r, int g, int b) =>
    img.Image(width: w, height: h)..clear(img.ColorRgb8(r, g, b));

void main() {
  group('ลำดับคลาสตรงกับ metadata ของ Teachable Machine', () {
    test('labels: ไฟเขียว, ไฟแดง, ไฟเหลือง, ไม่พบไฟจราจร', () {
      final meta = jsonDecode(
        File('assets/models/traffic_light_metadata.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      // TM เขียน "ไฟเเดง" ด้วยสระเอสองตัว จึงเทียบตามที่ไฟล์เขียนไว้
      expect(meta['labels'], ['ไฟเขียว', 'ไฟเเดง', 'ไฟเหลือง', 'ไม่พบไฟจราจร']);
      expect(meta['imageSize'], TrafficLightModelRunner.inputSize);
      expect(TrafficLightClass.values, [
        TrafficLightClass.green,
        TrafficLightClass.red,
        TrafficLightClass.yellow,
        TrafficLightClass.noLight,
      ]);
    });
  });

  group('เกณฑ์ความมั่นใจ', () {
    test('ไฟแดงมั่นใจสูง = ฟันธงไฟแดง', () {
      final r = TrafficLightModelRunner.interpret([0.02, 0.93, 0.03, 0.02]);
      expect(r.verdict, TrafficModelVerdict.red);
      expect(r.signal, TrafficSignal.red);
      expect(r.confidence, closeTo(0.93, 1e-9));
    });

    test('ตำแหน่งคลาสถูกต้องทุกคลาส', () {
      expect(
        TrafficLightModelRunner.interpret([0.9, 0.05, 0.03, 0.02]).signal,
        TrafficSignal.green,
      );
      expect(
        TrafficLightModelRunner.interpret([0.05, 0.03, 0.9, 0.02]).signal,
        TrafficSignal.yellow,
      );
    });

    test('ไม่พบไฟจราจรชนะ = ไม่พบไฟ ไม่บอกสี', () {
      final r = TrafficLightModelRunner.interpret([0.01, 0.02, 0.01, 0.96]);
      expect(r.verdict, TrafficModelVerdict.noLight);
      expect(r.signal, isNull);
    });

    test('ต่ำกว่าเกณฑ์ = ไม่แน่ใจ ไม่ฟันธง แม้คลาสสูงสุดเป็นสีไฟ', () {
      final r = TrafficLightModelRunner.interpret([0.15, 0.79, 0.04, 0.02]);
      expect(r.verdict, TrafficModelVerdict.unsure);
      expect(r.top, TrafficLightClass.red);
      expect(r.signal, isNull);
    });

    test('เท่ากับเกณฑ์พอดีถือว่าผ่าน, NaN ถือว่าไม่แน่ใจ', () {
      expect(
        TrafficLightModelRunner.interpret([0.1, 0.1, 0.8, 0.0]).verdict,
        TrafficModelVerdict.yellow,
      );
      expect(
        TrafficLightModelRunner.interpret([
          double.nan,
          double.nan,
          double.nan,
          double.nan,
        ]).verdict,
        TrafficModelVerdict.unsure,
      );
    });

    test('จำนวนคลาสผิด = error', () {
      expect(
        () => TrafficLightModelRunner.interpret([0.5, 0.5]),
        throwsArgumentError,
      );
    });
  });

  group('เตรียมอินพุตแบบ Teachable Machine', () {
    test('normalize เป็น -1..1 ตามลำดับ R G B', () {
      final x = TrafficLightModelRunner.preprocess(solid(224, 224, 255, 0, 51));
      expect(x.length, 224 * 224 * 3);
      expect(x[0], closeTo(1, 1e-6));
      expect(x[1], closeTo(-1, 1e-6));
      expect(x[2], closeTo((51 - 127.5) / 127.5, 1e-6));
    });

    test('ภาพ 224x224 ไม่ถูกย่อหรือเลื่อน (พิกเซลตรงตัว)', () {
      final image = solid(224, 224, 0, 0, 0);
      image.setPixelRgb(10, 20, 255, 255, 255);
      final x = TrafficLightModelRunner.preprocess(image);
      final i = (20 * 224 + 10) * 3;
      expect(x[i], closeTo(1, 1e-6));
      expect(x[i - 3], closeTo(-1, 1e-6));
    });

    test('ภาพแนวตั้ง: ตัดสี่เหลี่ยมกลางภาพ และเลื่อนตามจุดที่เลือก', () {
      // บนครึ่งหนึ่งแดง ล่างครึ่งหนึ่งน้ำเงิน ขนาด 448x896
      final image = solid(448, 896, 0, 0, 255);
      for (var y = 0; y < 448; y++) {
        for (var x = 0; x < 448; x++) {
          image.setPixelRgb(x, y, 255, 0, 0);
        }
      }
      // กลางภาพ: แถวบนของกรอบ (y=224) ยังแดง แถวล่าง (y=671) น้ำเงิน
      final center = TrafficLightModelRunner.preprocess(image);
      expect(center[0], closeTo(1, 1e-6));
      expect(center[(223 * 224) * 3 + 2], closeTo(1, 1e-6));
      // เลือกบนสุด: กรอบเลื่อนไปชิดขอบบน ทั้งกรอบแดง
      final top = TrafficLightModelRunner.preprocess(image, cy: 0);
      expect(top[(223 * 224) * 3], closeTo(1, 1e-6));
      expect(top[(223 * 224) * 3 + 2], closeTo(-1, 1e-6));
    });

    test('ภาพใหญ่: เฉลี่ยพิกเซลย่อย (ลายตารางขาวดำ = เทา)', () {
      final image = img.Image(width: 896, height: 896);
      for (final p in image) {
        final v = (p.x + p.y).isEven ? 255 : 0;
        p.setRgb(v, v, v);
      }
      final x = TrafficLightModelRunner.preprocess(image);
      expect(x[0], closeTo(0, 1e-6));
      expect(x[x.length - 1], closeTo(0, 1e-6));
    });

    test('ไม่แก้ไขพิกเซลของภาพต้นฉบับ', () {
      final image = solid(300, 200, 12, 34, 56);
      image.setPixelRgb(5, 5, 200, 100, 50);
      final before = List<int>.of(image.toUint8List());
      TrafficLightModelRunner.preprocess(image, cx: 0.9, cy: 0.1);
      expect(image.toUint8List(), before);
    });
  });

  group('ไฟล์ TFLite ที่แปลงแล้ว ให้ผลเท่ากับโมเดล TF.js ต้นฉบับ', () {
    late LiteRtTrafficLightModel model;

    setUpAll(() {
      model = LiteRtTrafficLightModel.fromBuffer(
        File(trafficLightModelAsset).readAsBytesSync(),
      );
    });
    tearDownAll(() => model.close());

    for (final entry in tfjsReference.entries) {
      test(entry.key, () {
        final image = img.decodePng(
          File('test/fixtures/traffic_light/${entry.key}').readAsBytesSync(),
        )!;
        final probs = model.predict(TrafficLightModelRunner.preprocess(image));
        expect(probs.length, 4);
        for (var i = 0; i < 4; i++) {
          expect(probs[i], closeTo(entry.value[i], 1e-3), reason: 'class $i');
        }
        expect(probs.reduce((a, b) => a + b), closeTo(1, 1e-4));
      });
    }

    test('ภาพที่ไม่ใช่ไฟจราจร (สัญญาณรบกวน) = ไม่พบไฟ', () {
      final image = img.decodePng(
        File('test/fixtures/traffic_light/noise.png').readAsBytesSync(),
      )!;
      final r = TrafficLightModelRunner.run(model, image);
      expect(r.verdict, TrafficModelVerdict.noLight);
    });
  });
}
