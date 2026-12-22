// หน้ากล้อง: แตะเพื่อย้ายกรอบวัดสีสด ขนาดกรอบ ย่อตามซูม คำแนะนำเมื่อสีปน
import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/live_target.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/capture_page.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'live_frames.dart';

const _red = (0xCC, 0x22, 0x22);
const _blue = (0x33, 0x66, 0xCC);

/// เฟรมแนวตั้ง 480x640 (ตรงกับภาพสด 3:4 ของกล้องปลอม) ครึ่งซ้ายแดง ครึ่งขวาน้ำเงิน
final LiveFrame _split = bgraFrame(
  480,
  640,
  (x, y) => x < 240 ? _red : _blue,
  padding: 0,
);

Future<void> _emit(
  WidgetTester tester,
  Harness h,
  LiveFrame f, {
  int n = 4,
}) async {
  for (var i = 0; i < n; i++) {
    h.cameras.last.emit(f);
  }
  await tester.pumpAndSettle();
}

String _name(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('liveColorName'))).data!;

CrosshairPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(const Key('crosshair'))).painter!
        as CrosshairPainter;

/// จุดกลางของกรอบวัดบนจอ (กึ่งกลางวงเล็ง)
Offset _markerCenter(WidgetTester tester) =>
    tester.getCenter(find.byKey(const Key('crosshair')));

Rect _preview(WidgetTester tester) =>
    tester.getRect(find.byKey(const Key('cameraPreviewGesture')));

List<String> _announced(WidgetTester tester) =>
    tester.takeAnnouncements().map((a) => a.message).toList();

void main() {
  testWidgets(
    'ค่าเริ่มต้น: กรอบอยู่กลางจอ มีข้อความกำกับ ไม่มีปุ่มกลับกลางจอ',
    (tester) async {
      await openCapture(tester);
      final preview = _preview(tester);
      expect(_markerCenter(tester).dx, closeTo(preview.center.dx, 0.5));
      expect(_markerCenter(tester).dy, closeTo(preview.center.dy, 0.5));
      expect(find.byKey(const Key('liveTargetLabel')), findsOneWidget);
      expect(find.text('Sample'), findsOneWidget);
      expect(find.byKey(const Key('liveTargetReset')), findsNothing);
      // คำแนะนำบอกว่าแตะเพื่อย้ายได้
      expect(find.textContaining('Tap the picture'), findsOneWidget);
      // กรอบ 2 ชั้น + กากบาท
      expect(_painter(tester).sampleMarker, isTrue);
    },
  );

  testWidgets('แตะบนภาพ: กรอบย้ายไปจุดนั้น วัดสีที่จุดนั้น แล้วกลับกลางจอได้', (
    tester,
  ) async {
    final h = await openCapture(tester);
    final preview = _preview(tester);
    tester.takeAnnouncements();

    // แตะฝั่งซ้าย (แดง)
    final left = Offset(preview.left + 100, preview.center.dy);
    await tester.tapAt(left);
    await tester.pumpAndSettle();
    expect(_markerCenter(tester).dx, closeTo(left.dx, 1));
    expect(_markerCenter(tester).dy, closeTo(left.dy, 1));
    expect(_announced(tester), ['Sample box moved: left']);
    await _emit(tester, h, _split);
    expect(_name(tester), isNot('Bright blue'));
    final redName = _name(tester);

    // แตะฝั่งขวา (น้ำเงิน): ชื่อสีเปลี่ยนทันทีในเฟรมถัดไป
    final right = Offset(preview.right - 100, preview.center.dy);
    await tester.tapAt(right);
    await tester.pumpAndSettle();
    expect(_announced(tester), ['Sample box moved: right']);
    await _emit(tester, h, _split, n: 1);
    expect(_name(tester), 'Bright blue');

    // ปุ่มกลับกลางจอ: มีข้อความ ไอคอน และแตะได้ ≥ 48 dp
    final reset = find.byKey(const Key('liveTargetReset'));
    expect(reset, findsOneWidget);
    expect(tester.getSize(reset).height, greaterThanOrEqualTo(48));
    expect(find.text('Center'), findsOneWidget);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(_markerCenter(tester).dx, closeTo(preview.center.dx, 0.5));
    expect(_announced(tester), ['Sample box moved: center']);
    expect(find.byKey(const Key('liveTargetReset')), findsNothing);
    expect(redName, isNotEmpty);
  });

  testWidgets('แตะขอบจอ: กรอบยังอยู่ในจอ', (tester) async {
    await openCapture(tester);
    final preview = _preview(tester);
    await tester.tapAt(Offset(preview.left + 1, preview.center.dy + 40));
    await tester.pumpAndSettle();
    final c = _markerCenter(tester);
    expect(c.dx, greaterThan(preview.left));
    expect(c.dx, lessThan(preview.left + 20));
  });

  testWidgets('semantics: กรอบบอกตำแหน่ง ปุ่มขนาดกรอบบอกว่าเลือกอยู่', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openCapture(tester);
    expect(
      find.bySemanticsLabel(
        'Color sample box, center. Tap the camera picture to move it.',
      ),
      findsOneWidget,
    );
    final preview = _preview(tester);
    await tester.tapAt(Offset(preview.left + 60, preview.top + 160));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp(r'^Color sample box, top left\.')),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(find.byKey(const Key('liveTargetReset'))),
      matchesSemantics(
        label: 'Move the sample box back to the center',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await openSampleSizes(tester);
    final medium = find.bySemanticsLabel('Sample box size: Medium');
    expect(
      tester.getSemantics(medium),
      matchesSemantics(
        label: 'Sample box size: Medium',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('เลือกขนาดกรอบ: กรอบบนจอเปลี่ยนขนาด และจำไว้ในการตั้งค่า', (
    tester,
  ) async {
    final h = await openCapture(tester);
    final medium = _painter(tester).sampleSide;
    expect(find.byKey(const Key('liveSampleSize')), findsNothing);
    await openSampleSizes(tester);
    await tester.tap(find.byKey(const Key('liveSampleSize_small')));
    await tester.pumpAndSettle();
    expect(_painter(tester).sampleSide, lessThan(medium));
    expect(
      h.container.read(settingsProvider).liveSampleSize,
      LiveSampleSize.small,
    );
    // ปุ่มที่เลือกมีเครื่องหมายถูก (ไม่สื่อด้วยสีอย่างเดียว)
    expect(
      find.descendant(
        of: find.byKey(const Key('liveSampleSize_small')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('liveSampleSize_large')));
    await tester.pumpAndSettle();
    expect(_painter(tester).sampleSide, greaterThan(medium));
    expect(
      h.container.read(settingsStoreProvider).load().liveSampleSize,
      LiveSampleSize.large,
    );
  });

  testWidgets('เปิดหน้ากล้องใหม่: ใช้ขนาดกรอบที่เลือกไว้', (tester) async {
    await openCapture(tester, prefs: {'settings.liveSampleSize': 'large'});
    await openSampleSizes(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('liveSampleSize_large')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ซูมเข้า: กรอบย่อลงเอง', (tester) async {
    await openCapture(tester, prefs: {'settings.liveSampleSize': 'large'});
    final at1 = _painter(tester).sampleSide;
    await openZoomSlider(tester);
    final slider = tester.widget<Slider>(find.byKey(const Key('zoomSlider')));
    slider.onChanged!(4);
    await tester.pumpAndSettle();
    final at4 = _painter(tester).sampleSide;
    expect(at4, lessThan(at1));
    expect(at4, closeTo(at1 / 2, 0.5));
  });

  testWidgets('กรอบปนหลายสี: ขึ้นคำแนะนำ + ประกาศครั้งเดียว ไม่พูดซ้ำถี่ ๆ', (
    tester,
  ) async {
    final h = await openCapture(
      tester,
      prefs: {'settings.liveSampleSize': 'large'},
    );
    tester.takeAnnouncements();
    // กรอบกลางจอคร่อมเส้นแบ่งแดง/น้ำเงิน
    await _emit(tester, h, _split, n: 8);
    expect(find.byKey(const Key('liveMixedHint')), findsOneWidget);
    expect(find.byIcon(Icons.center_focus_weak), findsOneWidget);
    expect(_announced(tester), [
      'Mixed colors in the box. Zoom in, or tap right on the object.',
    ]);
    await _emit(tester, h, _split, n: 8);
    expect(_announced(tester), isEmpty);

    // เล็งสีเดียว: คำแนะนำหาย
    await _emit(tester, h, solidFrame(0x33, 0x66, 0xCC), n: 4);
    expect(find.byKey(const Key('liveMixedHint')), findsNothing);

    // ปนอีกครั้งทันที: แสดงคำแนะนำ แต่ไม่ประกาศซ้ำ
    await _emit(tester, h, _split, n: 8);
    expect(find.byKey(const Key('liveMixedHint')), findsOneWidget);
    expect(_announced(tester), isEmpty);
  });

  testWidgets('ลดการเคลื่อนไหว: กรอบย้ายทันที ไม่มี animation', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openCapture(tester);
    expect(find.byType(AnimatedPositioned), findsNothing);
    final preview = _preview(tester);
    final left = Offset(preview.left + 100, preview.center.dy);
    await tester.tapAt(left);
    await tester.pump();
    expect(_markerCenter(tester).dx, closeTo(left.dx, 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('ปกติ: กรอบเลื่อนไปจุดใหม่สั้น ๆ', (tester) async {
    await openCapture(tester);
    expect(find.byKey(const Key('liveTargetPosition')), findsOneWidget);
    expect(
      tester.widget(find.byKey(const Key('liveTargetPosition'))),
      isA<AnimatedPositioned>(),
    );
    final preview = _preview(tester);
    await tester.tapAt(Offset(preview.left + 100, preview.center.dy));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('ปิดสีสด: แตะภาพไม่ย้ายอะไร กลับเป็นวงเล็งกลางจอ', (
    tester,
  ) async {
    await openCapture(tester, liveColor: false);
    expect(find.byKey(const Key('liveTarget')), findsNothing);
    expect(find.byKey(const Key('liveSampleSize')), findsNothing);
    final preview = _preview(tester);
    await tester.tapAt(Offset(preview.left + 100, preview.center.dy));
    await tester.pumpAndSettle();
    expect(_markerCenter(tester).dx, closeTo(preview.center.dx, 0.5));
    expect(_painter(tester).sampleMarker, isFalse);
  });

  testWidgets('ภาษาไทย: ป้ายกรอบ ขนาด และการประกาศเป็นภาษาไทย', (tester) async {
    await openCapture(tester, language: 'th');
    expect(find.text('จุดวัด'), findsOneWidget);
    await openSampleSizes(tester);
    expect(find.text('กลาง'), findsOneWidget);
    tester.takeAnnouncements();
    final preview = _preview(tester);
    await tester.tapAt(Offset(preview.left + 40, preview.center.dy));
    await tester.pumpAndSettle();
    expect(_announced(tester), ['ย้ายกรอบวัดสีไปด้านซ้าย']);
    expect(find.text('กลับกลางจอ'), findsOneWidget);
  });

  test('ข้อความใหม่มีครบทั้งไทยและอังกฤษ', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final th = lookupAppLocalizations(const Locale('th'));
    List<String> all(AppLocalizations l) => [
      l.liveTargetLabel,
      l.liveTapHint,
      l.liveTargetSemantics('x'),
      l.liveTargetMoved('x'),
      l.liveTargetReset,
      l.liveTargetResetSemantics,
      l.liveSampleSizeLabel,
      l.liveSampleSizeSmall,
      l.liveSampleSizeMedium,
      l.liveSampleSizeLarge,
      l.liveSampleSizeSemantics('x'),
      l.liveMixedHint,
      l.livePosTopLeft,
      l.livePosTop,
      l.livePosTopRight,
      l.livePosLeft,
      l.livePosCenter,
      l.livePosRight,
      l.livePosBottomLeft,
      l.livePosBottom,
      l.livePosBottomRight,
    ];
    final e = all(en), t = all(th);
    for (var i = 0; i < e.length; i++) {
      expect(e[i].trim(), isNotEmpty);
      expect(t[i].trim(), isNotEmpty);
      expect(
        t[i],
        isNot(e[i]),
        reason: 'ข้อความไทยลำดับที่ $i ยังเป็นภาษาอังกฤษ',
      );
    }
    // ตำแหน่งทั้ง 9 ไม่ซ้ำกัน
    expect(e.sublist(12).toSet(), hasLength(9));
    expect(t.sublist(12).toSet(), hasLength(9));
  });

  group(
    'ทุก Vision Profile × ธีม × ตัวอักษรใหญ่: ตัวควบคุมไม่ล้น ไม่ทับปุ่มถ่าย',
    () {
      setUpAll(loadAppFonts);
      for (final profile in VisionProfile.values) {
        for (final mode in ['light', 'dark']) {
          testWidgets('${profile.name}/$mode/×1.6', (tester) async {
            final h = await openCapture(
              tester,
              language: 'th',
              themeMode: mode,
              fontScale: 1.6,
              prefs: {'settings.visionProfile': profile.name},
            );
            final preview = _preview(tester);
            await tester.tapAt(Offset(preview.left + 80, preview.center.dy));
            await tester.pumpAndSettle();
            await openSampleSizes(tester);
            await openZoomSlider(tester);
            await _emit(tester, h, _split, n: 8);
            expect(tester.takeException(), isNull);
            expect(find.byKey(const Key('liveTargetReset')), findsOneWidget);
            final shutter = tester.getRect(
              find.byKey(const Key('shutterButton')),
            );
            for (final key in ['liveSampleSize', 'liveTargetReset']) {
              final r = tester.getRect(find.byKey(Key(key)));
              expect(preview.contains(r.topLeft), isTrue, reason: key);
              expect(preview.contains(r.bottomRight), isTrue, reason: key);
              expect(r.overlaps(shutter), isFalse, reason: key);
            }
            // กรอบใช้สีจากธีม 2 ชั้น (สว่าง + มืด)
            final p = _painter(tester);
            expect(p.light, isNot(p.dark));
          });
        }
      }
    },
  );
}
