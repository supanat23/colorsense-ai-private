// บัคที่เคยเจอ: ผล AI ค้างจากภาพเก่า จอ error เมื่อเลือกรูปอื่น
// และกล้องเปิดซ้อน/ค้าง/โหลดไม่จบเมื่อแอปถูกสลับไปมา
import 'dart:async';
import 'dart:typed_data';

import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/features/smart_analysis/application/last_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'banana_model_view_test.dart' show FakeBananaModel;
import 'capture_harness.dart';
import 'capture_test.dart' show skinImage;

class SlowCamera extends FakeCamera {
  SlowCamera({this.openMs = 300, this.closeMs = 0});

  final int openMs;
  final int closeMs;
  bool opened = false;

  bool get holdsDevice => opened && !disposed;

  @override
  Future<bool> initialize() async {
    await Future<void>.delayed(Duration(milliseconds: openMs));
    opened = true;
    return super.initialize();
  }

  @override
  Future<void> dispose() async {
    if (closeMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: closeMs));
    }
    await super.dispose();
  }
}

class GatedPermissions extends FakePermissions {
  GatedPermissions() : super(CameraPermission.denied);

  final gate = Completer<CameraPermission>();

  @override
  Future<CameraPermission> requestCamera() async => status = await gate.future;
}

class GatedGallery extends FakeGallery {
  final gate = Completer<void>();

  @override
  Future<Uint8List?> pickImage() async {
    await gate.future;
    return super.pickImage();
  }
}

/// แกลเลอรีที่ได้ภาพสีเหลืองก่อน แล้วได้สีเขียว
Uint8List Function() twoPhotos() {
  var n = 0;
  return () => img.encodePng(
    skinImage([
      (n++ == 0 ? const [235, 205, 50] : const [30, 220, 110], 1.0),
    ]),
  );
}

void leaveApp(WidgetTester t) {
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
}

void returnToApp(WidgetTester t) {
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

Finder byKey(String k) => find.byKey(Key(k));

void main() {
  group('เลือกรูปอื่นจากหน้าผล', () {
    for (final path in [
      '/analyze',
      '/fashion',
      '/food/banana',
      '/food/mango',
      '/food/pork',
      '/traffic',
    ]) {
      testWidgets('$path: ไม่ error และผลล่าสุดเป็นของรูปใหม่', (tester) async {
        final h = await openCapture(
          tester,
          path: path,
          galleryImage: twoPhotos(),
        );
        await tester.tap(byKey('galleryButton'));
        await tester.pumpAndSettle();
        await tester.tap(byKey('pickAnotherButton'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(byKey('pickAnotherButton'), findsOneWidget);
        if (path != '/traffic') {
          expect(h.container.read(lastAnalysisProvider)!.match.hex, '#1EDC6E');
        }
      });
    }

    for (final (path, id) in [
      ('/food/banana', 'banana'),
      ('/food/mango', 'mango'),
      ('/food/pork', 'pork'),
      ('/traffic', 'traffic'),
    ]) {
      testWidgets('$path: โมเดลประเมินรูปใหม่ ไม่ค้างผลรูปเก่า', (
        tester,
      ) async {
        final traffic = FakeTrafficModel([0.01, 0.97, 0.01, 0.01]);
        final food = FakeBananaModel(
          id == 'pork'
              ? [0.9, 0.04, 0.03, 0.03]
              : [0.9, 0.02, 0.02, 0.02, 0.02, 0.02],
        );
        if (id == 'banana') food.probabilities = [0.9, 0.04, 0.02, 0.02, 0.02];
        await openCapture(
          tester,
          path: path,
          autoSpeak: false,
          galleryImage: twoPhotos(),
          trafficModel: traffic,
          bananaModel: food,
          mangoModel: food,
          chickenPorkModel: food,
        );
        int calls() => id == 'traffic' ? traffic.calls : food.calls;
        await tester.tap(byKey('galleryButton'));
        await tester.pumpAndSettle();
        expect(calls(), 1);
        food.probabilities = [
          for (final (i, _) in food.probabilities.indexed) i == 1 ? 0.96 : 0.01,
        ];
        await tester.tap(byKey('pickAnotherButton'));
        await tester.pumpAndSettle();
        expect(calls(), 2);
        if (id == 'banana') {
          expect(byKey('bananaModel_ripe'), findsOneWidget);
          expect(byKey('bananaModel_unripe'), findsNothing);
        }
      });
    }
  });

  group('กล้องกับการสลับแอป', () {
    late List<SlowCamera> cams;
    setUp(() => cams = []);
    int held() => cams.where((c) => c.holdsDevice).length;
    FakeCamera Function() factory({int closeMs = 0}) => () {
      final c = SlowCamera(closeMs: closeMs);
      cams.add(c);
      return c;
    };

    for (final resumeFirst in [true, false]) {
      testWidgets('อนุญาตกล้องครั้งแรก: เปิดตัวเดียว '
          '(${resumeFirst ? 'resumed ก่อน' : 'คำตอบก่อน'})', (tester) async {
        final perm = GatedPermissions();
        final h = await openCapture(
          tester,
          fakePermissions: perm,
          newCamera: factory(),
        );
        await tester.tap(byKey('allowCameraButton'));
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        perm.status = CameraPermission.granted;
        if (!resumeFirst) {
          perm.gate.complete(CameraPermission.granted);
          await tester.pump();
        }
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        if (resumeFirst) {
          await tester.pump();
          perm.gate.complete(CameraPermission.granted);
        }
        await settle(tester);
        expect(cams, hasLength(1));
        expect(held(), 1);
        expect(byKey('fakePreview'), findsOneWidget);

        h.container.read(appRouterProvider).pop();
        await settle(tester);
        expect(held(), 0);
      });
    }

    testWidgets('เลือกรูปจากแกลเลอรี: ไม่มีกล้องเปิดค้างหลังหน้าผล', (
      tester,
    ) async {
      final gallery = GatedGallery();
      await openCapture(tester, fakeGallery: gallery, newCamera: factory());
      await settle(tester);
      expect(held(), 1);
      await tester.tap(byKey('galleryButton'));
      await tester.pump();
      leaveApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(held(), 0);
      returnToApp(tester);
      gallery.gate.complete();
      await settle(tester);
      expect(byKey('pickAnotherButton'), findsOneWidget);
      expect(held(), 0);

      await tester.tap(byKey('retakeButton'));
      await settle(tester);
      expect(held(), 1);
      expect(byKey('fakePreview'), findsOneWidget);
    });

    testWidgets('สลับออกแล้วกลับเร็วบนเครื่องที่ปิดกล้องช้า: '
        'ภาพสดกลับมา และไม่เปิดซ้อน', (tester) async {
      final h = await openCapture(
        tester,
        newCamera: factory(closeMs: 800),
      );
      await settle(tester);
      for (var i = 0; i < 3; i++) {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        for (var k = 0; k < 4; k++) {
          await tester.pump(const Duration(milliseconds: 100));
          expect(held(), lessThanOrEqualTo(1));
        }
      }
      await settle(tester);
      expect(byKey('fakePreview'), findsOneWidget);
      expect(held(), 1);
      h.container.read(appRouterProvider).pop();
      await settle(tester);
      expect(held(), 0);
    });
  });
}
