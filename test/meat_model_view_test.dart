import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/features/food/application/meat_freshness_model.dart';
import 'package:colorsense_ai/features/food/presentation/meat_model_opinion.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'capture_test.dart' show skinImage;
import 'helpers.dart';

const _pink = [200, 110, 110];

/// โมเดลเนื้อปลอม คืนความน่าจะเป็นที่กำหนด
class FakeMeatModel implements TmClassifier {
  FakeMeatModel(this.probabilities);

  List<double> probabilities;
  int calls = 0;
  int? lastInputLength;

  @override
  List<double> predict(Float32List input) {
    calls++;
    lastInputLength = input.length;
    return probabilities;
  }

  @override
  void close() {}
}

/// เปิดหน้าเนื้อหมู/ไก่ (pork) หรือเนื้อวัว (beef) เลือกภาพจากแกลเลอรี
Future<Harness> openMeat(
  WidgetTester tester, {
  String food = 'pork',
  FakeMeatModel? beef,
  FakeMeatModel? chickenPork,
  String language = 'en',
  bool autoSpeak = false,
  Map<String, Object> prefs = const {},
}) async {
  final h = await openCapture(
    tester,
    path: '/food/$food',
    beefModel: beef,
    chickenPorkModel: chickenPork,
    language: language,
    autoSpeak: autoSpeak,
    galleryImage: () => img.encodePng(skinImage(const [(_pink, 1)])),
    prefs: prefs,
  );
  await tester.tap(find.byKey(const Key('galleryButton')));
  await tester.pumpAndSettle();
  return h;
}

Future<void> showCard(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const Key('meatModelResult')),
    120,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('foodResultList')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.dragUntilVisible(
    find.byKey(const Key('saveButton')),
    find.byKey(const Key('foodResultList')),
    const Offset(0, -150),
  );
  await tester.ensureVisible(find.byKey(const Key('saveButton')));
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(find.byKey(const Key('saveButton')));
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

String semanticsOf(WidgetTester tester) =>
    tester.getSemantics(find.byKey(const Key('meatModelResult'))).label;

void main() {
  group('ผลหลัก: ระดับความสดจากโมเดลของหน้านั้น', () {
    testWidgets(
      'หน้าเนื้อหมู/ไก่: ใช้โมเดลไก่/หมูเท่านั้น ดิบ (สด) ตัวใหญ่ + แถบ 3 ขั้น อยู่เหนือสีที่วัดได้',
      (tester) async {
        final beef = FakeMeatModel([0.9, 0.05, 0.05]);
        final chicken = FakeMeatModel([0.05, 0.05, 0.9, 0.0]);
        await openMeat(tester, beef: beef, chickenPork: chicken);
        expect(chicken.calls, 1);
        expect(chicken.lastInputLength, 224 * 224 * 3);
        expect(beef.calls, 0, reason: 'หน้าเนื้อหมู/ไก่ไม่ใช้โมเดลเนื้อวัว');
        expect(find.text('Pork/Chicken result'), findsOneWidget);

        // ผลหลักอยู่บนสุด สีที่วัดได้ + รายการตรวจเองอยู่ด้านล่าง
        expect(find.byKey(const Key('meatResult')), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(const Key('meatModelOpinion'))).dy,
          lessThan(tester.getTopLeft(find.byKey(const Key('meatResult'))).dy),
        );
        // ไม่มีปุ่มเลือกโมเดลในการ์ดแล้ว (หัวข้อที่เลือกเป็นตัวกำหนด)
        expect(find.byKey(const Key('meatModelKindSwitch')), findsNothing);
        expect(find.byType(SegmentedButton<MeatModelKind>), findsNothing);
        expect(
          find.text('Meat freshness level (preliminary, experimental)'),
          findsOneWidget,
        );
        expect(textOf(tester, 'meatLevel_fresh'), 'Raw (fresh)');
        expect(textOf(tester, 'meatModelConfidence'), 'Confidence 90%');
        expect(
          textOf(tester, 'meatModel_fresh'),
          startsWith('Preliminary estimate'),
        );
        await showCard(tester);
        expect(find.byKey(const Key('meatTrack_chickenPork')), findsOneWidget);
        expect(find.byKey(const Key('meatStep_fresh_on')), findsOneWidget);
        expect(
          find.byKey(const Key('meatStep_startingToSpoil')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('meatStep_spoiled')), findsOneWidget);
        expect(
          find.text('Freshness level (not cooking doneness)'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('meatModelCaution')), findsNothing);
        expect(
          textOf(tester, 'meatModelNote'),
          contains('cannot confirm that the food is safe'),
        );
        final label = semanticsOf(tester);
        expect(label, contains('Raw (fresh)'));
        expect(label, contains('Confidence 90%'));
      },
    );

    testWidgets(
      'หน้าเนื้อวัว: ใช้โมเดลเนื้อวัวเท่านั้น เน่า = แถบ 2 ขั้น สไตล์คำเตือน (ภาษาไทย)',
      (tester) async {
        final beef = FakeMeatModel([0.05, 0.9, 0.05]);
        final chicken = FakeMeatModel([0.05, 0.05, 0.9, 0.0]);
        await openMeat(
          tester,
          food: 'beef',
          beef: beef,
          chickenPork: chicken,
          language: 'th',
        );
        expect(beef.calls, 1);
        expect(chicken.calls, 0, reason: 'หน้าเนื้อวัวไม่ใช้โมเดลไก่/หมู');
        expect(find.text('ผลประเมินเนื้อวัว'), findsOneWidget);
        expect(textOf(tester, 'meatLevel_spoiled'), 'เน่า');
        expect(
          textOf(tester, 'meatModel_spoiled'),
          'ประเมินเบื้องต้น: อาจเน่าแล้ว',
        );
        expect(find.byKey(const Key('meatModelCaution')), findsOneWidget);
        expect(find.byKey(const Key('meatModelKindSwitch')), findsNothing);
        await showCard(tester);
        expect(find.byKey(const Key('meatTrack_beef')), findsOneWidget);
        expect(find.byKey(const Key('meatStep_fresh')), findsOneWidget);
        expect(find.byKey(const Key('meatStep_spoiled_on')), findsOneWidget);
        expect(find.byKey(const Key('meatStep_startingToSpoil')), findsNothing);
        expect(
          find.byKey(const Key('meatStep_startingToSpoil_on')),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('meatModelOpinion')),
            matching: find.byIcon(Icons.report_outlined),
          ),
          findsWidgets,
        );
        expect(semanticsOf(tester), contains('ควรระวัง'));
        expect(
          textOf(tester, 'meatModelNote'),
          contains('ไม่สามารถยืนยันได้ว่าอาหารปลอดภัย'),
        );
      },
    );

    testWidgets('ไม่พบเนื้อ = ผลหลักไม่แน่ใจ ไม่มีขั้นใดถูกเลือก', (
      tester,
    ) async {
      await openMeat(
        tester,
        food: 'beef',
        beef: FakeMeatModel([0.02, 0.03, 0.95]),
      );
      expect(textOf(tester, 'meatLevel_uncertain'), 'Uncertain');
      expect(textOf(tester, 'meatModel_uncertain'), startsWith('Uncertain'));
      expect(find.byKey(const Key('meatModelConfidence')), findsNothing);
      expect(find.byKey(const Key('meatModelCaution')), findsNothing);
      for (final c in ['fresh', 'spoiled']) {
        expect(find.byKey(Key('meatStep_$c')), findsOneWidget);
        expect(find.byKey(Key('meatStep_${c}_on')), findsNothing);
      }
    });

    testWidgets('ความมั่นใจต่ำกว่าเกณฑ์ = คำเตือนความมั่นใจต่ำ ไม่ฟันธง', (
      tester,
    ) async {
      await openMeat(
        tester,
        language: 'th',
        chickenPork: FakeMeatModel([0.55, 0.25, 0.1, 0.1]),
      );
      expect(textOf(tester, 'meatLevel_lowConfidence'), 'ไม่แน่ใจ');
      expect(
        textOf(tester, 'meatModel_lowConfidence'),
        'ไม่แน่ใจ: ความมั่นใจสูงสุด 55% ต่ำกว่าเกณฑ์ 70% จึงไม่ฟันธง',
      );
      expect(find.byKey(const Key('meatModelLowConfidence')), findsOneWidget);
      expect(find.byKey(const Key('meatModelConfidence')), findsNothing);
      expect(find.byKey(const Key('meatStep_spoiled_on')), findsNothing);
    });

    testWidgets('เนื้อหมู/ไก่เริ่มเน่า = ขั้นกลางถูกเลือก พร้อมป้ายควรระวัง', (
      tester,
    ) async {
      await openMeat(
        tester,
        chickenPork: FakeMeatModel([0.05, 0.85, 0.05, 0.05]),
      );
      expect(textOf(tester, 'meatLevel_startingToSpoil'), 'Starting to spoil');
      expect(
        find.byKey(const Key('meatStep_startingToSpoil_on')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('meatModelCaution')), findsOneWidget);
    });

    testWidgets(
      'แตะจุดใหม่ = รันโมเดลใหม่ และบันทึกระดับลงประวัติ (เนื้อวัว)',
      (tester) async {
        final beef = FakeMeatModel([0.05, 0.9, 0.05]);
        final h = await openMeat(tester, food: 'beef', beef: beef);
        expect(beef.calls, 1);
        final rect = tester.getRect(find.byKey(const Key('foodTapArea')));
        await tester.tapAt(rect.center + const Offset(-20, -20));
        await tester.pumpAndSettle();
        expect(beef.calls, 2);

        await save(tester);
        final rows = await tester.runAsync(
          () => h.db.select(h.db.foodAnalysis).get(),
        );
        expect(rows!.single.foodType, 'beef');
        expect(rows.single.stage, 'meat_spoiled');
        expect(rows.single.confidence, closeTo(0.9, 1e-6));
        expect(rows.single.explanation, contains('"meat_model"'));
        expect(rows.single.explanation, contains('"verdict":"spoiled"'));
        expect(rows.single.explanation, contains('"model":"beef"'));
        final history = await tester.runAsync(
          () => h.db.select(h.db.analysisHistory).get(),
        );
        expect(history!.single.summaryEn, 'Beef: Spoiled');
        expect(history.single.summaryTh, 'เนื้อวัว: เน่า');
      },
    );

    testWidgets('ไม่แน่ใจ: ประวัติบันทึกว่าไม่แน่ใจ (เนื้อหมู/ไก่)', (
      tester,
    ) async {
      final h = await openMeat(
        tester,
        chickenPork: FakeMeatModel([0.02, 0.03, 0.05, 0.9]),
      );
      await save(tester);
      final rows = await tester.runAsync(
        () => h.db.select(h.db.foodAnalysis).get(),
      );
      expect(rows!.single.foodType, 'pork');
      expect(rows.single.stage, 'meat_uncertain');
      expect(rows.single.explanation, contains('"model":"chickenPork"'));
      final history = await tester.runAsync(
        () => h.db.select(h.db.analysisHistory).get(),
      );
      expect(history!.single.summaryEn, 'Pork/Chicken: Uncertain');
      expect(history.single.summaryTh, 'เนื้อหมู/ไก่: ไม่แน่ใจ');
    });

    for (final food in ['pork', 'beef']) {
      testWidgets(
        '$food: โหลดโมเดลไม่ได้ = ไม่มีผลประเมินระดับ (ไม่มีระดับปลอม) ชี้ไปที่รายการตรวจ',
        (tester) async {
          final h = await openMeat(tester, food: food);
          expect(find.byKey(const Key('meatResult')), findsOneWidget);
          expect(textOf(tester, 'meatNoLevel'), 'No level estimate');
          expect(
            find.textContaining("The AI model can't run on this device"),
            findsOneWidget,
          );
          expect(
            find.textContaining('Check the meat with the list below'),
            findsOneWidget,
          );
          expect(find.byKey(const Key('meatTrack_beef')), findsNothing);
          expect(find.byKey(const Key('meatTrack_chickenPork')), findsNothing);
          expect(find.byKey(const Key('meatModelConfidence')), findsNothing);
          expect(semanticsOf(tester), contains('No level estimate'));

          await save(tester);
          final rows = await tester.runAsync(
            () => h.db.select(h.db.foodAnalysis).get(),
          );
          expect(rows!.single.stage, 'color_only');
          final history = await tester.runAsync(
            () => h.db.select(h.db.analysisHistory).get(),
          );
          expect(
            history!.single.summaryEn,
            '${food == 'beef' ? 'Beef' : 'Pork/Chicken'}: No level estimate',
          );
        },
      );

      testWidgets(
        '$food: ปิดในตั้งค่า = ไม่มีผลประเมินระดับ บอกเหตุผล และไม่รันโมเดล',
        (tester) async {
          final beef = FakeMeatModel([0.9, 0.05, 0.05]);
          final chicken = FakeMeatModel([0.05, 0.05, 0.9, 0.0]);
          await openMeat(
            tester,
            food: food,
            beef: beef,
            chickenPork: chicken,
            prefs: const {'settings.meatFreshnessModel': false},
          );
          expect(find.byKey(const Key('meatResult')), findsOneWidget);
          expect(find.byKey(const Key('meatModelOpinion')), findsNothing);
          expect(find.byKey(const Key('meatNoLevelOff')), findsOneWidget);
          expect(textOf(tester, 'meatNoLevel'), 'No level estimate');
          expect(find.textContaining('turned off'), findsOneWidget);
          expect(
            tester.getSemantics(find.byKey(const Key('meatNoLevelOff'))).label,
            contains('Settings > Experimental features'),
          );
          expect(beef.calls + chicken.calls, 0);
        },
      );
    }

    testWidgets('หน้าผลไม้ (มะม่วง) ไม่แสดงผลเนื้อสัตว์', (tester) async {
      final beef = FakeMeatModel([0.9, 0.05, 0.05]);
      final chicken = FakeMeatModel([0.05, 0.05, 0.9, 0.0]);
      await openMeat(tester, food: 'mango', beef: beef, chickenPork: chicken);
      expect(find.byKey(const Key('ripenessResult')), findsOneWidget);
      expect(find.byKey(const Key('meatModelOpinion')), findsNothing);
      expect(find.byKey(const Key('meatNoLevelOff')), findsNothing);
      expect(beef.calls + chicken.calls, 0);
    });
  });

  group('อ่านออกเสียงอัตโนมัติ', () {
    testWidgets('รอผลโมเดล แล้วอ่านระดับ + ความมั่นใจ ไม่อ่านสีก่อน', (
      tester,
    ) async {
      final h = await openMeat(
        tester,
        chickenPork: FakeMeatModel([0.05, 0.05, 0.9, 0.0]),
        autoSpeak: true,
      );
      final texts = h.tts.spoken.map((s) => s.text).toList();
      expect(texts, isNotEmpty);
      expect(texts.any((t) => t.contains('measures as')), isFalse);
      expect(
        texts.last,
        startsWith(
          'Pork/Chicken freshness level: Raw (fresh), confidence 90%.',
        ),
      );
      expect(texts.last, contains('Check the smell'));
      expect(texts.last, contains('cannot confirm'));
    });

    testWidgets('เนื้อวัวไม่แน่ใจ: อ่านว่าไม่แน่ใจ (ภาษาไทย)', (tester) async {
      final h = await openMeat(
        tester,
        food: 'beef',
        language: 'th',
        beef: FakeMeatModel([0.02, 0.03, 0.95]),
        autoSpeak: true,
      );
      expect(
        h.tts.spoken.last.text,
        startsWith('เนื้อวัว ไม่แน่ใจระดับความสด'),
      );
      expect(
        h.tts.spoken.last.text,
        contains('ไม่สามารถยืนยันความปลอดภัยของอาหารได้'),
      );
    });

    testWidgets('โหลดโมเดลไม่ได้: อ่านว่าไม่มีผลระดับ พร้อมสีและรายการตรวจ', (
      tester,
    ) async {
      final h = await openMeat(tester, autoSpeak: true);
      expect(
        h.tts.spoken.last.text,
        startsWith('No freshness level for this Pork/Chicken.'),
      );
      expect(h.tts.spoken.last.text, contains('Check the smell'));
      expect(h.tts.spoken.last.text, contains('cannot confirm'));
    });
  });

  group('ตัวอักษรใหญ่ 1.6 เท่า', () {
    for (final lang in ['th', 'en']) {
      testWidgets('ผลหลักและแถบระดับไม่ล้น ($lang)', (tester) async {
        await openMeat(
          tester,
          language: lang,
          chickenPork: FakeMeatModel([0.1, 0.8, 0.05, 0.05]),
          prefs: const {'settings.fontScale': 1.6},
        );
        await showCard(tester);
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const Key('meatStep_startingToSpoil_on')),
          findsOneWidget,
        );
        await openMeat(
          tester,
          food: 'beef',
          language: lang,
          beef: FakeMeatModel([0.9, 0.05, 0.05]),
          prefs: const {'settings.fontScale': 1.6},
        );
        await showCard(tester);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('meatStep_fresh_on')), findsOneWidget);
      });
    }
  });

  group('ขั้นของแต่ละโมเดล', () {
    test('ไก่/หมู 3 ขั้น, เนื้อวัว 2 ขั้น (ไม่มีขั้นกลาง)', () {
      expect(meatSteps(MeatModelKind.chickenPork), [
        MeatClass.fresh,
        MeatClass.startingToSpoil,
        MeatClass.spoiled,
      ]);
      expect(meatSteps(MeatModelKind.beef), [
        MeatClass.fresh,
        MeatClass.spoiled,
      ]);
      // ขั้นที่แสดงต้องเป็นคลาสที่โมเดลบอกได้จริง (ไม่รวมไม่พบเนื้อ)
      for (final k in MeatModelKind.values) {
        expect(
          meatSteps(k).toSet(),
          k.classes.where((c) => c != MeatClass.notFound).toSet(),
        );
      }
    });
  });

  group('ข้อความ', () {
    for (final lang in ['th', 'en']) {
      test('ผลของโมเดล ($lang) ไม่บอกว่าปลอดภัยหรือกินได้', () {
        final l = lookupAppLocalizations(Locale(lang));
        final verdicts = [
          l.meatModelFresh,
          l.meatModelFreshHelp,
          l.meatModelStartingToSpoil,
          l.meatModelStartingToSpoilHelp,
          l.meatModelSpoiled,
          l.meatModelSpoiledHelp,
          l.meatModelUncertain,
          l.meatModelUncertainHelp,
          l.meatModelLowConfidence(50, 70),
          l.meatModelLowConfidenceHelp,
          l.meatLevelFresh,
          l.meatLevelStartingToSpoil,
          l.meatLevelSpoiled,
          l.meatLevelUncertain,
          l.meatTrackTitle,
          l.meatNoLevel,
          l.meatNoLevelOff,
          l.meatNoLevelHelp,
          l.meatSpokenLevel('x', l.meatLevelFresh, 90),
          l.meatSpokenUncertain('x'),
          l.meatSpokenChecks,
        ];
        for (final v in verdicts) {
          expect(v.toLowerCase(), isNot(contains('safe')), reason: v);
          expect(v, isNot(contains('ปลอดภัย')), reason: v);
          expect(v, isNot(contains('กินได้')), reason: v);
        }
        for (final v in [
          l.meatModelFresh,
          l.meatModelStartingToSpoil,
          l.meatModelSpoiled,
        ]) {
          expect(
            v,
            startsWith(
              lang == 'th' ? 'ประเมินเบื้องต้น' : 'Preliminary estimate',
            ),
          );
        }
      });
    }
  });

  group('ตั้งค่า: ฟีเจอร์ทดลอง ประเมินความสดเนื้อสัตว์', () {
    test(
      'ค่าเริ่มต้นเปิด (สวิตช์เดียวใช้กับทั้งสองหน้า) และบันทึก/อ่านกลับได้',
      () async {
        expect(const AppSettings().meatFreshnessModel, isTrue);
        final store = await makeSettingsStore();
        await store.save(const AppSettings(meatFreshnessModel: false));
        final reopened = await makeSettingsStore(reset: false)
            .then((s) => s.load());
        expect(reopened.meatFreshnessModel, isFalse);
      },
    );

    test('แต่ละหน้าใช้โมเดลของตัวเอง', () {
      expect(meatKindForFood('pork'), MeatModelKind.chickenPork);
      expect(meatKindForFood('beef'), MeatModelKind.beef);
    });

    testWidgets('หน้าตั้งค่ามีสวิตช์ + ป้ายทดลอง กดแล้วปิดได้', (tester) async {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await makeContainer(prefs: {'settings.language': 'en'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/settings');
      await tester.pumpAndSettle();
      await openExperimental(tester);

      final sw = find.byKey(const Key('meatFreshnessModelSwitch'));
      await tester.scrollUntilVisible(
        sw,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('settingsList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('AI meat freshness estimate'), findsOneWidget);
      expect(find.byKey(const Key('meatFreshnessModelBadge')), findsOneWidget);
      expect(tester.widget<SwitchListTile>(sw).value, isTrue);
      await tester.tap(sw);
      await tester.pumpAndSettle();
      expect(c.read(settingsProvider).meatFreshnessModel, isFalse);
    });
  });
}
