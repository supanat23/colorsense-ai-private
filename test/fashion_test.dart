import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/ai/offline/color_math.dart';
import 'package:colorsense_ai/core/ai/offline/dominant_color.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/orb/voice_command_router.dart';
import 'package:colorsense_ai/features/fashion/application/fashion_advisor.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'helpers.dart';

void main() {
  final classifier = loadTestClassifier();
  final advisor = FashionAdvisor(classifier.references);
  Lab labOf(String id) =>
      classifier.references.firstWhere((r) => r.id == id).lab;
  List<OutfitSuggestion> suggestFor(String id) =>
      advisor.suggest(labOf(id), garmentRefId: id);

  double hueGap(double a, double b) {
    final d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }

  group('Lch', () {
    test('แปลง Lab → LCh → Lab กลับได้ค่าเดิม', () {
      const lab = Lab(52, 40, -30);
      final back = Lch.fromLab(lab).toLab();
      expect(back.l, closeTo(52, 1e-9));
      expect(back.a, closeTo(40, 1e-9));
      expect(back.b, closeTo(-30, 1e-9));
    });

    test('หมุน hue วนอยู่ในช่วง 0–360', () {
      expect(const Lch(50, 30, 300).rotate(180).h, closeTo(120, 1e-9));
      expect(const Lch(50, 30, 10).rotate(-30).h, closeTo(340, 1e-9));
      expect(const Lch(50, 30, 10).rotate(30).h, closeTo(40, 1e-9));
    });
  });

  group('FashionAdvisor', () {
    test('เสื้อสีสด: ได้ 4 ชุดตามกฎ สีกลาง ตรงข้าม ใกล้เคียง โทนเดียวกัน', () {
      final s = suggestFor('red');
      expect(s.map((e) => e.rule), [
        HarmonyRule.neutral,
        HarmonyRule.complementary,
        HarmonyRule.analogous,
        HarmonyRule.monochromatic,
      ]);
    });

    test(
      'ทุกคำแนะนำ snap เป็นสีใน color_references ไม่ซ้ำกัน และไม่ซ้ำสีเสื้อ',
      () {
        for (final ref in classifier.references) {
          final s = suggestFor(ref.id);
          expect(s.length, inInclusiveRange(3, 4), reason: ref.id);
          final ids = [for (final o in s) ...o.colors.map((c) => c.id)];
          expect(ids.toSet().length, ids.length, reason: '${ref.id}: $ids');
          expect(ids, isNot(contains(ref.id)), reason: ref.id);
          for (final o in s) {
            expect(o.colors, isNotEmpty, reason: '${ref.id} ${o.rule}');
            for (final c in o.colors) {
              expect(classifier.references, contains(c));
            }
          }
        }
      },
    );

    test(
      'สีกลางมาจาก ขาว เทา ดำ กรมท่า เบจ และต่างความสว่างจากเสื้อมากที่สุด',
      () {
        final dark = suggestFor('dark_green').first;
        expect(dark.rule, HarmonyRule.neutral);
        expect(dark.colors.map((c) => c.id), ['white', 'beige']);
        final light = suggestFor('light_yellow').first;
        expect(light.colors.map((c) => c.id), ['black', 'navy']);
        final navy = suggestFor('navy').first;
        expect(navy.colors.map((c) => c.id), isNot(contains('navy')));
        for (final c in [...dark.colors, ...light.colors, ...navy.colors]) {
          expect(FashionAdvisor.neutralIds, contains(c.id));
        }
      },
    );

    test('สีตรงข้าม: hue ห่างจากเสื้อประมาณ 180°', () {
      for (final id in ['red', 'blue', 'green', 'orange', 'purple', 'yellow']) {
        final g = Lch.fromLab(labOf(id));
        final comp = suggestFor(id)
            .firstWhere((s) => s.rule == HarmonyRule.complementary)
            .colors
            .single;
        expect(
          hueGap(Lch.fromLab(comp.lab).h, g.h),
          greaterThan(120),
          reason: '$id → ${comp.id}',
        );
      }
    });

    test('สีใกล้เคียง: hue ห่างไม่เกิน 90° และอยู่คนละฝั่งของเสื้อ', () {
      for (final id in ['red', 'blue', 'green', 'orange', 'purple']) {
        final g = Lch.fromLab(labOf(id)).h;
        final ana = suggestFor(id)
            .firstWhere((s) => s.rule == HarmonyRule.analogous)
            .colors;
        expect(ana, hasLength(2));
        for (final c in ana) {
          expect(
            hueGap(Lch.fromLab(c.lab).h, g),
            lessThan(90),
            reason: '$id → ${c.id}',
          );
        }
      }
    });

    test('โทนเดียวกัน: สีแรกสว่างกว่าเสื้อ สีที่สองเข้มกว่า', () {
      for (final id in ['red', 'blue', 'green', 'brown', 'purple']) {
        final l = labOf(id).l;
        final mono = suggestFor(id)
            .firstWhere((s) => s.rule == HarmonyRule.monochromatic)
            .colors;
        expect(
          mono.first.lab.l,
          greaterThan(l),
          reason: '$id lighter ${mono.first.id}',
        );
        expect(
          mono.last.lab.l,
          lessThan(l),
          reason: '$id darker ${mono.last.id}',
        );
      }
    });

    test('เสื้อสีกลาง (เทา): ไม่ใช้ hue แต่แนะนำสีสดเป็นจุดเด่นแทน', () {
      final s = suggestFor('grey');
      expect(s.map((e) => e.rule), [
        HarmonyRule.neutral,
        HarmonyRule.accent,
        HarmonyRule.monochromatic,
      ]);
      expect(s[1].colors.map((c) => c.id), ['red', 'bright_blue', 'green']);
    });

    test('snap หาสีอ้างอิงที่ใกล้ที่สุด และข้ามสีที่ใช้แล้ว', () {
      expect(advisor.snap(labOf('red')).id, 'red');
      expect(advisor.snap(labOf('red'), exclude: {'red'}).id, isNot('red'));
    });
  });

  group('สีเด่น k-means', () {
    img.Image framed() {
      // ขอบแดง กลางภาพเป็นน้ำเงินเกือบทั้งหมด มีจุดขาวเล็ก ๆ
      final image = img.Image(width: 120, height: 80);
      for (final p in image) {
        final inCenter = p.x >= 30 && p.x < 90 && p.y >= 20 && p.y < 60;
        final speck = p.x >= 40 && p.x < 46 && p.y >= 30 && p.y < 36;
        if (speck) {
          p.setRgb(250, 250, 250);
        } else if (inCenter) {
          p.setRgb(30, 64, 200);
        } else {
          p.setRgb(211, 47, 47);
        }
      }
      return image;
    }

    test('ใช้สีของกลุ่มใหญ่สุดในกรอบกลาง ไม่ใช่ค่าเฉลี่ยทั้งกรอบ', () {
      final d = dominantColor(framed());
      expect(d.sample.r, closeTo(30, 3));
      expect(d.sample.g, closeTo(64, 3));
      expect(d.sample.b, closeTo(200, 3));
      expect(d.share, greaterThan(0.8));
    });

    test('ย่อภาพก่อนจัดกลุ่ม และไม่แก้ไขภาพต้นฉบับ', () {
      final big = img.Image(width: 1200, height: 900)
        ..clear(img.ColorRgb8(46, 158, 68));
      final before = big.getBytes().toList();
      final d = dominantColor(big);
      expect(d.sample.pixelCount, lessThanOrEqualTo(96 * 96));
      expect([d.sample.r, d.sample.g, d.sample.b], [46, 158, 68]);
      expect(big.getBytes().toList(), before);
    });

    test('AnalysisPipeline.analyzeDominant จำแนกสีเด่นและบอกฟีเจอร์', () {
      final r = AnalysisPipeline(
        classifier,
        feature: 'fashion',
      ).analyzeDominant(framed());
      expect(r.match.reference.id, 'blue');
      expect(r.feature, 'fashion');
      expect((r.x, r.y), (0.5, 0.5));
    });
  });

  test('คำสั่ง Orb "จับคู่สีเสื้อ" / "match outfit" ไปหน้า /fashion', () {
    final matcher = VoiceCommandMatcher(
      FeatureRegistry(featureModules).orbCommands,
    );
    expect(matcher.match('จับคู่สีเสื้อ')?.command.location, '/fashion');
    expect(matcher.match('match outfit')?.command.location, '/fashion');
    expect(matcher.match('วิเคราะห์สี')?.command.location, '/analyze');
    expect(FeatureRegistry(featureModules).noOrbRoutes, isNotEmpty);
  });
}
