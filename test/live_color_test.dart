// โหมดสีสดบนหน้ากล้อง: บอกชื่อสี + ColorSym ของจุดเล็งโดยไม่ต้องกดถ่าย
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/contrast.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/photo_sample_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'helpers.dart';
import 'live_frames.dart';

const _banner = Key('liveColorBanner');
const _name = Key('liveColorName');
const _switch = Key('liveColorSwitch');

/// ส่งเฟรมสีเดียว [n] เฟรม แล้วให้หน้าจอวาดใหม่
Future<void> aimAt(
  WidgetTester tester,
  Harness h,
  (int, int, int) rgb, {
  int n = 8,
}) async {
  final (r, g, b) = rgb;
  for (var i = 0; i < n; i++) {
    h.cameras.last.emit(solidFrame(r, g, b));
  }
  await tester.pumpAndSettle();
}

String liveName(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(_name)).data!;

void main() {
  const red = (0xCC, 0x33, 0x33);
  const blue = (0x33, 0x66, 0xCC); // สีแถบกลางของภาพที่กล้องปลอมถ่าย

  testWidgets(
    'เปิดหน้ากล้องแล้วสตรีมเฟรมทันที แสดงชื่อสี + ColorSym + ตัวอย่างสี',
    (tester) async {
      final h = await openCapture(tester);
      final camera = h.cameras.single;
      expect(camera.streaming, isTrue);
      expect(find.byKey(const Key('liveColorSearching')), findsOneWidget);

      await aimAt(tester, h, blue);
      expect(liveName(tester), 'Bright blue');
      expect(
        find.descendant(
          of: find.byKey(_banner),
          matching: find.byType(ColorSymSymbol),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('liveColorSwatch')), findsOneWidget);
      // มีไอคอนลำโพงบอกว่าแตะฟังได้ (ไม่สื่อด้วยสีอย่างเดียว)
      expect(
        find.descendant(
          of: find.byKey(_banner),
          matching: find.byIcon(Icons.volume_up),
        ),
        findsOneWidget,
      );
      expect(find.text('Live: on'), findsOneWidget);
    },
  );

  testWidgets('เปลี่ยนจุดเล็ง: ชื่อสีเปลี่ยนตาม (หลังนิ่งแล้ว)', (
    tester,
  ) async {
    final h = await openCapture(tester);
    await aimAt(tester, h, blue);
    expect(liveName(tester), 'Bright blue');
    // เฟรมแดงเฟรมเดียวไม่พอให้เปลี่ยน
    await aimAt(tester, h, red, n: 1);
    expect(liveName(tester), 'Bright blue');
    await aimAt(tester, h, red, n: 20);
    expect(liveName(tester), isNot('Bright blue'));
  });

  testWidgets('กดถ่าย: หยุดสตรีมก่อนถ่าย แล้วไปหน้าผลเดิม ชื่อสีตรงกับสีสด', (
    tester,
  ) async {
    final h = await openCapture(tester);
    await aimAt(tester, h, blue);
    final live = liveName(tester);

    await tester.tap(find.byKey(const Key('shutterButton')));
    await tester.pumpAndSettle();
    final camera = h.cameras.single;
    expect(camera.streamingAtShutter, [false]);
    expect(camera.streaming, isFalse);
    expect(camera.disposed, isTrue);
    expect(find.byType(PhotoSampleView), findsOneWidget);
    expect(textOf(tester, 'colorNameText'), live);
    expect(find.byKey(_banner), findsNothing);

    // ถ่ายใหม่: เปิดกล้องตัวใหม่และสตรีมอีกครั้ง
    await tester.scrollUntilVisible(
      find.byKey(const Key('retakeButton')),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.tap(find.byKey(const Key('retakeButton')));
    await tester.pumpAndSettle();
    expect(h.cameras, hasLength(2));
    expect(h.cameras.last.streaming, isTrue);
    expect(find.byKey(_banner), findsOneWidget);
  });

  testWidgets('สวิตช์ปิด: หยุดสตรีม ซ่อนป้าย จำค่าไว้ เปิดใหม่ได้', (
    tester,
  ) async {
    final h = await openCapture(tester);
    await aimAt(tester, h, blue);
    final camera = h.cameras.single;

    await tester.tap(find.byKey(_switch));
    await tester.pumpAndSettle();
    expect(camera.streaming, isFalse);
    expect(find.byKey(_banner), findsNothing);
    expect(find.text('Live: off'), findsOneWidget);
    expect(h.container.read(settingsProvider).liveColor, isFalse);
    expect(h.container.read(settingsStoreProvider).load().liveColor, isFalse);
    // ถ่ายภาพยังได้ตามปกติ
    expect(find.byKey(const Key('shutterButton')), findsOneWidget);

    await tester.tap(find.byKey(_switch));
    await tester.pumpAndSettle();
    expect(camera.streaming, isTrue);
    expect(find.byKey(_banner), findsOneWidget);
    expect(h.container.read(settingsProvider).liveColor, isTrue);
  });

  testWidgets('ปิดไว้แล้ว: เปิดหน้ากล้องไม่สตรีมเลย', (tester) async {
    final h = await openCapture(tester, liveColor: false);
    expect(h.cameras.single.liveStarts, 0);
    expect(find.byKey(_banner), findsNothing);
    expect(find.byKey(_switch), findsOneWidget);
  });

  testWidgets('แตะป้าย: อ่านชื่อสีหนึ่งครั้ง ไม่อ่านเองระหว่างสีเปลี่ยน', (
    tester,
  ) async {
    final h = await openCapture(tester);
    await aimAt(tester, h, blue);
    await aimAt(tester, h, red, n: 20);
    await aimAt(tester, h, blue, n: 20);
    expect(h.tts.spoken, isEmpty, reason: 'ห้ามอ่านอัตโนมัติ');

    await tester.tap(find.byKey(_banner));
    await tester.pumpAndSettle();
    expect(h.tts.spoken, hasLength(1));
    expect(h.tts.spoken.single.text, 'Bright blue');
    expect(h.tts.spoken.single.lang, 'en');

    await aimAt(tester, h, red, n: 20);
    expect(h.tts.spoken, hasLength(1));
  });

  testWidgets('ภาษาไทย: ชื่อสีไทย อ่านออกเสียงภาษาไทย', (tester) async {
    final h = await openCapture(tester, language: 'th');
    await aimAt(tester, h, blue);
    final name = liveName(tester);
    expect(name, isNot('Bright blue'));
    expect(find.text('สีสด: เปิด'), findsOneWidget);
    await tester.tap(find.byKey(_banner));
    await tester.pumpAndSettle();
    expect(h.tts.spoken.single, (text: name, lang: 'th', rate: 0.5));
  });

  testWidgets('ไม่มีเสียงไทย: แจ้งวิธีติดตั้ง ไม่ crash', (tester) async {
    final h = await openCapture(
      tester,
      language: 'th',
      tts: FakeTts(missingLanguages: {'th'}),
    );
    await aimAt(tester, h, blue);
    await tester.tap(find.byKey(_banner));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('semantics: node เดียว เป็นปุ่ม มีชื่อสี ไม่ใช่ liveRegion', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final h = await openCapture(tester);
    expect(
      tester.getSemantics(find.byKey(_banner)),
      matchesSemantics(label: 'Live color: reading color'),
    );
    await aimAt(tester, h, blue);
    final node = tester.getSemantics(find.byKey(_banner));
    expect(
      node,
      matchesSemantics(
        label: 'Live color: Bright blue. Tap to hear',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(node, isSemantics(isLiveRegion: false));

    final switchNode = tester.getSemantics(find.byKey(_switch));
    expect(switchNode.label, contains('Live color'));
    expect(switchNode, isSemantics(hasToggledState: true, isToggled: true));

    // ป้ายและสวิตช์แตะได้อย่างน้อย 48dp
    expect(
      tester.getSize(find.byKey(_banner)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byKey(_switch),
              matching: find.byType(InkWell),
            ),
          )
          .height,
      greaterThanOrEqualTo(48),
    );
    handle.dispose();
  });

  testWidgets('ปฏิเสธสิทธิ์กล้อง: ไม่มีป้ายสีสด ไม่สตรีม', (tester) async {
    final h = await openCapture(tester, permission: CameraPermission.denied);
    expect(h.cameras, isEmpty);
    expect(find.byKey(_banner), findsNothing);
    expect(find.byKey(_switch), findsNothing);
    expect(find.byKey(const Key('cameraPermissionView')), findsOneWidget);
  });

  for (final (name, supported, throws) in [
    ('เครื่องไม่รองรับสตรีมภาพ', false, false),
    ('startImageStream ล้มเหลว', true, true),
  ]) {
    testWidgets('$name: ซ่อนป้าย แสดงข้อความสั้น ๆ และยังถ่ายภาพได้', (
      tester,
    ) async {
      final h = await openCapture(
        tester,
        liveSupported: supported,
        liveStartThrows: throws,
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(_banner), findsNothing);
      expect(find.byKey(const Key('liveColorUnavailable')), findsOneWidget);
      expect(h.cameras.single.streaming, isFalse);

      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSampleView), findsOneWidget);
      expect(textOf(tester, 'colorNameText'), 'Bright blue');
    });
  }

  testWidgets('แอปไปอยู่เบื้องหลัง: หยุดสตรีมและปิดกล้อง กลับมาแล้วสตรีมใหม่', (
    tester,
  ) async {
    final h = await openCapture(tester);
    final first = h.cameras.single;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    expect(first.streaming, isFalse);
    expect(first.liveStops, 1);
    expect(first.disposed, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(h.cameras.last, isNot(same(first)));
    expect(h.cameras.last.streaming, isTrue);
  });

  testWidgets('ออกจากหน้ากล้อง: หยุดสตรีม', (tester) async {
    final h = await openCapture(tester);
    final camera = h.cameras.single;
    h.container.read(appRouterProvider).pop();
    await tester.pumpAndSettle();
    expect(camera.streaming, isFalse);
    expect(camera.disposed, isTrue);
  });

  testWidgets('ลดการเคลื่อนไหว: ชื่อสีเปลี่ยนทันที ไม่มี transition', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final h = await openCapture(tester);
    await aimAt(tester, h, blue);
    for (var i = 0; i < 20; i++) {
      h.cameras.last.emit(solidFrame(0xCC, 0x33, 0x33));
    }
    await tester.pump();
    // ไม่มีชื่อเก่าค้างอยู่ระหว่าง fade และไม่มี animation ค้าง
    expect(find.byKey(_name), findsOneWidget);
    expect(liveName(tester), isNot('Bright blue'));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('ปกติ: ชื่อสีเปลี่ยนแบบ fade สั้น ๆ', (tester) async {
    final h = await openCapture(tester);
    await aimAt(tester, h, blue);
    for (var i = 0; i < 20; i++) {
      h.cameras.last.emit(solidFrame(0xCC, 0x33, 0x33));
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.byKey(_name), findsNWidgets(2));
    await tester.pumpAndSettle();
    expect(find.byKey(_name), findsOneWidget);
  });

  testWidgets('หน้ากล้องของฟีเจอร์อื่น (จราจร) ไม่มีโหมดสีสด', (tester) async {
    final h = await openCapture(tester, path: '/traffic');
    expect(find.byKey(_switch), findsNothing);
    expect(h.cameras.single.liveStarts, 0);
  });

  group('ทุกธีม × Vision Profile × ขนาดตัวอักษร: ไม่ overflow อ่านชัด', () {
    setUpAll(loadAppFonts);
    for (final profile in VisionProfile.values) {
      for (final mode in ['light', 'dark']) {
        for (final gradient in [false, true]) {
          for (final scale in [1.0, 1.6]) {
            final label =
                '${profile.name}/$mode/${gradient ? 'gradient' : 'flat'}/×$scale';
            testWidgets(label, (tester) async {
              final h = await openCapture(
                tester,
                language: 'th',
                themeMode: mode,
                fontScale: scale,
                prefs: {
                  'settings.visionProfile': profile.name,
                  'settings.gradientTheme': gradient,
                },
              );
              await aimAt(tester, h, (
                0x9A,
                0xCD,
                0x32,
              )); // เขียวอมเหลือง ชื่อยาว
              expect(tester.takeException(), isNull);
              expect(find.byKey(_banner), findsOneWidget);
              expect(find.byKey(_switch), findsOneWidget);

              // ป้ายและสวิตช์อยู่ในจอทั้งหมด ไม่ทับปุ่มถ่าย
              final screen = tester.getRect(find.byType(Scaffold).last);
              final banner = tester.getRect(find.byKey(_banner));
              final shutter = tester.getRect(
                find.byKey(const Key('shutterButton')),
              );
              expect(screen.contains(banner.topLeft), isTrue);
              expect(screen.contains(banner.bottomRight), isTrue);
              expect(banner.overlaps(shutter), isFalse);

              // ตัวอักษรบนป้ายตัดกับพื้นป้ายอย่างน้อย 4.5:1
              final t = tester.element(find.byKey(_banner)).tokens;
              expect(
                contrastRatioOf(t.textPrimary, t.surface),
                greaterThanOrEqualTo(4.5),
              );
            });
          }
        }
      }
    }
  });
}
