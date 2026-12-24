// ซูม/เลื่อนภาพนิ่งเพื่อดูใกล้ ๆ และเลือกจุดได้ถูกพิกเซลขณะซูม (ZoomablePhoto)
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/core/widgets/zoomable_photo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'accessibility_test.dart' show checkGuidelines;
import 'capture_harness.dart';
import 'font_helpers.dart';

const _stripes = Size(90, 60);

Finder get _area => find.byKey(const Key('photoTapArea'));

Matrix4 matrixOf(WidgetTester tester) => tester
    .widget<InteractiveViewer>(find.byKey(const Key('photoZoomViewer')))
    .transformationController!
    .value;

double scaleOf(WidgetTester tester) => matrixOf(tester).getMaxScaleOnAxis();

/// จุดบนจอ (global) ที่สัดส่วน [fx] ของความกว้าง และ [fy] ของความสูงของพื้นที่ภาพ
Offset areaPoint(WidgetTester tester, double fx, double fy) {
  final r = tester.getRect(_area);
  return Offset(r.left + r.width * fx, r.top + r.height * fy);
}

/// ค่า RGB ที่แสดงในผล
List<int> rgbOf(WidgetTester tester) =>
    RegExp(r'\d+')
        .allMatches(rgbText(tester))
        .map((m) => int.parse(m.group(0)!))
        .toList();

Future<void> openPhoto(
  WidgetTester tester, {
  Uint8List Function()? galleryImage,
  Map<String, Object> prefs = const {},
  String path = '/analyze',
  double fontScale = 1.0,
  String themeMode = 'light',
}) async {
  await openCapture(
    tester,
    galleryImage: galleryImage,
    prefs: prefs,
    path: path,
    fontScale: fontScale,
    themeMode: themeMode,
  );
  await tester.tap(find.byKey(const Key('galleryButton')));
  await tester.pumpAndSettle();
}

Future<void> doubleTapAt(WidgetTester tester, Offset p) async {
  await tester.tapAt(p);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.tapAt(p);
  await tester.pumpAndSettle();
}

/// JPEG ตามเซนเซอร์ 160x90 (ซ้ายแดง ขวาน้ำเงิน) + EXIF orientation 6 (หมุน 90°)
/// ภาพที่เห็นจึงเป็นแนวตั้ง 90x160: บนแดง ล่างน้ำเงิน
Uint8List exifRotatedJpeg() {
  final raw = img.Image(width: 160, height: 90);
  for (var y = 0; y < 90; y++) {
    for (var x = 0; x < 160; x++) {
      if (x < 80) {
        raw.setPixelRgb(x, y, 0xCC, 0x33, 0x33);
      } else {
        raw.setPixelRgb(x, y, 0x33, 0x66, 0xCC);
      }
    }
  }
  raw.exif.imageIfd.orientation = 6;
  return img.encodeJpg(raw, quality: 100);
}

void main() {
  // ความสูงของแถบปุ่มขึ้นกับความกว้างตัวอักษร จึงใช้ฟอนต์จริงของแอป
  setUpAll(loadAppFonts);

  group('การแปลงพิกัดขณะซูม', () {
    const box = Size(300, 400);
    const image = Size(90, 60);

    test('ไม่ซูม (identity) ได้ค่าเดียวกับ tapToImageFraction', () {
      for (final p in const [Offset(150, 200), Offset(10, 160), Offset(5, 5)]) {
        expect(
          viewportToImageFraction(p, Matrix4.identity(), box, image),
          tapToImageFraction(p, box, image),
        );
      }
    });

    test('ซูม 2× ที่จุดกลาง: กลางจอยังเป็นกลางภาพ และขอบจอเป็นช่วงกลางภาพ', () {
      final m = zoomMatrixAt(
        Matrix4.identity(),
        box.center(Offset.zero),
        2,
        box,
      );
      expect(m.getMaxScaleOnAxis(), 2);
      final center = viewportToImageFraction(
        box.center(Offset.zero),
        m,
        box,
        image,
      )!;
      expect(center.dx, closeTo(0.5, 1e-9));
      expect(center.dy, closeTo(0.5, 1e-9));
      // ภาพกว้างเต็มกรอบ ขอบซ้ายของจอ = 1/4 ของภาพเมื่อซูม 2×
      final left = viewportToImageFraction(
        const Offset(0, 200),
        m,
        box,
        image,
      )!;
      expect(left.dx, closeTo(0.25, 1e-9));
    });

    test('จุดที่ซูมเข้ายังชี้ที่จุดเดิม และค่าเลื่อนไม่เลยขอบกรอบ', () {
      const focal = Offset(60, 210);
      final before = viewportToImageFraction(
        focal,
        Matrix4.identity(),
        box,
        image,
      );
      final m = zoomMatrixAt(Matrix4.identity(), focal, 3, box);
      final after = viewportToImageFraction(focal, m, box, image);
      expect(after!.dx, closeTo(before!.dx, 1e-9));
      expect(after.dy, closeTo(before.dy, 1e-9));

      // ซูมที่มุมซ้ายบนสุด: ไม่เลื่อนจนเห็นพื้นนอกกรอบ
      final corner = zoomMatrixAt(Matrix4.identity(), Offset.zero, 4, box);
      final t = corner.getTranslation();
      expect(t.x, inInclusiveRange(box.width * -3, 0));
      expect(t.y, inInclusiveRange(box.height * -3, 0));
      // ค่าซูมถูกจำกัด 1×–8×
      expect(
        zoomMatrixAt(Matrix4.identity(), focal, 20, box).getMaxScaleOnAxis(),
        kPhotoMaxZoom,
      );
      expect(
        zoomMatrixAt(Matrix4.identity(), focal, 0.2, box).getMaxScaleOnAxis(),
        kPhotoMinZoom,
      );
    });
  });

  group('หน้าเลือกจุดวัดสี (Smart Analysis)', () {
    testWidgets(
      'จุดเดียวกันบนจอ: 1× แดง, ซูมแล้วน้ำเงิน, ซูม+เลื่อนแล้วจุดใกล้กันได้เขียว',
      (tester) async {
        await openPhoto(tester);
        final area = tester.getRect(_area);
        final rect = containRect(area.size, _stripes);
        expect(rect.width, area.width, reason: 'ภาพ 90x60 กว้างเต็มกรอบ');

        // 1×: 10% ของความกว้าง = แถบซ้าย (แดง)
        await tester.tapAt(areaPoint(tester, 0.1, 0.5));
        await tester.pumpAndSettle();
        expect(rgbText(tester), 'RGB 204, 51, 51');
        expect(scaleOf(tester), 1);

        // แตะสองครั้งที่ 80% (แถบขวา) = ซูม 3× ที่จุดนั้น
        await doubleTapAt(tester, areaPoint(tester, 0.8, 0.5));
        expect(scaleOf(tester), closeTo(kPhotoDoubleTapZoom, 1e-6));
        expect(rgbText(tester), 'RGB 51, 204, 102', reason: 'แตะแรกเลือกจุด');

        await tester.pump(kDoubleTapTimeout);
        // ซูมแล้ว 10% ของจอ = (0.1W + 1.6W) / 3 ≈ 57% ของภาพ = แถบกลาง (น้ำเงิน)
        await tester.tapAt(areaPoint(tester, 0.1, 0.5));
        await tester.pumpAndSettle();
        expect(rgbText(tester), 'RGB 51, 102, 204');

        // ลากไปทางซ้ายจนสุดขอบขวาของภาพ: การลากไม่เลือกจุดใหม่
        await tester.dragFrom(
          areaPoint(tester, 0.5, 0.5),
          const Offset(-300, 0),
        );
        await tester.pumpAndSettle();
        expect(rgbText(tester), 'RGB 51, 102, 204', reason: 'ลาก ≠ แตะ');
        expect(
          matrixOf(tester).getTranslation().x,
          closeTo(-2 * area.width, 1),
        );

        // รอให้พ้นช่วงแตะสองครั้ง (แตะจุดเดิมอีกครั้งต้องเป็นการเลือกจุด ไม่ใช่ซูม)
        await tester.pump(kDoubleTapTimeout);
        // 30% ของจอตอนนี้ = (0.3W + 2W) / 3 ≈ 77% ของภาพ = แถบขวา (เขียว)
        final p = areaPoint(tester, 0.3, 0.5);
        final expected = viewportToImageFraction(
          p - area.topLeft,
          matrixOf(tester),
          area.size,
          _stripes,
        )!;
        expect(expected.dx, closeTo(2.3 / 3, 1e-3));
        await tester.tapAt(p);
        await tester.pumpAndSettle();
        expect(rgbText(tester), 'RGB 51, 204, 102');

        // วงกลมอยู่ใต้นิ้วพอดี และขนาดบนจอคงที่ 36 dp แม้ซูม 3×
        final marker = find.byKey(const Key('sampleMarker'));
        expect(tester.getCenter(marker).dx, closeTo(p.dx, 0.5));
        expect(tester.getCenter(marker).dy, closeTo(p.dy, 0.5));
        expect(tester.getSize(marker), const Size(36, 36));
      },
    );

    testWidgets('ซูมแล้ววงกลมยังอยู่บนพิกเซลเดิมของภาพ', (tester) async {
      await openPhoto(tester);
      await tester.tapAt(areaPoint(tester, 0.3, 0.4));
      await tester.pumpAndSettle();
      final area = tester.getRect(_area);
      final rect = containRect(area.size, _stripes);
      final f = tapToImageFraction(
        areaPoint(tester, 0.3, 0.4) - area.topLeft,
        area.size,
        _stripes,
      )!;
      final rgb = rgbText(tester);

      await tester.tap(find.byKey(const Key('photoZoomIn')));
      await tester.pumpAndSettle();
      expect(scaleOf(tester), closeTo(2, 1e-6));
      final expected = MatrixUtils.transformPoint(
        matrixOf(tester),
        Offset(rect.left + f.dx * rect.width, rect.top + f.dy * rect.height),
      );
      final marker = find.byKey(const Key('sampleMarker'));
      expect(
        tester.getCenter(marker),
        offsetMoreOrLessEquals(expected + area.topLeft, epsilon: 0.5),
      );
      expect(tester.getSize(marker), const Size(36, 36));
      expect(rgbText(tester), rgb, reason: 'ซูมไม่เปลี่ยนผลการวัด');
    });

    testWidgets(
      'แตะสองครั้ง: ซูมเข้าที่จุดนั้น แตะสองครั้งอีกครั้ง: กลับทั้งภาพ',
      (tester) async {
        await openPhoto(tester);
        expect(find.byKey(const Key('photoZoomReset')), findsNothing);
        final p = areaPoint(tester, 0.25, 0.4);
        await doubleTapAt(tester, p);
        expect(scaleOf(tester), closeTo(kPhotoDoubleTapZoom, 1e-6));
        expect(find.byKey(const Key('photoZoomReset')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('photoZoomValueText'))).data,
          '3.0×',
        );
        // จุดใต้นิ้วตอนแตะ ยังเป็นจุดเดิมของภาพหลังซูม
        final area = tester.getRect(_area);
        final at1x = tapToImageFraction(p - area.topLeft, area.size, _stripes)!;
        final zoomed = viewportToImageFraction(
          p - area.topLeft,
          matrixOf(tester),
          area.size,
          _stripes,
        )!;
        expect(zoomed.dx, closeTo(at1x.dx, 1e-6));
        expect(zoomed.dy, closeTo(at1x.dy, 1e-6));

        await doubleTapAt(tester, p);
        expect(scaleOf(tester), closeTo(1, 1e-6));
        expect(find.byKey(const Key('photoZoomReset')), findsNothing);
      },
    );

    testWidgets('ปุ่มรีเซ็ต: แสดงเฉพาะตอนซูม กดแล้วกลับ identity และซ่อน', (
      tester,
    ) async {
      await openPhoto(tester);
      expect(find.byKey(const Key('photoZoomReset')), findsNothing);
      await tester.tap(find.byKey(const Key('photoZoomIn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photoZoomIn')));
      await tester.pumpAndSettle();
      expect(scaleOf(tester), closeTo(4, 1e-6));
      final reset = find.byKey(const Key('photoZoomReset'));
      expect(reset, findsOneWidget);
      expect(tester.getSize(reset).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(reset).height, greaterThanOrEqualTo(48));
      expect(
        find.byTooltip('Reset zoom to show the whole photo'),
        findsOneWidget,
      );

      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(matrixOf(tester), Matrix4.identity());
      expect(reset, findsNothing);
    });

    testWidgets('ปุ่มซูมเข้า/ออก: 1×→2×→…→8× (สูงสุด) แล้วซูมออกกลับ 1×', (
      tester,
    ) async {
      await openPhoto(tester);
      final zoomIn = find.byKey(const Key('photoZoomIn'));
      final zoomOut = find.byKey(const Key('photoZoomOut'));
      IconButton button(Finder f) => tester.widget<IconButton>(
        find.descendant(of: f, matching: find.byType(IconButton)),
      );
      expect(button(zoomOut).onPressed, isNull, reason: '1× ซูมออกไม่ได้');
      for (final expected in [2.0, 4.0, 8.0]) {
        await tester.tap(zoomIn);
        await tester.pumpAndSettle();
        expect(scaleOf(tester), closeTo(expected, 1e-6));
      }
      expect(button(zoomIn).onPressed, isNull, reason: '8× ซูมเข้าไม่ได้อีก');
      for (final expected in [4.0, 2.0, 1.0]) {
        await tester.tap(zoomOut);
        await tester.pumpAndSettle();
        expect(scaleOf(tester), closeTo(expected, 1e-6));
      }
      expect(find.byKey(const Key('photoZoomReset')), findsNothing);
    });

    testWidgets('ป้ายระดับซูม: โปรแกรมอ่านหน้าจออ่านได้ (liveRegion)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openPhoto(tester);
      final level = find.byKey(const Key('photoZoomLevel'));
      expect(
        tester.getSemantics(level),
        isSemantics(label: 'Zoom 1.0 times', isLiveRegion: true),
      );
      await tester.tap(find.byKey(const Key('photoZoomIn')));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(level),
        isSemantics(label: 'Zoom 2.0 times', isLiveRegion: true),
      );
      expect(
        tester.getSemantics(find.byTooltip('Zoom in')),
        isSemantics(tooltip: 'Zoom in'),
      );
      handle.dispose();
    });

    testWidgets('iOS: ประกาศระดับซูมครั้งเดียวเมื่อซูมเสร็จ (ไม่ทุกเฟรม)', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final announced = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            message,
          ) async {
            final m = message as Map;
            if (m['type'] == 'announce') {
              announced.add((m['data'] as Map)['message'] as String);
            }
            return null;
          });
      try {
        await openPhoto(tester);
        await tester.tap(find.byKey(const Key('photoZoomIn')));
        await tester.pumpAndSettle();
        expect(announced, ['Zoom 2.0 times']);
        await tester.tap(find.byKey(const Key('photoZoomReset')));
        await tester.pumpAndSettle();
        expect(announced, ['Zoom 2.0 times', 'Zoom 1.0 times']);
      } finally {
        tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            );
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('มีการเคลื่อนไหว: ซูมแบบนุ่มนวล (ยังไม่ถึงเป้าในเฟรมแรก)', (
      tester,
    ) async {
      await openPhoto(tester);
      await tester.tap(find.byKey(const Key('photoZoomIn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(scaleOf(tester), lessThan(2));
      await tester.pumpAndSettle();
      expect(scaleOf(tester), closeTo(2, 1e-6));
    });

    testWidgets(
      'ลดการเคลื่อนไหว: ซูม/รีเซ็ต/แตะสองครั้ง เปลี่ยนทันที ไม่มี animation',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await openPhoto(tester);

        await tester.tap(find.byKey(const Key('photoZoomIn')));
        await tester.pump();
        expect(scaleOf(tester), closeTo(2, 1e-6));

        await tester.tap(find.byKey(const Key('photoZoomReset')));
        await tester.pump();
        expect(matrixOf(tester), Matrix4.identity());

        final p = areaPoint(tester, 0.5, 0.5);
        await tester.tapAt(p);
        await tester.pump(const Duration(milliseconds: 60));
        await tester.tapAt(p);
        await tester.pump();
        expect(scaleOf(tester), closeTo(kPhotoDoubleTapZoom, 1e-6));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ภาพ EXIF หมุน 90°: ซูมแล้วแตะครึ่งล่างได้น้ำเงิน ครึ่งบนได้แดง',
      (tester) async {
        final shown = decodeOriented(exifRotatedJpeg())!;
        expect((shown.width, shown.height), (90, 160), reason: 'หมุนตาม EXIF');
        final size = Size(shown.width.toDouble(), shown.height.toDouble());

        await openPhoto(tester, galleryImage: exifRotatedJpeg);
        await tester.tap(find.byKey(const Key('photoZoomIn')));
        await tester.pumpAndSettle();
        final area = tester.getRect(_area);
        final rect = containRect(area.size, size);
        expect(rect.height, greaterThan(rect.width), reason: 'แสดงแนวตั้ง');

        Offset screenOf(double fx, double fy) =>
            area.topLeft +
            MatrixUtils.transformPoint(
              matrixOf(tester),
              Offset(rect.left + fx * rect.width, rect.top + fy * rect.height),
            );
        bool near(List<int> rgb, List<int> want) => List.generate(
          3,
          (i) => (rgb[i] - want[i]).abs() <= 12,
        ).every((b) => b);

        // ซูม 2× ที่กลาง: ส่วนที่เห็นคือ 25%–75% ของภาพ (แตะทางซ้าย ไม่ให้โดนแถบปุ่มซูม)
        await tester.tapAt(screenOf(0.35, 0.62));
        await tester.pumpAndSettle();
        expect(
          near(rgbOf(tester), [0x33, 0x66, 0xCC]),
          isTrue,
          reason: rgbText(tester),
        );
        await tester.tapAt(screenOf(0.35, 0.38));
        await tester.pumpAndSettle();
        expect(
          near(rgbOf(tester), [0xCC, 0x33, 0x33]),
          isTrue,
          reason: rgbText(tester),
        );
      },
    );

    testWidgets('ปุ่มซูมแตะได้ ≥ 48 dp และมีชื่อ (ขณะซูม)', (tester) async {
      final handle = tester.ensureSemantics();
      await openPhoto(tester);
      await tester.tap(find.byKey(const Key('photoZoomIn')));
      await tester.pumpAndSettle();
      for (final key in ['photoZoomIn', 'photoZoomOut', 'photoZoomReset']) {
        final size = tester.getSize(find.byKey(Key(key)));
        expect(size.width, greaterThanOrEqualTo(48), reason: key);
        expect(size.height, greaterThanOrEqualTo(48), reason: key);
      }
      await checkGuidelines(tester);
      handle.dispose();
    });
  });

  group('หน้าอื่นที่แตะเลือกจุดบนภาพ', () {
    for (final (path, tapKey, aimKey) in [
      ('/fashion', 'fashionTapArea', 'dominantBox'),
      ('/traffic', 'trafficTapArea', 'trafficResultAim'),
    ]) {
      testWidgets('$path: ซูมได้ กรอบวัดขยายตามภาพ และแตะขณะซูมเลือกจุด', (
        tester,
      ) async {
        await openPhoto(tester, path: path);
        final aim = find.byKey(Key(aimKey));
        final before = tester.getSize(aim);
        await tester.tap(find.byKey(const Key('photoZoomIn')));
        await tester.pumpAndSettle();
        expect(scaleOf(tester), closeTo(2, 1e-6));
        expect(tester.getSize(aim).width, closeTo(before.width * 2, 0.5));
        expect(tester.takeException(), isNull);

        final area = tester.getRect(find.byKey(Key(tapKey)));
        await tester.tapAt(area.center + const Offset(-20, 0));
        await tester.pumpAndSettle();
        if (path == '/fashion') {
          final marker = find.byKey(const Key('fashionMarker'));
          expect(marker, findsOneWidget);
          expect(tester.getSize(marker), const Size(36, 36));
          expect(
            tester.getCenter(marker).dx,
            closeTo(area.center.dx - 20, 0.5),
          );
        } else {
          expect(tester.getCenter(aim).dx, closeTo(area.center.dx - 20, 0.5));
        }
        await tester.tap(find.byKey(const Key('photoZoomReset')));
        await tester.pumpAndSettle();
        expect(scaleOf(tester), closeTo(1, 1e-6));
      });
    }
  });

  group('ทุกธีม × fontScale 1.6: ปุ่มซูมไม่ล้นและไม่มี exception', () {
    setUpAll(loadAppFonts);
    for (final profile in VisionProfile.values) {
      for (final mode in ['light', 'dark']) {
        for (final gradient in [false, true]) {
          final name =
              '${profile.name}/$mode${gradient ? '/gradient' : ''}/×1.6';
          testWidgets('หน้าเลือกจุด ($name)', (tester) async {
            await openPhoto(
              tester,
              fontScale: 1.6,
              themeMode: mode,
              prefs: {
                'settings.visionProfile': profile.name,
                'settings.gradientTheme': gradient,
                'settings.language': 'th',
              },
            );
            await tester.tap(find.byKey(const Key('photoZoomIn')));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final area = tester.getRect(_area);
            for (final key in [
              'photoZoomIn',
              'photoZoomOut',
              'photoZoomReset',
              'photoZoomLevel',
            ]) {
              final r = tester.getRect(find.byKey(Key(key)));
              expect(
                area.contains(r.topLeft) && area.contains(r.bottomRight),
                isTrue,
                reason: '$key อยู่ในกรอบภาพ',
              );
            }
            // ปุ่มทั้งหมดอยู่แถวเดียวกัน (ป้ายไม่ยืดเต็มแถวจนดันปุ่มลงบรรทัดใหม่)
            final row = tester
                .getCenter(find.byKey(const Key('photoZoomIn')))
                .dy;
            for (final key in [
              'photoZoomOut',
              'photoZoomReset',
              'photoZoomLevel',
            ]) {
              expect(
                tester.getCenter(find.byKey(Key(key))).dy,
                closeTo(row, 1),
                reason: '$key อยู่แถวเดียวกับปุ่มซูมเข้า',
              );
            }
          });
        }
      }
    }
  });
}
