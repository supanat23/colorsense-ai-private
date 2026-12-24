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

const _yellow = [235, 205, 50];

/// โมเดลกล้วยปลอม คืนความน่าจะเป็นที่กำหนด
/// (ตามลำดับ เขียวดิบ เหลืองสุก เหลือง-น้ำตาลสุกงอม น้ำตาลเข้ม-ดำเน่า ไม่พบกล้วย)
class FakeBananaModel implements TmClassifier {
  FakeBananaModel(this.probabilities);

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

Future<Harness> openBanana(
  WidgetTester tester, {
  String food = 'banana',
  FakeBananaModel? model,
  String language = 'en',
  bool autoSpeak = false,
  FakeTts? tts,
  Map<String, Object> prefs = const {},
}) async {
  final h = await openCapture(
    tester,
    path: '/food/$food',
    bananaModel: model,
    language: language,
    autoSpeak: autoSpeak,
    tts: tts,
    galleryImage: () => img.encodePng(skinImage(const [(_yellow, 1)])),
    prefs: prefs,
  );
  await tester.tap(find.byKey(const Key('galleryButton')));
  await tester.pumpAndSettle();
  return h;
}

String semanticsOf(WidgetTester tester) =>
    tester.getSemantics(find.byKey(const Key('bananaModelResult'))).label;

void main() {
  group('ผลหลักหน้ากล้วยจากโมเดล AI (ทดลอง)', () {
    testWidgets('สุก = ผลหลักจากโมเดล แทนผลจากกฎสี', (tester) async {
      final model = FakeBananaModel([0.02, 0.9, 0.03, 0.03, 0.02]);
      await openBanana(tester, model: model);

      expect(model.calls, 1);
      expect(model.lastInputLength, 224 * 224 * 3);
      expect(find.byKey(const Key('ripenessResult')), findsNothing);
      expect(find.byKey(const Key('bananaModelResult')), findsOneWidget);
      expect(
        find.text('Preliminary banana ripeness estimate (experimental)'),
        findsOneWidget,
      );
      expect(
        textOf(tester, 'bananaModel_ripe'),
        'Preliminary estimate: yellow banana, ripe',
      );
      expect(textOf(tester, 'bananaModelConfidence'), 'Confidence 90%');
      expect(find.byKey(const Key('stage_ripe_on')), findsOneWidget);
      expect(find.byKey(const Key('bananaModelCaution')), findsNothing);
      expect(
        textOf(tester, 'bananaModelNote'),
        contains('cannot confirm that the food is safe'),
      );
      expect(semanticsOf(tester), contains('Confidence 90%'));
      expect(semanticsOf(tester), contains('yellow banana, ripe'));
    });

    testWidgets('ไม่พบกล้วย = ไม่แน่ใจ ไม่ใช่ผล (ภาษาไทย)', (tester) async {
      await openBanana(
        tester,
        language: 'th',
        model: FakeBananaModel([0.01, 0.01, 0.01, 0.02, 0.95]),
      );
      expect(
        textOf(tester, 'bananaModel_uncertain'),
        'ไม่แน่ใจ: ไม่เห็นกล้วยชัดเจนในภาพ',
      );
      expect(find.byKey(const Key('bananaModelConfidence')), findsNothing);
      expect(find.byKey(const Key('bananaModelCaution')), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && '${w.key}'.contains('_on'),
        ),
        findsNothing,
      );
      expect(
        textOf(tester, 'bananaModelNote'),
        contains('ไม่สามารถยืนยันได้ว่าอาหารปลอดภัย'),
      );
    });

    testWidgets('ต่ำกว่าเกณฑ์ 70% = คำเตือนความมั่นใจต่ำ ไม่ฟันธง', (
      tester,
    ) async {
      await openBanana(
        tester,
        language: 'th',
        model: FakeBananaModel([0.1, 0.5, 0.2, 0.1, 0.1]),
      );
      expect(
        textOf(tester, 'bananaModel_lowConfidence'),
        'ไม่แน่ใจ: ความมั่นใจสูงสุด 50% ต่ำกว่าเกณฑ์ 70% จึงไม่ฟันธง',
      );
      expect(find.byKey(const Key('bananaModelLowConfidence')), findsOneWidget);
      expect(find.byKey(const Key('bananaModelConfidence')), findsNothing);
    });

    testWidgets('เน่า = สไตล์คำเตือน ป้ายควรระวังพร้อมไอคอน', (tester) async {
      await openBanana(
        tester,
        model: FakeBananaModel([0.01, 0.01, 0.03, 0.94, 0.01]),
      );
      expect(find.byKey(const Key('bananaModel_rotten')), findsOneWidget);
      expect(find.byKey(const Key('bananaModelCaution')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('bananaModelResult')),
          matching: find.byIcon(Icons.report_outlined),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('stage_overripe_on')), findsOneWidget);
      expect(semanticsOf(tester), contains('Caution'));
    });

    testWidgets('อ่านออกเสียงผลจากโมเดลครั้งเดียว ไม่อ่านผลกฎสี', (
      tester,
    ) async {
      final tts = FakeTts();
      await openBanana(
        tester,
        autoSpeak: true,
        tts: tts,
        model: FakeBananaModel([0.9, 0.04, 0.03, 0.02, 0.01]),
      );
      expect(tts.spoken, hasLength(1));
      expect(
        tts.spoken.single.text,
        startsWith('Banana Preliminary estimate: green banana, unripe'),
      );
    });

    testWidgets('แตะจุดใหม่ = รันโมเดลใหม่ และบันทึกผลโมเดลลงประวัติ', (
      tester,
    ) async {
      final model = FakeBananaModel([0.02, 0.9, 0.03, 0.03, 0.02]);
      final h = await openBanana(tester, model: model);
      expect(model.calls, 1);
      final rect = tester.getRect(find.byKey(const Key('foodTapArea')));
      await tester.tapAt(rect.center + const Offset(-20, -20));
      await tester.pumpAndSettle();
      expect(model.calls, 2);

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
      expect(rows!.single.stage, 'ripe');
      expect(rows.single.confidence, closeTo(0.9, 1e-6));
      expect(rows.single.explanation, contains('"banana_model"'));
      expect(rows.single.explanation, contains('"verdict":"ripe"'));
    });

    testWidgets('โหลดโมเดลไม่ได้ = ใช้ผลจากกฎสีแทน และบอกเหตุผล', (
      tester,
    ) async {
      await openBanana(tester);
      expect(find.byKey(const Key('ripenessResult')), findsOneWidget);
      expect(find.byKey(const Key('bananaModelResult')), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const Key('bananaModelUnavailable')),
        120,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('foodResultList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(
        find.byKey(const Key('bananaModelUnavailable'), skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('ปิดในตั้งค่า = ใช้ผลจากกฎสีเดิม และไม่รันโมเดล', (
      tester,
    ) async {
      final model = FakeBananaModel([0.02, 0.9, 0.03, 0.03, 0.02]);
      await openBanana(
        tester,
        model: model,
        prefs: const {'settings.bananaRipenessModel': false},
      );
      expect(find.byKey(const Key('ripenessResult')), findsOneWidget);
      expect(find.byKey(const Key('bananaModelResult')), findsNothing);
      expect(
        find.byKey(const Key('bananaModelUnavailable'), skipOffstage: false),
        findsNothing,
      );
      expect(model.calls, 0);
    });

    testWidgets('ผลไม้อื่น (มะม่วง) ไม่ใช้โมเดลกล้วย', (tester) async {
      final model = FakeBananaModel([0.02, 0.9, 0.03, 0.03, 0.02]);
      await openBanana(tester, food: 'mango', model: model);
      expect(find.byKey(const Key('ripenessResult')), findsOneWidget);
      expect(find.byKey(const Key('bananaModelResult')), findsNothing);
      expect(model.calls, 0);
    });
  });

  group('ข้อความ', () {
    for (final lang in ['th', 'en']) {
      test('ผลของโมเดล ($lang) ไม่บอกว่าปลอดภัยหรือกินได้', () {
        final l = lookupAppLocalizations(Locale(lang));
        final texts = [
          l.bananaModelUnripe,
          l.bananaModelRipe,
          l.bananaModelOverripe,
          l.bananaModelRotten,
          l.bananaModelUncertain,
          l.bananaModelLowConfidence(50, 70),
          l.bananaModelUnripeHelp,
          l.bananaModelRipeHelp,
          l.bananaModelOverripeHelp,
          l.bananaModelRottenHelp,
          l.bananaModelUncertainHelp,
          l.bananaModelLowConfidenceHelp,
        ];
        for (final v in texts) {
          expect(v.toLowerCase(), isNot(contains('safe')), reason: v);
          expect(v.toLowerCase(), isNot(contains('edible')), reason: v);
          expect(v, isNot(contains('ปลอดภัย')), reason: v);
          expect(v, isNot(contains('กินได้')), reason: v);
          // สะกด "น้ำ" แบบปกติ ไม่ใช่ "นํ้า" แบบใน metadata ของ TM
          expect(v, isNot(contains('นํ้า')), reason: v);
        }
        for (final v in [
          l.bananaModelUnripe,
          l.bananaModelRipe,
          l.bananaModelOverripe,
          l.bananaModelRotten,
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

  group('ตั้งค่า: ฟีเจอร์ทดลอง ประเมินความสุกกล้วย', () {
    test('ค่าเริ่มต้นเปิด และบันทึก/อ่านกลับได้', () async {
      expect(const AppSettings().bananaRipenessModel, isTrue);
      final store = await makeSettingsStore();
      await store.save(const AppSettings(bananaRipenessModel: false));
      final reopened = await makeSettingsStore(reset: false);
      expect(reopened.load().bananaRipenessModel, isFalse);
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

      final sw = find.byKey(const Key('bananaRipenessModelSwitch'));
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
      expect(find.text('AI banana ripeness estimate'), findsOneWidget);
      expect(find.byKey(const Key('bananaRipenessModelBadge')), findsOneWidget);
      expect(tester.widget<SwitchListTile>(sw).value, isTrue);
      await tester.tap(sw);
      await tester.pumpAndSettle();
      expect(c.read(settingsProvider).bananaRipenessModel, isFalse);
    });
  });
}
