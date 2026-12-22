import 'dart:convert';

import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/screening/application/plate_generator.dart';
import 'package:colorsense_ai/features/screening/application/screening_scorer.dart';
import 'package:colorsense_ai/features/screening/application/screening_summary.dart';
import 'package:colorsense_ai/features/screening/data/screening_repository.dart';
import 'package:colorsense_ai/features/vision_profile/vision_profile_page.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// ตอบทุกแผ่นถูก ยกเว้นประเภทใน [wrong] ที่ตอบผิดตามจำนวนที่กำหนด
List<PlateAnswer> answersWith(
  Map<PlateKind, int> wrong, {
  bool cantSee = false,
}) {
  final left = Map.of(wrong);
  return [
    for (final p in screeningPlates)
      if ((left[p.kind] ?? 0) > 0)
        PlateAnswer(p, cantSee ? null : (p.digit + 1) % 10)
          ..let((_) => left[p.kind] = left[p.kind]! - 1)
      else
        PlateAnswer(p, p.digit),
  ];
}

extension<T> on T {
  T let(void Function(T) f) {
    f(this);
    return this;
  }
}

final allOutcomeCases = <String, List<PlateAnswer>>{
  'ถูกหมด': answersWith({}),
  'protan': answersWith({PlateKind.protan: 3, PlateKind.deutan: 1}),
  'deutan': answersWith({PlateKind.deutan: 3}),
  'แดงเขียวไม่ชัด': answersWith({PlateKind.protan: 2, PlateKind.deutan: 2}),
  'tritan': answersWith({PlateKind.tritan: 2}),
  'หลายโทน': answersWith({
    PlateKind.protan: 3,
    PlateKind.deutan: 3,
    PlateKind.tritan: 2,
  }),
  'แผ่นควบคุมผิด': answersWith({PlateKind.control: 1}),
};

void main() {
  group('PlateGenerator', () {
    test('ชุดทดสอบ 10 แผ่น มีครบทุกประเภท ตัวเลข 0–9 และไม่ซ้ำ id', () {
      expect(screeningPlates.length, inInclusiveRange(8, 10));
      expect(
        screeningPlates.map((p) => p.id).toSet(),
        hasLength(screeningPlates.length),
      );
      for (final k in PlateKind.values) {
        expect(
          screeningPlates.where((p) => p.kind == k),
          isNotEmpty,
          reason: '$k',
        );
      }
      for (final p in screeningPlates) {
        expect(p.digit, inInclusiveRange(0, 9));
      }
    });

    test('seed คงที่: สร้างซ้ำได้ภาพเดิมทุกจุด และ seed ต่างกันได้ภาพต่างกัน', () {
      const spec = PlateSpec(
        id: 'x',
        kind: PlateKind.protan,
        digit: 5,
        seed: 77,
        contrast: 0.1,
      );
      const other = PlateSpec(
        id: 'y',
        kind: PlateKind.protan,
        digit: 5,
        seed: 78,
        contrast: 0.1,
      );
      String dump(List<PlateDot> ds) => ds
          .map(
            (d) => '${d.x},${d.y},${d.radius},${d.figure},${d.r},${d.g},${d.b}',
          )
          .join(';');
      final a = dump(generatePlate(spec));
      // ล้าง cache ไม่ได้ จึงเทียบกับ spec เดียวกันที่สร้างใหม่ด้วย id ต่างกัน
      const same = PlateSpec(
        id: 'x2',
        kind: PlateKind.protan,
        digit: 5,
        seed: 77,
        contrast: 0.1,
      );
      expect(dump(generatePlate(same)), a);
      expect(dump(generatePlate(other)), isNot(a));
    });

    test('จุดไม่ซ้อนกัน อยู่ในวงกลม และตัวเลขมีจุดมากพอให้อ่านได้', () {
      for (final spec in screeningPlates) {
        final dots = generatePlate(spec);
        expect(dots.length, greaterThan(250), reason: spec.id);
        final figure = dots.where((d) => d.figure).length;
        expect(figure, greaterThan(25), reason: spec.id);
        expect(figure, lessThan(dots.length ~/ 3), reason: spec.id);
        for (var i = 0; i < dots.length; i++) {
          final d = dots[i];
          final fromCenter =
              (Offset(d.x, d.y) - const Offset(0.5, 0.5)).distance;
          expect(fromCenter + d.radius, lessThanOrEqualTo(0.5));
          for (var j = i + 1; j < dots.length; j++) {
            final e = dots[j];
            expect(
              (Offset(d.x, d.y) - Offset(e.x, e.y)).distance,
              greaterThan(d.radius + e.radius),
            );
          }
        }
      }
    });

    test('รูปตัวเลขทุกตัวต่างกัน', () {
      Set<int> mask(int digit) => {
        for (var i = 0; i < 40; i++)
          for (var j = 0; j < 40; j++)
            if (isInDigit(digit, i / 40, j / 40)) i * 40 + j,
      };
      final masks = [for (var d = 0; d <= 9; d++) mask(d)];
      for (var a = 0; a <= 9; a++) {
        expect(masks[a].length, greaterThan(40), reason: '$a');
        for (var b = a + 1; b <= 9; b++) {
          final diff =
              masks[a].difference(masks[b]).length +
              masks[b].difference(masks[a]).length;
          expect(diff, greaterThan(30), reason: '$a กับ $b ต้องดูต่างกัน');
        }
      }
    });

    test('สีตัวเลขกับพื้นอยู่บนแนวสับสน: ต่างกันเฉพาะเซลล์รูปกรวยแกนเดียว', () {
      for (final spec in screeningPlates.where(
        (p) => p.kind != PlateKind.control,
      )) {
        final c = plateColors(spec);
        final bg = linearRgbToLms(c.background);
        final fg = linearRgbToLms(c.figure);
        final axis = switch (spec.kind) {
          PlateKind.protan => 0,
          PlateKind.deutan => 1,
          _ => 2,
        };
        for (var i = 0; i < 3; i++) {
          if (i == axis) {
            expect(
              fg[i] / bg[i],
              closeTo(1 + spec.contrast, 1e-9),
              reason: spec.id,
            );
          } else {
            expect(
              fg[i],
              closeTo(bg[i], 1e-9),
              reason: '${spec.id} แกน $i ต้องเท่าเดิม',
            );
          }
        }
      }
    });

    test('สีทุกจุดอยู่ในขอบเขตสีของจอ (ไม่ถูกตัดค่า) แม้สุ่มความสว่างแล้ว', () {
      for (final spec in screeningPlates) {
        final c = plateColors(spec);
        for (final v in [...c.background, ...c.figure]) {
          expect(v * (1 - luminanceJitter), greaterThan(0), reason: spec.id);
          expect(v * (1 + luminanceJitter), lessThan(1), reason: spec.id);
        }
      }
    });

    test('แผ่นควบคุมต่างกันที่ความสว่างชัดเจน (ทุกคนควรอ่านได้)', () {
      for (final spec in screeningPlates.where(
        (p) => p.kind == PlateKind.control,
      )) {
        final dots = generatePlate(spec);
        int sum(PlateDot d) => d.r + d.g + d.b;
        final brightestFigure = dots
            .where((d) => d.figure)
            .map(sum)
            .reduce((a, b) => a > b ? a : b);
        final darkestBackground = dots
            .where((d) => !d.figure)
            .map(sum)
            .reduce((a, b) => a < b ? a : b);
        expect(brightestFigure, lessThan(darkestBackground));
      }
    });
  });

  group('สรุปผลจากคำตอบ', () {
    test('ตอบถูกหมด: ไม่พบสัญญาณ แนะนำ Normal ไม่ต้องพบแพทย์', () {
      final r = scoreScreening(answersWith({}));
      expect(r.correct, 10);
      expect(r.outcome, ScreeningOutcome.noDifficulty);
      expect(r.suggestedProfile, VisionProfile.normal);
      expect(r.suggestEyeDoctor, isFalse);
    });

    test('ผิดแผ่นทดสอบเพียงแผ่นเดียวยังถือว่าไม่พบสัญญาณ', () {
      expect(
        scoreScreening(answersWith({PlateKind.protan: 1})).outcome,
        ScreeningOutcome.noDifficulty,
      );
      expect(
        scoreScreening(answersWith({PlateKind.tritan: 1})).outcome,
        ScreeningOutcome.noDifficulty,
      );
    });

    test('ผิด protan มากกว่า: แนะนำ Protanopia', () {
      final r = scoreScreening(
        answersWith({PlateKind.protan: 3, PlateKind.deutan: 1}),
      );
      expect(r.outcome, ScreeningOutcome.redGreenProtan);
      expect(r.suggestedProfile, VisionProfile.protanopia);
      expect(r.correct, 6);
      expect(r.suggestEyeDoctor, isTrue);
    });

    test('ผิด deutan มากกว่า: แนะนำ Deuteranopia', () {
      final r = scoreScreening(answersWith({PlateKind.deutan: 2}));
      expect(r.outcome, ScreeningOutcome.redGreenDeutan);
      expect(r.suggestedProfile, VisionProfile.deuteranopia);
    });

    test('ผิดแดง-เขียวเท่ากัน: แนะนำ Deuteranopia และบอกว่าแยกไม่ชัด', () {
      final r = scoreScreening(
        answersWith({PlateKind.protan: 2, PlateKind.deutan: 2}),
      );
      expect(r.outcome, ScreeningOutcome.redGreenUnclear);
      expect(r.suggestedProfile, VisionProfile.deuteranopia);
    });

    test('ผิด tritan ครบ: แนะนำ Tritanopia', () {
      final r = scoreScreening(
        answersWith({PlateKind.tritan: 2}, cantSee: true),
      );
      expect(r.outcome, ScreeningOutcome.blueYellow);
      expect(r.suggestedProfile, VisionProfile.tritanopia);
      expect(r.answers.where((a) => a.answer == null), hasLength(2));
    });

    test('มองไม่เห็นเกือบทุกแผ่น: อาจแยกสียากหลายโทน แนะนำ Monochromacy', () {
      final r = scoreScreening(
        answersWith({
          PlateKind.protan: 3,
          PlateKind.deutan: 3,
          PlateKind.tritan: 2,
        }, cantSee: true),
      );
      expect(r.outcome, ScreeningOutcome.broad);
      expect(r.suggestedProfile, VisionProfile.monochromacy);
      expect(
        scoreScreening(answersWith({PlateKind.protan: 2, PlateKind.tritan: 2}))
            .outcome,
        ScreeningOutcome.broad,
      );
    });

    test(
      'ตอบแผ่นควบคุมผิด: สรุปไม่ได้ ไม่แนะนำโปรไฟล์ และแนะนำทำใหม่/พบแพทย์',
      () {
        final r = scoreScreening(
          answersWith({PlateKind.control: 1, PlateKind.protan: 3}),
        );
        expect(r.outcome, ScreeningOutcome.inconclusive);
        expect(r.suggestedProfile, isNull);
        expect(r.suggestEyeDoctor, isTrue);
      },
    );
  });

  group('ข้อความสรุป', () {
    for (final lang in ['th', 'en']) {
      final l10n = lookupAppLocalizations(Locale(lang));
      for (final entry in allOutcomeCases.entries) {
        test(
          '$lang ${entry.key}: มีคำเตือนไม่ใช่การวินิจฉัยและข้อจำกัดเสมอ ไม่ใช้ถ้อยคำวินิจฉัย',
          () {
            final r = scoreScreening(entry.value);
            final lines = screeningSummary(l10n, r);
            final all = lines.map((l) => l.text).join('\n');
            expect(
              lines
                  .where((l) => l.kind == SummaryLineKind.disclaimer)
                  .single
                  .text,
              l10n.disclaimerScreening,
            );
            expect(
              lines.where((l) => l.kind == SummaryLineKind.accuracy),
              hasLength(1),
            );
            if (lang == 'th') {
              expect(all, contains('ไม่ใช่การวินิจฉัยทางการแพทย์'));
              for (final banned in [
                'คุณเป็นโรค',
                'ผลวินิจฉัย',
                'ผลการวินิจฉัย',
                'ตาบอดสี',
              ]) {
                expect(all, isNot(contains(banned)), reason: banned);
              }
            } else {
              expect(all, contains('not a medical diagnosis'));
              for (final banned in [
                'you have',
                'diagnosed',
                'your diagnosis',
                'colorblind',
                'color blind',
              ]) {
                expect(
                  all.toLowerCase(),
                  isNot(contains(banned)),
                  reason: banned,
                );
              }
            }
            expect(
              lines.any((l) => l.kind == SummaryLineKind.seeDoctor),
              r.outcome != ScreeningOutcome.noDifficulty,
            );
            expect(lines.first.text, l10n.screeningScore(r.correct, r.total));
          },
        );
      }
    }
  });

  group('หน้าจอคัดกรอง', () {
    void usePhoneView(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    Future<ProviderContainer> open(
      WidgetTester tester, {
      bool onboarded = true,
      double fontScale = 1.0,
      String lang = 'th',
    }) async {
      usePhoneView(tester);
      final c = await makeContainer(
        onboarded: onboarded,
        prefs: {'settings.language': lang, 'settings.fontScale': fontScale},
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      if (onboarded) {
        c.read(appRouterProvider).push('/screening');
      } else {
        await tester.tap(find.byKey(const Key('welcomeNextButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('doScreeningButton')));
      }
      await tester.pumpAndSettle();
      return c;
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final finder = find.byKey(Key(key));
      if (finder.evaluate().isEmpty) {
        // ListView สร้างลูกแบบ lazy ปุ่มที่อยู่ล่างจอจึงยังไม่มี ต้องเลื่อนหา
        await tester.scrollUntilVisible(
          finder,
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    /// เลื่อนหาแล้วตรวจว่ามีวิดเจ็ตนี้หนึ่งตัว
    Future<void> expectKey(WidgetTester tester, String key) async {
      final finder = find.byKey(Key(key));
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }
      expect(finder, findsOneWidget);
    }

    /// ตอบตาม [answerFor] จนครบ แล้วรอให้บันทึกลงฐานข้อมูลเสร็จ
    Future<void> answerAll(
      WidgetTester tester,
      int? Function(PlateSpec) answerFor,
    ) async {
      for (var i = 0; i < screeningPlates.length; i++) {
        final spec = screeningPlates[i];
        expect(find.byKey(ValueKey('plate_${spec.id}')), findsOneWidget);
        final a = answerFor(spec);
        await tapKey(tester, a == null ? 'answer_none' : 'answer_$a');
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('คำแนะนำก่อนเริ่มครบ และมีคำเตือนไม่ใช่การวินิจฉัย', (
      tester,
    ) async {
      await open(tester);
      expect(
        find.textContaining('ไม่ใช่การวินิจฉัยทางการแพทย์'),
        findsOneWidget,
      );
      expect(find.textContaining('ความสว่างหน้าจอ'), findsOneWidget);
      expect(find.textContaining('Night Light'), findsOneWidget);
      expect(find.textContaining('40 ซม.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('ยังไม่ผ่านการตรวจสอบความแม่นยำทางคลินิก'),
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      expect(
        find.byKey(const Key('screeningNextButton')),
        findsNothing,
        reason: 'ปุ่มข้ามมีเฉพาะตอน onboarding',
      );
    });

    testWidgets(
      'ทำจนจบ (ตอบถูกหมด): หน้าสรุปมีคำเตือน และบันทึกลง vision_screening_results',
      (tester) async {
        final c = await open(tester);
        await tapKey(tester, 'startScreeningButton');
        expect(find.text('ภาพที่ 1 จาก 10'), findsOneWidget);
        await answerAll(tester, (p) => p.digit);

        expect(find.byKey(const Key('screeningSummary')), findsOneWidget);
        expect(find.text('อ่านตัวเลขได้ 10 จาก 10 ภาพ'), findsOneWidget);
        expect(find.byKey(const Key('screeningDisclaimer')), findsOneWidget);
        expect(find.byKey(const Key('summary_seeDoctor')), findsNothing);

        final saved = await tester.runAsync(
          () => c.read(screeningRepositoryProvider).all(),
        );
        expect(saved, hasLength(1));
        expect(saved!.single.correct, 10);
        expect(saved.single.totalPlates, 10);
        expect(saved.single.suggestedProfile, 'normal');
        final json =
            jsonDecode(saved.single.answersJson) as Map<String, dynamic>;
        expect(json['outcome'], 'noDifficulty');
        expect((json['answers'] as List), hasLength(10));
      },
    );

    testWidgets(
      'ผิดแผ่น protan: แนะนำ Protanopia แนะนำพบจักษุแพทย์ กดใช้แล้วธีมเปลี่ยน',
      (tester) async {
        final c = await open(tester);
        await tapKey(tester, 'startScreeningButton');
        await answerAll(
          tester,
          (p) => p.kind == PlateKind.protan ? null : p.digit,
        );

        expect(find.byKey(const Key('summary_seeDoctor')), findsOneWidget);
        expect(find.byKey(const Key('screeningDisclaimer')), findsOneWidget);
        expect(find.text('อ่านตัวเลขได้ 7 จาก 10 ภาพ'), findsOneWidget);
        await tapKey(tester, 'useSuggestedProfileButton');
        expect(
          c.read(settingsProvider).visionProfile,
          VisionProfile.protanopia,
        );
        expect(
          find.byKey(const Key('screeningSummary')),
          findsNothing,
          reason: 'กลับไปหน้าก่อน',
        );
      },
    );

    testWidgets('ระหว่าง onboarding: ใช้โปรไฟล์ที่แนะนำแล้วไปหน้า 03', (
      tester,
    ) async {
      final c = await open(tester, onboarded: false);
      await expectKey(tester, 'screeningNextButton');
      await tapKey(tester, 'startScreeningButton');
      await answerAll(
        tester,
        (p) => p.kind == PlateKind.deutan ? (p.digit + 1) % 10 : p.digit,
      );
      await tapKey(tester, 'useSuggestedProfileButton');
      expect(
        c.read(settingsProvider).visionProfile,
        VisionProfile.deuteranopia,
      );
      expect(find.byType(VisionProfilePage), findsOneWidget);
    });

    testWidgets('เลือกเองได้ และทำใหม่ได้', (tester) async {
      await open(tester);
      await tapKey(tester, 'startScreeningButton');
      await answerAll(tester, (p) => p.digit);
      await tapKey(tester, 'retryScreeningButton');
      expect(find.text('ภาพที่ 1 จาก 10'), findsOneWidget);
      await answerAll(tester, (p) => p.digit);
      await tapKey(tester, 'chooseProfileButton');
      expect(find.byType(VisionProfilePage), findsOneWidget);
    });

    testWidgets('แผ่นควบคุมผิด: ไม่มีปุ่มใช้โปรไฟล์ แต่ยังเลือกเองได้', (
      tester,
    ) async {
      await open(tester);
      await tapKey(tester, 'startScreeningButton');
      await answerAll(
        tester,
        (p) => p.kind == PlateKind.control ? null : p.digit,
      );
      expect(find.byKey(const Key('useSuggestedProfileButton')), findsNothing);
      await expectKey(tester, 'chooseProfileButton');
      expect(find.byKey(const Key('summary_seeDoctor')), findsOneWidget);
    });

    for (final lang in ['th', 'en']) {
      testWidgets('ไม่ overflow ที่ fontScale 1.6 ($lang)', (tester) async {
        await open(tester, fontScale: 1.6, lang: lang);
        expect(tester.takeException(), isNull);
        await tapKey(tester, 'startScreeningButton');
        expect(tester.takeException(), isNull);
        await answerAll(
          tester,
          (p) => p.kind == PlateKind.tritan ? null : p.digit,
        );
        expect(tester.takeException(), isNull);
        await expectKey(tester, 'screeningDisclaimer');
      });
    }
  });
}
