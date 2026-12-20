import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';

/// เปิดหน้าจราจร เลือกภาพแถบสี (แดง | น้ำเงิน | เขียว) แล้วเลื่อนไปที่การ์ดโมเดล
Future<Harness> openTrafficResult(
  WidgetTester tester, {
  FakeTrafficModel? model,
  String language = 'en',
}) async {
  final h = await openCapture(
    tester,
    path: '/traffic',
    trafficModel: model,
    language: language,
    autoSpeak: false,
  );
  await tester.tap(find.byKey(const Key('galleryButton')));
  await tester.pumpAndSettle();
  return h;
}

Future<void> showCard(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const Key('trafficModelOpinion')),
    120,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('trafficResultList')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Future<void> tapRedStripe(WidgetTester tester) async {
  final rect = tester.getRect(find.byKey(const Key('trafficTapArea')));
  await tester.tapAt(Offset(rect.left + rect.width * 0.15, rect.center.dy));
  await tester.pumpAndSettle();
}

Finder inCard(Finder f) => find.descendant(
  of: find.byKey(const Key('trafficModelOpinion')),
  matching: f,
);

void main() {
  group('ความเห็นเสริมจากโมเดล AI บนหน้าผลจราจร', () {
    testWidgets('โมเดลเห็นไฟแดง + สีวิเคราะห์ได้แดง = ตรงกัน มี ColorSym', (
      tester,
    ) async {
      final model = FakeTrafficModel([0.02, 0.95, 0.02, 0.01]);
      await openTrafficResult(tester, model: model);
      await tapRedStripe(tester);
      // ผลหลักยังมาจากการวิเคราะห์สีเดิม
      expect(textOf(tester, 'trafficAction'), 'STOP');
      await showCard(tester);

      expect(model.calls, greaterThan(0));
      expect(model.lastInputLength, 224 * 224 * 3);
      expect(find.byKey(const Key('trafficModel_red')), findsOneWidget);
      expect(find.text('The model sees a red light'), findsOneWidget);
      expect(find.byKey(const Key('trafficModelAgree')), findsOneWidget);
      expect(inCard(find.byType(ColorSymSymbol)), findsOneWidget);
      expect(textOf(tester, 'trafficModelConfidence'), 'Confidence 95%');
    });

    testWidgets('ไม่พบไฟจราจรชนะ = แสดงว่าไม่พบไฟ และเตือนเมื่อไม่ตรงกับสี', (
      tester,
    ) async {
      final model = FakeTrafficModel([0.01, 0.01, 0.01, 0.97]);
      await openTrafficResult(tester, model: model);
      await showCard(tester);
      // กลางภาพเป็นสีน้ำเงิน: สีไม่แน่ใจ โมเดลไม่พบไฟ จึงไม่มีอะไรให้เทียบ
      expect(find.byKey(const Key('trafficModel_noLight')), findsOneWidget);
      expect(inCard(find.byType(ColorSymSymbol)), findsNothing);
      expect(find.byKey(const Key('trafficModelAgree')), findsNothing);
      expect(find.byKey(const Key('trafficModelDisagree')), findsNothing);

      await tapRedStripe(tester);
      await showCard(tester);
      expect(find.byKey(const Key('trafficModel_noLight')), findsOneWidget);
      expect(find.byKey(const Key('trafficModelDisagree')), findsOneWidget);
    });

    testWidgets('ต่ำกว่าเกณฑ์ = ไม่แน่ใจ ไม่ฟันธงสี (ภาษาไทย)', (tester) async {
      final model = FakeTrafficModel([0.3, 0.5, 0.1, 0.1]);
      await openTrafficResult(tester, model: model, language: 'th');
      await tapRedStripe(tester);
      await showCard(tester);
      expect(find.byKey(const Key('trafficModel_unsure')), findsOneWidget);
      expect(
        textOf(tester, 'trafficModel_unsure'),
        'โมเดลไม่แน่ใจ จึงไม่ฟันธง (ความมั่นใจสูงสุด 50% ต่ำกว่าเกณฑ์ 80%)',
      );
      expect(inCard(find.byType(ColorSymSymbol)), findsNothing);
      expect(find.byKey(const Key('trafficModelConfidence')), findsNothing);
      expect(find.byKey(const Key('trafficModelAgree')), findsNothing);
      expect(find.byKey(const Key('trafficModelDisagree')), findsNothing);
    });

    testWidgets('เลือกจุดใหม่ = รันโมเดลใหม่ตามจุดนั้น', (tester) async {
      final model = FakeTrafficModel([0.02, 0.95, 0.02, 0.01]);
      await openTrafficResult(tester, model: model);
      final first = model.calls;
      expect(first, 1);
      model.probabilities = [0.95, 0.02, 0.02, 0.01];
      await tapRedStripe(tester);
      await showCard(tester);
      expect(model.calls, first + 1);
      expect(find.byKey(const Key('trafficModel_green')), findsOneWidget);
      // สีวิเคราะห์ได้แดง โมเดลบอกเขียว = ไม่ตรงกัน
      expect(find.byKey(const Key('trafficModelDisagree')), findsOneWidget);
    });

    testWidgets('โหลดโมเดลไม่ได้ = บอกว่าใช้ไม่ได้ ผลสีเดิมยังทำงาน', (
      tester,
    ) async {
      await openTrafficResult(tester);
      await tapRedStripe(tester);
      expect(textOf(tester, 'trafficAction'), 'STOP');
      await showCard(tester);
      expect(find.byKey(const Key('trafficModel_none')), findsOneWidget);
      expect(
        find.textContaining("The AI model can't run on this device"),
        findsOneWidget,
      );
    });

    testWidgets('โหมดขอบทางเท้าไม่แสดงการ์ดโมเดล', (tester) async {
      await openTrafficResult(
        tester,
        model: FakeTrafficModel([0.02, 0.95, 0.02, 0.01]),
      );
      await tester.tap(find.byKey(const Key('trafficModeCurb')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trafficModelOpinion')), findsNothing);
    });
  });
}
