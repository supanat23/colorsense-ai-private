// บัคที่เคยเจอ (ข้อ 4-11): รูปขาวดำ ไฟล์ที่เปิดไม่ได้ ประวัติอาหาร ลบข้อมูล
// ปิดอ่านออกเสียง กล้องแนวนอน และ path รูปหลังอัปเดตแอปบน iOS
import 'dart:io';
import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:colorsense_ai/core/device/camera_service.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/data_wipe_service.dart';
import 'package:colorsense_ai/features/food/presentation/food_result_view.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:colorsense_ai/features/smart_analysis/application/last_result.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'helpers.dart' hide FakeTts;
import 'history_test.dart' show analyzeRgb, settle;
import 'live_frames.dart';

Finder byKey(String k) => find.byKey(Key(k));

void main() {
  group('รูปขาวดำ', () {
    for (final (name, channels, format) in [
      ('8 บิต', 1, img.Format.uint8),
      ('8 บิต + alpha', 2, img.Format.uint8),
      ('16 บิต', 1, img.Format.uint16),
      ('16 บิต + alpha', 2, img.Format.uint16),
      ('4 บิต', 1, img.Format.uint4),
      ('1 บิต', 1, img.Format.uint1),
    ]) {
      test('PNG $name อ่านเป็นสีเทาค่าเดิม', () {
        final image = img.Image(
          width: 30,
          height: 30,
          numChannels: channels,
          format: format,
        );
        final max = image.maxChannelValue;
        final v = format == img.Format.uint1 ? 1 : (max * 0.6).round();
        for (final p in image) {
          p.r = v;
          if (channels == 2) p.setRgba(v, v, v, max);
        }
        final decoded = decodeOriented(img.encodePng(image))!;
        final want = (v / max * 255).round();
        expect(samplePatchAt(decoded, 0.5, 0.5), RgbSample(want, want, want));
        expect(sampleDominantAt(decoded, 0.5, 0.5).r, want);
        expect(sampleDominantAt(decoded, 0.5, 0.5).b, want);
      });
    }

    test('PNG แบบ palette สียังตรง', () {
      final image = img.Image(
        width: 30,
        height: 30,
        numChannels: 1,
        palette: img.PaletteUint8(256, 3)..setRgb(5, 200, 40, 90),
      );
      for (final p in image) {
        p.index = 5;
      }
      final decoded = decodeOriented(img.encodePng(image))!;
      expect(samplePatchAt(decoded, 0.5, 0.5), const RgbSample(200, 40, 90));
    });
  });

  group('เลือกไฟล์ที่เปิดเป็นภาพไม่ได้', () {
    Uint8List broken() => Uint8List.fromList(List.filled(64, 7));

    testWidgets('จากหน้ากล้อง: บอกว่าเปิดไม่ได้', (tester) async {
      await openCapture(tester, galleryImage: broken);
      await tester.tap(byKey('galleryButton'));
      await tester.pumpAndSettle();
      expect(byKey('photoDecodeError'), findsOneWidget);
      expect(byKey('fakePreview'), findsOneWidget);
    });

    testWidgets('จากหน้าผล: บอกว่าเปิดไม่ได้ และผลเดิมยังอยู่', (tester) async {
      var n = 0;
      await openCapture(
        tester,
        galleryImage: () => n++ == 0 ? stripesPng() : broken(),
      );
      await tester.tap(byKey('galleryButton'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('pickAnotherButton'));
      await tester.pumpAndSettle();
      expect(byKey('photoDecodeError'), findsOneWidget);
      expect(byKey('pickAnotherButton'), findsOneWidget);
    });

    testWidgets('หน้าขอสิทธิ์กล้อง: บอกในหน้าครั้งเดียว ไม่ซ้ำ', (
      tester,
    ) async {
      await openCapture(
        tester,
        permission: CameraPermission.denied,
        galleryImage: broken,
      );
      await tester.tap(byKey('galleryFallbackButton'));
      await tester.pumpAndSettle();
      expect(
        find.text('This file could not be opened as a photo.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('ปิดอ่านออกเสียงอัตโนมัติ: ออกจากหน้าผลแล้วไม่ error', (
    tester,
  ) async {
    final h = await openCapture(tester, autoSpeak: false);
    await tester.tap(byKey('galleryButton'));
    await tester.pumpAndSettle();
    h.container.read(appRouterProvider).pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ลบข้อมูลทั้งหมด: ไม่เหลือสีล่าสุดให้อ่าน', (tester) async {
    await tester.runAsync(() async {
      final c = await makeContainer(database: await makeTestDatabase());
      addTearDown(c.dispose);
      c.read(lastAnalysisProvider.notifier).set(analyzeRgb(200, 30, 30));
      expect(c.read(lastAnalysisProvider), isNotNull);
      await c.read(dataWipeServiceProvider).wipeEverything();
      expect(c.read(lastAnalysisProvider), isNull);
    });
  });

  testWidgets('ประวัติอาหารบอกผล ไม่ใช่แค่ชื่อสี', (tester) async {
    late AnalysisHistoryRepository repo;
    final h = await openCapture(tester, language: 'th');
    repo = h.container.read(analysisHistoryRepositoryProvider);
    await tester.runAsync(
      () => repo.saveFoodAnalysis(
        h.container
            .read(foodPipelineProvider)
            .analyze(
              img.Image(width: 20, height: 20)
                ..clear(img.ColorRgb8(235, 205, 50)),
              0.5,
              0.5,
            ),
        foodType: 'banana',
        stage: 'ripe',
        confidence: 0.9,
        explanation: '{}',
        summaryTh: 'กล้วย: สุก',
        summaryEn: 'Banana: Ripe',
        saveImage: false,
      ),
    );
    h.container.read(appRouterProvider).push('/history');
    await settle(tester, rounds: 20);
    expect(find.text('กล้วย: สุก'), findsOneWidget);
    expect(find.textContaining('เหลือง'), findsWidgets);
  });

  test(
    'รูปในประวัติ: โฟลเดอร์แอปย้ายที่ (อัปเดตแอปบน iOS) ยังเปิดและลบได้',
    () async {
      final root = Directory.systemTemp.createTempSync('colorsense_move_');
      addTearDown(() => root.deleteSync(recursive: true));
      var dir = Directory('${root.path}/old/history_images');
      final repo = AnalysisHistoryRepository(
        await makeTestDatabase(),
        HistoryImageStore(() async => dir),
      );
      final id = await repo.saveColorAnalysis(
        analyzeRgb(200, 30, 30),
        saveImage: true,
        imageBytes: img.encodePng(img.Image(width: 4, height: 4)),
      );
      Directory('${root.path}/old').renameSync('${root.path}/new');
      dir = Directory('${root.path}/new/history_images');

      final file = File((await repo.search()).single.imagePath!);
      expect(file.existsSync(), isTrue);
      expect((await repo.watch().first).single.imagePath, file.path);
      await repo.delete(id);
      expect(file.existsSync(), isFalse);
    },
  );

  group('กล้องแนวนอน', () {
    setUpAll(loadAppFonts);
    const up = DeviceOrientation.portraitUp;
    const left = DeviceOrientation.landscapeLeft;
    const right = DeviceOrientation.landscapeRight;
    const down = DeviceOrientation.portraitDown;

    test('สัดส่วนภาพสดตามทิศที่ถือ', () {
      expect(previewAspectFor(16 / 9, up), closeTo(9 / 16, 1e-9));
      expect(previewAspectFor(16 / 9, left), closeTo(16 / 9, 1e-9));
      expect(previewAspectFor(16 / 9, right), closeTo(16 / 9, 1e-9));
    });

    int rot(TargetPlatform p, int sensor, DeviceOrientation o) =>
        liveFrameRotation(
          platform: p,
          sensorOrientation: sensor,
          orientation: o,
        );

    test('มุมหมุนเฟรม', () {
      const android = TargetPlatform.android;
      expect(
        [
          for (final o in [up, left, down, right]) rot(android, 90, o),
        ],
        [90, 0, 270, 180],
      );
      // แท็บเล็ตที่ท่าปกติเป็นแนวนอน
      expect(rot(android, 0, left), 0);
      expect(rot(android, 0, right), 180);
      // iOS หมุนเฟรมมาให้แล้ว
      expect(
        [
          for (final o in [up, left, down, right])
            rot(TargetPlatform.iOS, 90, o),
        ],
        [0, 0, 0, 0],
      );
    });

    test('จุดซ้ายบนของจอตรงกับพิกเซลเดียวกันบนเฟรม ทั้งสองทิศแนวนอน', () {
      // เฟรมดิบ: มุมซ้ายบนแดง มุมขวาล่างน้ำเงิน ที่เหลือเขียว
      (int, int, int) at(int x, int y) => x < 32 && y < 24
          ? (220, 20, 20)
          : x >= 32 && y >= 24
          ? (20, 20, 220)
          : (20, 200, 20);
      LiveFrame frame(DeviceOrientation o) =>
          bgraFrame(64, 48, at, rotation: rot(TargetPlatform.android, 90, o));
      final l = sampleLiveFrame(frame(left), fx: 0.2, fy: 0.2)!;
      expect(l.r, greaterThan(200));
      // พลิกอีกด้าน: มุมซ้ายบนของจอคือมุมขวาล่างของเซนเซอร์
      final r = sampleLiveFrame(frame(right), fx: 0.2, fy: 0.2)!;
      expect(r.b, greaterThan(200));
    });

    testWidgets('หมุนเครื่อง: ภาพสดไม่ยืด และกรอบวัดกลับมากลางจอ', (
      tester,
    ) async {
      final h = await openCapture(tester);
      double shown() {
        final s = tester.getSize(byKey('fakePreview'));
        return s.width / s.height;
      }

      expect(shown(), closeTo(3 / 4, 0.01));
      await tester.tapAt(
        tester.getCenter(byKey('cameraPreviewGesture')) - const Offset(100, 0),
      );
      await tester.pumpAndSettle();
      expect(byKey('liveTargetReset'), findsOneWidget);

      tester.view.physicalSize = const Size(2220, 1080);
      h.cameras.single.aspect.value = 4 / 3;
      await tester.pumpAndSettle();
      expect(shown(), closeTo(4 / 3, 0.01));
      expect(byKey('liveTargetReset'), findsNothing);

      // ปุ่มไม่บังเป้าเล็งกลางจอ และแตะภาพใต้ปุ่มฝั่งซ้ายได้
      final target = tester.getRect(byKey('crosshair'));
      for (final k in ['galleryButton', 'zoomBar', 'torchButton']) {
        expect(tester.getRect(byKey(k)).overlaps(target), isFalse, reason: k);
      }
      await tester.tapAt(const Offset(60, 330));
      await tester.pumpAndSettle();
      expect(tester.getCenter(byKey('crosshair')).dx, lessThan(100));
    });

    for (final path in ['/analyze', '/fashion', '/food/banana', '/traffic']) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('$path แนวนอน ตัวอักษร ×$scale ไม่ล้นจอ', (tester) async {
          final h = await openCapture(tester, path: path, fontScale: scale);
          tester.view.physicalSize = const Size(2220, 1080);
          h.cameras.single.aspect.value = 16 / 9;
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(byKey('galleryButton'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
