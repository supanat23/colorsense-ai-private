import 'dart:typed_data';

import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'capture_test.dart' show skinImage;
import 'helpers.dart';

const _green = [120, 170, 60];
const _yellow = [235, 205, 50];

Uint8List Function() _skin(List<(List<int>, double)> parts) =>
    () => img.encodePng(skinImage(parts));

/// เปิดหน้าผลไม้ เลือกภาพจากแกลเลอรี แล้วเลื่อนไปที่การ์ดโมเดลมะม่วง (ถ้ามี)
Future<Harness> openFood(
  WidgetTester tester, {
  String food = 'mango',
  FakeMangoModel? model,
  String language = 'en',
  List<(List<int>, double)> parts = const [(_yellow, 1)],
  Map<String, Object> prefs = const {},
}) async {
  final h = await openCapture(
    tester,
    path: '/food/$food',
    mangoModel: model,
    language: language,
    autoSpeak: false,
    galleryImage: _skin(parts),
    prefs: prefs,
  );
  await tester.tap(find.byKey(const Key('galleryButton')));
  await tester.pumpAndSettle();
  return h;
}

Future<void> showCard(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const Key('mangoModelOpinion')),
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

void main() {
  group('การ์ดประเมินความสุกมะม่วง (ทดลอง)', () {
    testWidgets(
      'สุกกำลังดี + สีบอกสุก = ตรงกัน มีความมั่นใจ คำอธิบาย และคำเตือน',
      (tester) async {
        final model = FakeMangoModel([0.02, 0.03, 0.9, 0.03, 0.01, 0.01]);
        await openFood(tester, model: model);
        // ผลหลักจากกฎสีเดิมยังอยู่
        expect(textOf(tester, 'ripenessStage'), 'Ripe');
        await showCard(tester);

        expect(model.calls, 1);
        expect(model.lastInputLength, 224 * 224 * 3);
        expect(
          find.text('Mango ripeness estimate (experimental)'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('mangoModel_ripe')), findsOneWidget);
        expect(
          textOf(tester, 'mangoModel_ripe'),
          'The model thinks it is ripe',
        );
        expect(textOf(tester, 'mangoModelConfidence'), 'Confidence 90%');
        expect(find.byKey(const Key('mangoModelHelp')), findsOneWidget);
        expect(find.byKey(const Key('mangoModelAgree')), findsOneWidget);
        expect(
          textOf(tester, 'mangoModelNote'),
          contains('Never rely on the rotten result alone'),
        );
        // ข้อความไม่ใช้สีอย่างเดียว: มีไอคอนกำกับ
        expect(
          find.descendant(
            of: find.byKey(const Key('mangoModelOpinion')),
            matching: find.byIcon(Icons.check_circle_outline),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets('ไม่พบมะม่วง = บอกว่าไม่พบ ไม่เทียบกับผลสี (ภาษาไทย)', (
      tester,
    ) async {
      await openFood(
        tester,
        model: FakeMangoModel([0.01, 0.01, 0.01, 0.01, 0.01, 0.95]),
        language: 'th',
      );
      await showCard(tester);
      expect(textOf(tester, 'mangoModel_noMango'), 'โมเดลไม่พบมะม่วงในภาพ');
      expect(find.text('ประเมินความสุกมะม่วง (ทดลอง)'), findsOneWidget);
      expect(find.byKey(const Key('mangoModelAgree')), findsNothing);
      expect(find.byKey(const Key('mangoModelDisagree')), findsNothing);
      expect(
        textOf(tester, 'mangoModelNote'),
        contains('ไม่ควรใช้ตัดสินความปลอดภัยของอาหารเพียงอย่างเดียว'),
      );
    });

    testWidgets('ต่ำกว่าเกณฑ์ = ไม่แน่ใจ ไม่ฟันธง ไม่แสดงความมั่นใจ', (
      tester,
    ) async {
      await openFood(
        tester,
        model: FakeMangoModel([0.1, 0.1, 0.5, 0.2, 0.05, 0.05]),
        language: 'th',
      );
      await showCard(tester);
      expect(
        textOf(tester, 'mangoModel_unsure'),
        'โมเดลไม่แน่ใจ จึงไม่ฟันธง (ความมั่นใจสูงสุด 50% ต่ำกว่าเกณฑ์ 70%)',
      );
      expect(find.byKey(const Key('mangoModelConfidence')), findsNothing);
      expect(find.byKey(const Key('mangoModelAgree')), findsNothing);
    });

    testWidgets('เน่าแล้ว + สีบอกยังไม่สุก = ไม่ตรงกัน และแนะนำให้ตรวจเอง', (
      tester,
    ) async {
      await openFood(
        tester,
        model: FakeMangoModel([0.01, 0.01, 0.01, 0.02, 0.94, 0.01]),
        parts: const [(_green, 1)],
      );
      expect(textOf(tester, 'ripenessStage'), 'Unripe');
      await showCard(tester);
      expect(find.byKey(const Key('mangoModel_rotten')), findsOneWidget);
      expect(
        textOf(tester, 'mangoModelHelp'),
        contains('Check the smell, bruises, mold'),
      );
      expect(find.byKey(const Key('mangoModelDisagree')), findsOneWidget);
    });

    testWidgets('แตะจุดใหม่ = รันโมเดลใหม่ และบันทึกผลโมเดลลงประวัติ', (
      tester,
    ) async {
      final model = FakeMangoModel([0.9, 0.02, 0.02, 0.02, 0.02, 0.02]);
      final h = await openFood(tester, model: model);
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
      expect(rows!.single.explanation, contains('"mango_model"'));
      expect(rows.single.explanation, contains('"verdict":"unripe"'));
    });

    testWidgets('โหลดโมเดลไม่ได้ = บอกว่าใช้ไม่ได้ ผลสีเดิมยังทำงาน', (
      tester,
    ) async {
      await openFood(tester);
      expect(textOf(tester, 'ripenessStage'), 'Ripe');
      await showCard(tester);
      expect(find.byKey(const Key('mangoModel_none')), findsOneWidget);
      expect(
        find.textContaining("The AI model can't run on this device"),
        findsOneWidget,
      );
    });

    testWidgets('ปิดในตั้งค่า = ไม่แสดงการ์ด และไม่รันโมเดล', (tester) async {
      final model = FakeMangoModel([0.02, 0.03, 0.9, 0.03, 0.01, 0.01]);
      await openFood(
        tester,
        model: model,
        prefs: const {'settings.mangoRipenessModel': false},
      );
      expect(textOf(tester, 'ripenessStage'), 'Ripe');
      expect(find.byKey(const Key('mangoModelOpinion')), findsNothing);
      expect(model.calls, 0);
    });

    testWidgets('ผลไม้อื่น (กล้วย) ไม่แสดงการ์ดมะม่วง', (tester) async {
      final model = FakeMangoModel([0.02, 0.03, 0.9, 0.03, 0.01, 0.01]);
      await openFood(tester, food: 'banana', model: model);
      expect(find.byKey(const Key('ripenessResult')), findsOneWidget);
      expect(find.byKey(const Key('mangoModelOpinion')), findsNothing);
      expect(model.calls, 0);
    });
  });

  group('ตั้งค่า: ฟีเจอร์ทดลอง ประเมินความสุกมะม่วง', () {
    test('ค่าเริ่มต้นเปิด และบันทึก/อ่านกลับได้', () async {
      expect(const AppSettings().mangoRipenessModel, isTrue);
      final store = await makeSettingsStore();
      await store.save(const AppSettings(mangoRipenessModel: false));
      final reopened = await makeSettingsStore(reset: false);
      expect(reopened.load().mangoRipenessModel, isFalse);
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

      final sw = find.byKey(const Key('mangoRipenessModelSwitch'));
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
      expect(find.text('AI mango ripeness estimate'), findsOneWidget);
      expect(find.byKey(const Key('mangoRipenessModelBadge')), findsOneWidget);
      expect(tester.widget<SwitchListTile>(sw).value, isTrue);
      await tester.tap(sw);
      await tester.pumpAndSettle();
      expect(c.read(settingsProvider).mangoRipenessModel, isFalse);
    });
  });
}
