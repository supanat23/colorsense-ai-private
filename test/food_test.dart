import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/features/food/application/ripeness_analyzer.dart';
import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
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
    test('มี 4 ชนิดตามลำดับ (เอามะละกอและอะโวคาโดออก แยกเนื้อวัวจากเนื้อหมู/ไก่) และอ้างอิงสี/กลุ่มสีที่มีอยู่จริง', () {
      expect(rules.foods.map((f) => f.id), ['mango', 'banana', 'pork', 'beef']);
      expect(food('pork').kind, FoodKind.meat);
      // id pork เดิม (ประวัติเก่ายังเปิดได้) เป็นหน้าเนื้อหมู/ไก่ และเพิ่มหน้าเนื้อวัว
      expect(food('pork').name('th'), 'เนื้อหมู/ไก่');
      expect(food('pork').name('en'), 'Pork/Chicken');
      expect(food('beef').kind, FoodKind.meat);
      expect(food('beef').name('th'), 'เนื้อวัว');
      expect(food('beef').name('en'), 'Beef');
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

    test('ไม่มีมะละกอและอะโวคาโดในรายการแล้ว', () {
      expect(rules.byId('papaya'), isNull);
      expect(rules.byId('avocado'), isNull);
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
      final heard = <String>{};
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
            // แต่ละระดับพูดไม่เหมือนกัน และบอกชื่ออาหารเสมอ
            expect(spoken, contains(f.name(lang)));
            expect(heard.add('${f.id}|$spoken'), isTrue, reason: '$s');
          }
        }
      }
    }
  });
}
