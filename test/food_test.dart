import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/features/food/application/ripeness_analyzer.dart';
import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:colorsense_ai/features/food/presentation/food_labels.dart';
import 'package:colorsense_ai/features/food/presentation/food_result_view.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'capture_test.dart' show skinImage;
import 'helpers.dart';

void main() {
  final rules = loadTestRipeness();
  final refs = loadTestClassifier().references;
  const analyzer = RipenessAnalyzer();
  FoodType food(String id) => rules.byId(id)!;
  RipenessStage stageOf(String id, List<(List<int>, double)> parts) =>
      analyzer.analyze(skinImage(parts), food(id)).stage;

  const green = [120, 170, 60];
  const yellow = [235, 205, 50];
  const orange = [240, 130, 40];
  const dark = [70, 45, 25];
  const grey = [128, 128, 128];

  group('ripeness_rules.json', () {
    test('มี 5 ชนิดตามลำดับ และอ้างอิงสี/กลุ่มสีที่มีอยู่จริง', () {
      expect(rules.foods.map((f) => f.id), [
        'mango',
        'banana',
        'papaya',
        'avocado',
        'pork',
      ]);
      expect(food('pork').kind, FoodKind.meat);
      for (final f in rules.foods.where((f) => f.kind == FoodKind.fruit)) {
        final ids = f.classes.map((c) => c.id).toSet();
        for (final c in f.classes) {
          expect(refs.map((r) => r.id), contains(c.refId), reason: f.id);
        }
        expect(f.rules, isNotEmpty, reason: f.id);
        for (final r in f.rules) {
          for (final key in [...r.min.keys, ...r.max.keys]) {
            expect(ids, containsAll(key.split('+')), reason: '${f.id} $key');
          }
        }
      }
    });
  });

  group('กฎความสุก (ภาพสังเคราะห์)', () {
    test('กล้วย: เขียว / เขียวปนเหลือง / เหลือง / มีจุดดำ', () {
      expect(stageOf('banana', [(green, 1)]), RipenessStage.unripe);
      expect(
        stageOf('banana', [(yellow, 0.7), (green, 0.3)]),
        RipenessStage.ripening,
      );
      expect(stageOf('banana', [(yellow, 1)]), RipenessStage.ripe);
      expect(
        stageOf('banana', [(yellow, 0.6), (dark, 0.4)]),
        RipenessStage.overripe,
      );
    });

    test('มะม่วง: เขียว = ยังไม่สุก, เหลืองส้ม = สุก', () {
      expect(stageOf('mango', [(green, 1)]), RipenessStage.unripe);
      expect(
        stageOf('mango', [(green, 0.3), (yellow, 0.7)]),
        RipenessStage.ripening,
      );
      expect(
        stageOf('mango', [(yellow, 0.5), (orange, 0.5)]),
        RipenessStage.ripe,
      );
      expect(
        stageOf('mango', [(yellow, 0.6), (dark, 0.4)]),
        RipenessStage.overripe,
      );
    });

    test('มะละกอ: เขียว / เริ่มเหลือง / ส้ม / มีรอยช้ำ', () {
      expect(stageOf('papaya', [(green, 1)]), RipenessStage.unripe);
      expect(
        stageOf('papaya', [(green, 0.4), (yellow, 0.6)]),
        RipenessStage.ripening,
      );
      expect(stageOf('papaya', [(orange, 1)]), RipenessStage.ripe);
      expect(
        stageOf('papaya', [(orange, 0.7), (dark, 0.3)]),
        RipenessStage.overripe,
      );
    });

    test('อะโวคาโด: เขียว = ยังไม่สุก, ผิวเข้ม = สุก', () {
      expect(stageOf('avocado', [(green, 1)]), RipenessStage.unripe);
      expect(
        stageOf('avocado', [
          (green, 0.4),
          ([40, 30, 40], 0.6),
        ]),
        RipenessStage.ripening,
      );
      expect(
        stageOf('avocado', [
          ([40, 30, 40], 1),
        ]),
        RipenessStage.ripe,
      );
    });

    test('สีที่ไม่ตรงกฎ (เทา) = ไม่แน่ใจ ความมั่นใจ 0', () {
      for (final f in rules.foods.where((f) => f.kind == FoodKind.fruit)) {
        final r = analyzer.analyze(skinImage([(grey, 1)]), f);
        expect(r.stage, RipenessStage.unknown, reason: f.id);
        expect(r.confidence, 0);
      }
    });

    test('คำอธิบาย: สัดส่วนสีที่ใช้ตัดสินและกฎ', () {
      final r = analyzer.analyze(
        skinImage([(yellow, 0.6), (dark, 0.4)]),
        food('banana'),
      );
      expect(r.shares['yellow'], closeTo(0.6, 0.02));
      expect(r.shares['dark'], closeTo(0.4, 0.02));
      expect(r.found().map((e) => e.key.id), ['yellow', 'dark']);
      expect(r.rule!.min, {'dark': 0.25});
      expect(r.coverage, closeTo(1, 1e-9));
    });

    test('ความมั่นใจ: สีชัดสูง ใกล้เกณฑ์ต่ำกว่า สีที่ไม่รู้จักมากยิ่งต่ำ', () {
      final clear = analyzer.analyze(skinImage([(yellow, 1)]), food('banana'));
      final edge = analyzer.analyze(
        skinImage([(yellow, 0.5), (green, 0.15), (grey, 0.35)]),
        food('banana'),
      );
      expect(clear.confidence, greaterThan(0.95));
      expect(edge.stage, RipenessStage.ripening);
      expect(edge.confidence, lessThan(clear.confidence * 0.7));
    });

    test('ไม่แก้ไขภาพต้นฉบับ', () {
      final image = skinImage([(yellow, 0.6), (dark, 0.4)]);
      final before = image.getBytes().toList();
      analyzer.analyze(image, food('banana'));
      expect(image.getBytes().toList(), before);
    });

    test('กฎเงื่อนไข max และผลรวมหลายกลุ่ม', () {
      const rule = RipenessRule(
        RipenessStage.ripe,
        min: {'a+b': 0.5},
        max: {'c': 0.1},
      );
      expect(rule.matches({'a': 0.3, 'b': 0.3, 'c': 0.05}), isTrue);
      expect(rule.matches({'a': 0.3, 'b': 0.1, 'c': 0.05}), isFalse);
      expect(rule.matches({'a': 0.4, 'b': 0.4, 'c': 0.2}), isFalse);
    });
  });

  test('ข้อความที่อ่านออกเสียงทุกชนิด ทุกระดับ ทั้งไทยและอังกฤษ มีคำเตือนความปลอดภัย', () {
    final color = AnalysisPipeline(loadTestClassifier()).analyze(
      img.Image(width: 4, height: 4)..clear(img.ColorRgb8(222, 150, 150)),
      0.5,
      0.5,
    );
    for (final lang in ['th', 'en']) {
      final l10n = lookupAppLocalizations(Locale(lang));
      for (final f in rules.foods) {
        for (final s in RipenessStage.values) {
          final r = RipenessResult(
            food: f,
            stage: s,
            confidence: 0.5,
            shares: const {},
            coverage: 1,
          );
          final spoken = spokenFood(
            l10n,
            f,
            ripeness: f.kind == FoodKind.fruit ? r : null,
            color: color,
          );
          expect(
            spoken,
            endsWith(l10n.disclaimerFood),
            reason: '$lang ${f.id} $s',
          );
          if (f.kind == FoodKind.fruit) {
            expect(spoken, contains(stageName(l10n, s)));
          }
        }
      }
    }
  });
}
