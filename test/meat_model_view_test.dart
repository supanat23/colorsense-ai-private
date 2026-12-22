import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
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

/// เปิดหน้าเนื้อหมู เลือกภาพจากแกลเลอรี
Future<Harness> openMeat(
  WidgetTester tester, {
  String food = 'pork',
  FakeMeatModel? beef,
  FakeMeatModel? chickenPork,
  String language = 'en',
  String? kind = 'beef',
  Map<String, Object> prefs = const {},
}) async {
  final h = await openCapture(
    tester,
    path: '/food/$food',
    beefModel: beef,
    chickenPorkModel: chickenPork,
    language: language,
    autoSpeak: false,
    galleryImage: () => img.encodePng(skinImage(const [(_pink, 1)])),
    // null = ไม่มีตัวเลือกที่บันทึกไว้ (ใช้ค่าเริ่มต้นของแอป)
    prefs: {'settings.meatModelKind': ?kind, ...prefs},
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

String semanticsOf(WidgetTester tester) =>
    tester.getSemantics(find.byKey(const Key('meatModelResult'))).label;

void main() {
  group('การ์ดประเมินความสดเนื้อสัตว์ (ทดลอง)', () {
    testWidgets(
      'ค่าเริ่มต้นใช้โมเดลเนื้อไก่/หมู: ดิบ = ประเมินเบื้องต้น ไม่มีป้ายเตือน',
      (tester) async {
        final beef = FakeMeatModel([0.9, 0.05, 0.05]);
        final chicken = FakeMeatModel([0.05, 0.05, 0.9, 0.0]);
        await openMeat(tester, beef: beef, chickenPork: chicken, kind: null);
        // ผลหลัก (สีที่วัดได้ + รายการตรวจเอง) ยังอยู่
        expect(find.byKey(const Key('meatResult')), findsOneWidget);
        await showCard(tester);

        expect(chicken.calls, 1);
        expect(chicken.lastInputLength, 224 * 224 * 3);
        expect(beef.calls, 0, reason: 'รันเฉพาะโมเดลที่เลือก');
        expect(
          find.text('Preliminary meat freshness estimate (experimental)'),
          findsOneWidget,
        );
        expect(
          textOf(tester, 'meatModel_fresh'),
          startsWith('Preliminary estimate'),
        );
        expect(textOf(tester, 'meatModelConfidence'), 'Confidence 90%');
        expect(find.byKey(const Key('meatModelCaution')), findsNothing);
        expect(
          textOf(tester, 'meatModelNote'),
          contains('cannot confirm that the food is safe'),
        );
        expect(
          tester
              .widget<SegmentedButton<MeatModelKind>>(
                find.byKey(const Key('meatModelKindSwitch')),
              )
              .selected,
          {MeatModelKind.chickenPork},
        );
        expect(semanticsOf(tester), contains('Chicken/Pork'));
        expect(semanticsOf(tester), contains('Confidence 90%'));
      },
    );

    testWidgets(
      'เนื้อวัวเน่า = สไตล์คำเตือน มีป้ายควรระวังพร้อมไอคอน (ภาษาไทย)',
      (tester) async {
        await openMeat(
          tester,
          beef: FakeMeatModel([0.05, 0.9, 0.05]),
          language: 'th',
        );
        await showCard(tester);
        expect(
          textOf(tester, 'meatModel_spoiled'),
          'ประเมินเบื้องต้น: อาจเน่าแล้ว',
        );
        expect(find.byKey(const Key('meatModelCaution')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('meatModelOpinion')),
            matching: find.byIcon(Icons.report_outlined),
          ),
          findsOneWidget,
        );
        expect(semanticsOf(tester), contains('ควรระวัง'));
        expect(
          textOf(tester, 'meatModelNote'),
          contains('ไม่สามารถยืนยันได้ว่าอาหารปลอดภัย'),
        );
      },
    );

    testWidgets('ไม่พบเนื้อ = แสดงว่าไม่แน่ใจ ไม่ใช่ผล', (tester) async {
      await openMeat(tester, beef: FakeMeatModel([0.02, 0.03, 0.95]));
      await showCard(tester);
      expect(find.byKey(const Key('meatModel_uncertain')), findsOneWidget);
      expect(textOf(tester, 'meatModel_uncertain'), startsWith('Uncertain'));
      expect(find.byKey(const Key('meatModelConfidence')), findsNothing);
      expect(find.byKey(const Key('meatModelCaution')), findsNothing);
    });

    testWidgets('ความมั่นใจต่ำกว่าเกณฑ์ = คำเตือนความมั่นใจต่ำ ไม่ฟันธง', (
      tester,
    ) async {
      await openMeat(
        tester,
        language: 'th',
        kind: 'chickenPork',
        chickenPork: FakeMeatModel([0.55, 0.25, 0.1, 0.1]),
      );
      await showCard(tester);
      expect(
        textOf(tester, 'meatModel_lowConfidence'),
        'ไม่แน่ใจ: ความมั่นใจสูงสุด 55% ต่ำกว่าเกณฑ์ 70% จึงไม่ฟันธง',
      );
      expect(find.byKey(const Key('meatModelLowConfidence')), findsOneWidget);
      expect(find.byKey(const Key('meatModelConfidence')), findsNothing);
    });

    testWidgets('สลับเป็น ไก่/หมู = รันโมเดลไก่/หมู และจำตัวเลือกไว้', (
      tester,
    ) async {
      final beef = FakeMeatModel([0.9, 0.05, 0.05]);
      final chicken = FakeMeatModel([0.05, 0.85, 0.05, 0.05]);
      final h = await openMeat(tester, beef: beef, chickenPork: chicken);
      await showCard(tester);
      expect(chicken.calls, 0);

      await tester.ensureVisible(find.byKey(const Key('meatModelKindSwitch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('meatModelKind_chickenPork')));
      await tester.pumpAndSettle();
      expect(chicken.calls, 1);
      expect(beef.calls, 1);
      expect(
        find.byKey(const Key('meatModel_startingToSpoil')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('meatModelCaution')), findsOneWidget);
      expect(
        h.container.read(settingsProvider).meatModelKind,
        MeatModelKind.chickenPork,
      );
      final reopened = await makeSettingsStore(reset: false);
      expect(reopened.load().meatModelKind, MeatModelKind.chickenPork);

      // สลับกลับ: ใช้โมเดลเนื้อวัวอีกครั้ง
      await tester.tap(find.byKey(const Key('meatModelKind_beef')));
      await tester.pumpAndSettle();
      expect(beef.calls, 2);
      expect(find.byKey(const Key('meatModel_fresh')), findsOneWidget);
    });

    testWidgets('แตะจุดใหม่ = รันโมเดลใหม่ และบันทึกผลโมเดลลงประวัติ', (
      tester,
    ) async {
      final beef = FakeMeatModel([0.05, 0.9, 0.05]);
      final h = await openMeat(tester, beef: beef);
      expect(beef.calls, 1);
      final rect = tester.getRect(find.byKey(const Key('foodTapArea')));
      await tester.tapAt(rect.center + const Offset(-20, -20));
      await tester.pumpAndSettle();
      expect(beef.calls, 2);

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
      final rows = await tester.runAsync(
        () => h.db.select(h.db.foodAnalysis).get(),
      );
      expect(rows!.single.explanation, contains('"meat_model"'));
      expect(rows.single.explanation, contains('"verdict":"spoiled"'));
      expect(rows.single.explanation, contains('"model":"beef"'));
    });

    testWidgets('โหลดโมเดลไม่ได้ = บอกว่าใช้ไม่ได้ ผลเดิมยังทำงาน', (
      tester,
    ) async {
      await openMeat(tester);
      expect(find.byKey(const Key('meatResult')), findsOneWidget);
      await showCard(tester);
      expect(find.byKey(const Key('meatModel_none')), findsOneWidget);
      expect(
        find.textContaining("The AI model can't run on this device"),
        findsOneWidget,
      );
    });

    testWidgets('ปิดในตั้งค่า = ไม่แสดงการ์ด และไม่รันโมเดล', (tester) async {
      final beef = FakeMeatModel([0.9, 0.05, 0.05]);
      await openMeat(
        tester,
        beef: beef,
        prefs: const {'settings.meatFreshnessModel': false},
      );
      expect(find.byKey(const Key('meatResult')), findsOneWidget);
      expect(find.byKey(const Key('meatModelOpinion')), findsNothing);
      expect(beef.calls, 0);
    });

    testWidgets('หน้าผลไม้ (มะม่วง) ไม่แสดงการ์ดเนื้อสัตว์', (tester) async {
      final beef = FakeMeatModel([0.9, 0.05, 0.05]);
      await openMeat(tester, food: 'mango', beef: beef);
      expect(find.byKey(const Key('ripenessResult')), findsOneWidget);
      expect(find.byKey(const Key('meatModelOpinion')), findsNothing);
      expect(beef.calls, 0);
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
    test('ค่าเริ่มต้นเปิด เลือกเนื้อไก่/หมู และบันทึก/อ่านกลับได้', () async {
      expect(const AppSettings().meatFreshnessModel, isTrue);
      expect(const AppSettings().meatModelKind, MeatModelKind.chickenPork);
      final store = await makeSettingsStore();
      await store.save(
        const AppSettings(
          meatFreshnessModel: false,
          meatModelKind: MeatModelKind.beef,
        ),
      );
      final reopened = await makeSettingsStore(reset: false)
          .then((s) => s.load());
      expect(reopened.meatFreshnessModel, isFalse);
      expect(reopened.meatModelKind, MeatModelKind.beef);
    });

    test('ค่าที่บันทึกผิดรูปแบบ = กลับเป็นเนื้อไก่/หมู', () async {
      final store = await makeSettingsStore(
        initial: {'settings.meatModelKind': 'lamb'},
      );
      expect(store.load().meatModelKind, MeatModelKind.chickenPork);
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
