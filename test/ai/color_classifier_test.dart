import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../helpers.dart';

RgbSample hex(String h) {
  final v = int.parse(h.replaceFirst('#', ''), radix: 16);
  return RgbSample((v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF);
}

void main() {
  final classifier = loadTestClassifier();

  group('ชุดสีอ้างอิง', () {
    final json = jsonDecode(
      File(ColorClassifier.assetPath).readAsStringSync(),
    ) as Map<String, dynamic>;
    final colors = (json['colors'] as List).cast<Map<String, dynamic>>();

    test('มี 30–40 สี ทุกสีมีข้อมูลครบและไม่ซ้ำ', () {
      expect(colors.length, inInclusiveRange(30, 40));
      final hexPattern = RegExp(r'^#[0-9A-Fa-f]{6}$');
      final codePattern = RegExp(
        r'^(red|yellow|blue|orange|green|purple|brown|black|white|grey)(_light|_dark)?$',
      );
      for (final c in colors) {
        for (final key in [
          'id',
          'name_th',
          'name_en',
          'hex',
          'family',
          'coloradd_code',
        ]) {
          expect(
            (c[key] as String).isNotEmpty,
            isTrue,
            reason: '${c['id']} ขาด $key',
          );
        }
        expect(
          hexPattern.hasMatch(c['hex'] as String),
          isTrue,
          reason: c['hex'] as String,
        );
        expect(
          codePattern.hasMatch(c['coloradd_code'] as String),
          isTrue,
          reason: '${c['id']}: ${c['coloradd_code']}',
        );
      }
      expect(colors.map((c) => c['id']).toSet().length, colors.length);
      expect(colors.map((c) => c['hex']).toSet().length, colors.length);
      expect(colors.map((c) => c['name_th']).toSet().length, colors.length);
      expect(colors.map((c) => c['name_en']).toSet().length, colors.length);
    });

    test('มีสีในชีวิตประจำวันที่ระบุไว้ครบ', () {
      final th = colors.map((c) => c['name_th']).toSet();
      for (final name in [
        'แดง',
        'แดงเข้ม',
        'ชมพู',
        'ส้ม',
        'เหลือง',
        'เขียว',
        'เขียวอ่อน',
        'เขียวเข้ม',
        'ฟ้า',
        'น้ำเงิน',
        'กรมท่า',
        'ม่วง',
        'น้ำตาล',
        'เบจ',
        'ครีม',
        'เทา',
        'ดำ',
        'ขาว',
        'ทอง',
        'เงิน',
      ]) {
        expect(th, contains(name));
      }
    });
  });

  group('จำแนกสี', () {
    const expected = {
      '#FF0000': 'red',
      '#FFFF00': 'yellow',
      '#0000FF': 'blue',
      '#808080': 'grey',
      '#8B4513': 'brown',
    };
    expected.forEach((input, family) {
      test('$input ได้ตระกูล $family', () {
        final m = classifier.classify(hex(input));
        expect(
          m.family,
          family,
          reason: '${m.reference.nameEn} ΔE ${m.deltaE}',
        );
      });
    });

    test('สีอ้างอิงเองได้ ΔE 0 ความมั่นใจสูงสุด', () {
      for (final ref in classifier.references) {
        final m = classifier.classify(ref.rgb);
        expect(m.reference.id, ref.id);
        expect(m.deltaE, closeTo(0, 1e-9));
        expect(m.confidence, 1);
        expect(m.level, ConfidenceLevel.high);
        expect(m.isApproximate, isFalse);
      }
    });

    test('คืน HEX RGB Lab ของค่าที่วัดได้ และทางเลือก 3 อันดับเรียงตาม ΔE', () {
      final m = classifier.classify(const RgbSample(0x33, 0x66, 0xCC));
      expect(m.hex, '#3366CC');
      expect(m.rgb, const RgbSample(0x33, 0x66, 0xCC));
      expect(m.lab.b, lessThan(0));
      expect(m.alternatives, hasLength(3));
      expect(
        m.alternatives.map((a) => a.reference.id),
        isNot(contains(m.reference.id)),
      );
      expect(m.alternatives.first.deltaE, greaterThanOrEqualTo(m.deltaE));
      for (var i = 1; i < m.alternatives.length; i++) {
        expect(
          m.alternatives[i].deltaE,
          greaterThanOrEqualTo(m.alternatives[i - 1].deltaE),
        );
      }
    });

    test('ระดับความมั่นใจตาม ΔE: ≤5 สูง, 5–12 กลาง, >12 ต่ำ', () {
      expect(confidenceLevelFor(0), ConfidenceLevel.high);
      expect(confidenceLevelFor(5), ConfidenceLevel.high);
      expect(confidenceLevelFor(5.01), ConfidenceLevel.medium);
      expect(confidenceLevelFor(12), ConfidenceLevel.medium);
      expect(confidenceLevelFor(12.01), ConfidenceLevel.low);
      expect(confidenceFor(0), 1);
      expect(confidenceFor(5), closeTo(0.8, 1e-9));
      expect(confidenceFor(12), closeTo(0.52, 1e-9));
      expect(confidenceFor(40), 0);
      for (var d = 0.0; d < 30; d += 0.5) {
        expect(confidenceFor(d), inInclusiveRange(0, 1));
        expect(confidenceFor(d), greaterThanOrEqualTo(confidenceFor(d + 0.5)));
      }
    });
  });

  group('AnalysisPipeline', () {
    test('ภาพ → samplePatch → classify พร้อมเวลาและ JSON ตามแผน', () {
      final image = img.Image(width: 100, height: 100)
        ..clear(img.ColorRgb8(0x33, 0x66, 0xCC));
      final result = AnalysisPipeline(classifier).analyze(image, 0.5, 0.5);
      expect(result.hex, '#3366CC');
      expect(result.match.family, 'blue');
      expect(result.source, 'offline');
      expect(result.durationMs, greaterThanOrEqualTo(0));

      final json = result.toJson();
      expect(json['feature'], 'smart_analysis');
      expect((json['color'] as Map)['rgb'], [0x33, 0x66, 0xCC]);
      expect(
        (json['match'] as Map).keys,
        containsAll(['name_th', 'name_en', 'coloradd_code', 'delta_e']),
      );
      expect(json['confidence'], inInclusiveRange(0, 1));
      expect(json.keys, containsAll(['source', 'duration_ms']));
    });
  });
}
