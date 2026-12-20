// ฟีเจอร์ทดลอง: ล็อกไฟจราจรแบบสดบนหน้าจราจร (ตั้งค่า, ตัวควบคุม, overlay)
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/traffic/application/live_traffic_lock_controller.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_lock_tracker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'helpers.dart';
import 'live_frames.dart';

const _redProbs = [0.02, 0.95, 0.02, 0.01];

/// ไม่จำกัดอัตราเฟรมในเทสต์หน้าจอ (ส่งเฟรมเองทีละเฟรม)
final _noThrottle = trafficLockConfigProvider.overrideWithValue(
  const TrafficLockConfig(minFrameInterval: Duration.zero),
);

Future<Harness> openTraffic(
  WidgetTester tester, {
  bool lock = true,
  bool voice = true,
  FakeTrafficModel? model,
  bool withModel = true,
  Map<String, Object> prefs = const {},
  String language = 'en',
}) => openCapture(
  tester,
  path: '/traffic',
  language: language,
  trafficModel: withModel ? (model ?? FakeTrafficModel(_redProbs)) : null,
  prefs: {
    'settings.liveTrafficLock': lock,
    'settings.liveTrafficLockVoice': voice,
    ...prefs,
  },
  extraOverrides: [_noThrottle],
);

/// ดวงไฟแดงสว่างเต็มกรอบ (ตัววิเคราะห์สีเดิมเห็นเป็นไฟแดง)
LiveFrame redLamp() => solidFrame(255, 20, 20);

/// พื้นสีน้ำเงิน (ตัววิเคราะห์สีเดิมไม่เห็นไฟสีใด)
LiveFrame blueSky() => solidFrame(40, 90, 230);

Future<void> emit(WidgetTester tester, Harness h, LiveFrame f, int n) async {
  for (var i = 0; i < n; i++) {
    h.cameras.last.emit(f);
  }
  await tester.pumpAndSettle();
}

List<String> recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

void main() {
  group('การตั้งค่า', () {
    test(
      'ค่าเริ่มต้นปิด (เสียงประกาศเปิดไว้ เผื่อผู้ใช้เปิดฟีเจอร์)',
      () async {
        const d = AppSettings();
        expect(d.liveTrafficLock, isFalse);
        expect(d.liveTrafficLockVoice, isTrue);
        final store = await makeSettingsStore();
        expect(store.load().liveTrafficLock, isFalse);
        expect(store.load().liveTrafficLockVoice, isTrue);
      },
    );

    test('บันทึกแล้วเปิดแอปใหม่ ค่ายังอยู่', () async {
      final store = await makeSettingsStore();
      await store.save(
        const AppSettings(liveTrafficLock: true, liveTrafficLockVoice: false),
      );
      final reopened = await makeSettingsStore(reset: false);
      final s = reopened.load();
      expect(s.liveTrafficLock, isTrue);
      expect(s.liveTrafficLockVoice, isFalse);
      expect(
        s,
        const AppSettings(liveTrafficLock: true, liveTrafficLockVoice: false),
      );
    });

    testWidgets(
      'หน้าตั้งค่า: สวิตช์ + ป้ายทดลอง + คำเตือน แล้วเปิดสวิตช์เสียงย่อยได้',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2220);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final c = await makeContainer(prefs: {'settings.language': 'en'});
        addTearDown(c.dispose);
        await tester.pumpWidget(buildApp(c));
        await tester.pumpAndSettle();
        c.read(appRouterProvider).push('/settings');
        await tester.pumpAndSettle();

        final sw = find.byKey(const Key('liveTrafficLockSwitch'));
        await tester.scrollUntilVisible(
          find.byKey(const Key('liveTrafficLockWarning')),
          200,
          scrollable: find
              .descendant(
                of: find.byKey(const Key('settingsList')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Experimental features'), findsOneWidget);
        expect(find.text('Live traffic light lock'), findsOneWidget);
        expect(find.byKey(const Key('liveTrafficLockBadge')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('liveTrafficLockBadge')),
            matching: find.text('Experimental'),
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            'Never rely on it instead of looking at the real',
          ),
          findsOneWidget,
        );
        expect(tester.widget<SwitchListTile>(sw).value, isFalse);
        expect(
          find.byKey(const Key('liveTrafficLockVoiceSwitch')),
          findsNothing,
        );

        await tester.tap(sw);
        await tester.pumpAndSettle();
        expect(c.read(settingsProvider).liveTrafficLock, isTrue);
        expect(c.read(settingsStoreProvider).load().liveTrafficLock, isTrue);

        final voice = find.byKey(const Key('liveTrafficLockVoiceSwitch'));
        await tester.ensureVisible(voice);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(voice).value, isTrue);
        await tester.tap(voice);
        await tester.pumpAndSettle();
        expect(
          c.read(settingsStoreProvider).load().liveTrafficLockVoice,
          isFalse,
        );
      },
    );

    testWidgets('หน้าตั้งค่าภาษาไทย: ข้อความไทยครบ', (tester) async {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await makeContainer(
        prefs: {'settings.language': 'th', 'settings.liveTrafficLock': true},
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/settings');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('liveTrafficLockVoiceSwitch')),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('settingsList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('ฟีเจอร์ทดลอง'), findsOneWidget);
      expect(find.text('ล็อกไฟจราจรแบบสด'), findsOneWidget);
      expect(find.text('ทดลอง'), findsOneWidget);
      expect(
        find.textContaining('ห้ามใช้แทนการมองสัญญาณไฟจริง'),
        findsOneWidget,
      );
      expect(find.text('ประกาศไฟที่ล็อกได้ด้วยเสียง'), findsOneWidget);
    });
  });

  group('หน้าจราจร', () {
    testWidgets('ปิดอยู่ (ค่าเริ่มต้น): ไม่สตรีมเฟรม ไม่มี overlay', (
      tester,
    ) async {
      final model = FakeTrafficModel(_redProbs);
      final h = await openTraffic(tester, lock: false, model: model);
      expect(h.cameras.single.streaming, isFalse);
      expect(find.byKey(const Key('trafficLockOverlay')), findsNothing);
      expect(model.calls, 0);
    });

    testWidgets(
      'เปิดอยู่: ค้นหา → ไฟแดงครบ 3 เฟรม ล็อก บอกชื่อ + คำสั่ง + ไอคอน + รูปทรง + ColorSym',
      (tester) async {
        final haptics = recordHaptics(tester);
        final h = await openTraffic(tester);
        expect(h.cameras.single.streaming, isTrue);
        expect(find.byKey(const Key('trafficLockSearching')), findsOneWidget);

        await emit(tester, h, redLamp(), 2);
        expect(find.byKey(const Key('trafficLockSearching')), findsOneWidget);
        expect(h.tts.spoken, isEmpty);

        await emit(tester, h, redLamp(), 1);
        expect(textOf(tester, 'trafficLockText'), 'Locked: Red light');
        expect(textOf(tester, 'trafficLockAction'), 'STOP');
        expect(find.byKey(const Key('trafficLockIcon_red')), findsOneWidget);
        expect(find.byKey(const Key('trafficLockShape_red')), findsOneWidget);
        expect(find.byKey(const Key('trafficLockBadge')), findsOneWidget);
        expect(find.byKey(const Key('trafficLockRing')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('trafficLockCard')),
            matching: find.byType(ColorSymSymbol),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(RegExp('Live lock: Red light. STOP')),
          findsOneWidget,
        );
        // พูดครั้งเดียว พร้อมเตือนให้ดูสัญญาณจริง
        expect(h.tts.spoken, hasLength(1));
        expect(h.tts.spoken.single.text, contains('Red light'));
        expect(h.tts.spoken.single.text, contains('real signal'));
        expect(haptics, contains('HapticFeedbackType.lightImpact'));

        // ยังล็อกอยู่: ไม่พูดซ้ำ ไม่สั่นซ้ำ
        final hapticCount = haptics.length;
        await emit(tester, h, redLamp(), 10);
        expect(h.tts.spoken, hasLength(1));
        expect(haptics.length, hapticCount);
      },
    );

    testWidgets('ภาษาไทย: บอก "ไฟแดง" และพูดเป็นภาษาไทย', (tester) async {
      final h = await openTraffic(tester, language: 'th');
      await emit(tester, h, redLamp(), 3);
      expect(textOf(tester, 'trafficLockText'), contains('ไฟแดง'));
      expect(h.tts.spoken.single.lang, 'th');
      expect(h.tts.spoken.single.text, contains('ไฟแดง'));
    });

    testWidgets('ปิดเสียงประกาศ: ล็อกได้แต่ไม่พูด', (tester) async {
      final h = await openTraffic(tester, voice: false);
      await emit(tester, h, redLamp(), 3);
      expect(find.byKey(const Key('trafficLockText')), findsOneWidget);
      expect(h.tts.spoken, isEmpty);
    });

    testWidgets('สีในกรอบไม่ตรงกับโมเดล: แสดงไม่แน่ใจ ไม่มีคำสั่ง และไม่พูด', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      await emit(tester, h, blueSky(), 5);
      expect(find.byKey(const Key('trafficLockUnsure')), findsOneWidget);
      expect(textOf(tester, 'trafficLockText'), 'Maybe: Red light');
      expect(find.byKey(const Key('trafficLockAction')), findsNothing);
      expect(find.byKey(const Key('trafficLockIcon_unknown')), findsOneWidget);
      expect(find.byKey(const Key('trafficUnsureBadge')), findsOneWidget);
      expect(h.tts.spoken, isEmpty);
    });

    testWidgets('ไม่พบไฟต่อเนื่อง: ปลดล็อกกลับไปค้นหา', (tester) async {
      final model = FakeTrafficModel(_redProbs);
      final h = await openTraffic(tester, model: model);
      await emit(tester, h, redLamp(), 3);
      expect(find.byKey(const Key('trafficLockText')), findsOneWidget);
      model.probabilities = [0.01, 0.02, 0.01, 0.96];
      await emit(tester, h, redLamp(), 4);
      expect(find.byKey(const Key('trafficLockSearching')), findsOneWidget);
      expect(find.byKey(const Key('trafficLockRing')), findsNothing);
    });

    testWidgets('ลดการเคลื่อนไหว: กรอบล็อกไม่มี animation', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final h = await openTraffic(tester);
      for (var i = 0; i < 3; i++) {
        h.cameras.last.emit(redLamp());
      }
      await tester.pump();
      expect(find.byKey(const Key('trafficLockRing')), findsOneWidget);
      expect(find.byKey(const Key('trafficLockRingAnimated')), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('ปกติ: กรอบหดเข้าหาเป้าครั้งเดียวแล้วหยุด (ไม่วนซ้ำ)', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      for (var i = 0; i < 3; i++) {
        h.cameras.last.emit(redLamp());
      }
      await tester.pump();
      expect(find.byKey(const Key('trafficLockRingAnimated')), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('โหลดโมเดลไม่ได้: แจ้งว่าใช้ไม่ได้ ยังถ่ายภาพได้', (
      tester,
    ) async {
      final h = await openTraffic(tester, withModel: false);
      expect(find.byKey(const Key('trafficLockUnavailable')), findsOneWidget);
      expect(h.cameras.single.streaming, isFalse);
      expect(find.byKey(const Key('shutterButton')), findsOneWidget);
    });

    testWidgets('กดถ่าย: หยุดสตรีมก่อนถ่ายเสมอ', (tester) async {
      final h = await openTraffic(tester);
      final camera = h.cameras.single;
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
      expect(camera.streamingAtShutter, [false]);
    });

    testWidgets('ปิดในตั้งค่าระหว่างเปิดหน้าอยู่: หยุดสตรีมและซ่อน overlay', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      expect(h.cameras.single.streaming, isTrue);
      await h.container
          .read(settingsProvider.notifier)
          .setLiveTrafficLock(false);
      await tester.pumpAndSettle();
      expect(h.cameras.single.streaming, isFalse);
      expect(find.byKey(const Key('trafficLockOverlay')), findsNothing);
    });

    for (final (name, prefs) in [
      for (final p in VisionProfile.values)
        (p.name, <String, Object>{'settings.visionProfile': p.name}),
      ('dark', <String, Object>{'settings.themeMode': 'dark'}),
      ('gradient', <String, Object>{'settings.gradientTheme': true}),
      (
        'gradient-dark',
        <String, Object>{
          'settings.gradientTheme': true,
          'settings.themeMode': 'dark',
        },
      ),
    ]) {
      testWidgets('ธีม $name: ข้อความ + ไอคอน + ColorSym แสดงครบ', (
        tester,
      ) async {
        final h = await openTraffic(tester, prefs: prefs);
        await emit(tester, h, redLamp(), 3);
        expect(textOf(tester, 'trafficLockText'), 'Locked: Red light');
        expect(find.byKey(const Key('trafficLockIcon_red')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('trafficLockCard')),
            matching: find.byType(ColorSymSymbol),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('ตัวควบคุม (จำกัดอัตราเฟรม)', () {
    testWidgets(
      'รันโมเดลไม่เกิน 1 ครั้งต่อ 300 ms ทิ้งเฟรมระหว่างนั้น ไม่ต่อคิว',
      (tester) async {
        var now = Duration.zero;
        final model = FakeTrafficModel(_redProbs);
        final controller = LiveTrafficLockController(
          loadModel: () async => model,
          now: () => now,
        );
        addTearDown(controller.dispose);
        final camera = FakeCamera();
        await camera.initialize();
        await controller.start(camera);
        expect(controller.value.status, LiveTrafficLockStatus.running);

        // กล้องส่ง 30 เฟรม/วินาที เป็นเวลา 2 วินาที
        for (var i = 0; i < 60; i++) {
          camera.emit(redLamp());
          now += const Duration(microseconds: 33333);
        }
        expect(controller.processedFrames, inInclusiveRange(6, 7));
        expect(model.calls, controller.processedFrames);
        expect(controller.value.lock.signal, isNotNull);

        await controller.stop();
        expect(camera.streaming, isFalse);
        expect(controller.value.lock.isLocked, isFalse);
      },
    );

    test('ภาพจากเฟรมสดตั้งตรงและไม่แก้ไขเฟรมเดิม', () {
      // เฟรมดิบ 8x4 หมุน 90 องศา: ครึ่งบนของภาพดิบแดง ครึ่งล่างน้ำเงิน
      final frame = bgraFrame(
        8,
        4,
        (x, y) => x < 4 ? (255, 0, 0) : (0, 0, 255),
        rotation: 90,
      );
      final before = List<int>.of(frame.planes.single.bytes);
      final image = liveFrameToImage(frame, size: 4)!;
      expect(image.width, 4);
      expect(image.height, 4);
      // หมุนตามเข็ม 90°: ซ้ายของภาพดิบ (แดง) กลายเป็นด้านบน
      expect(image.getPixel(1, 0).r, 255);
      expect(image.getPixel(1, 3).b, 255);
      expect(frame.planes.single.bytes, before);
    });
  });
}
