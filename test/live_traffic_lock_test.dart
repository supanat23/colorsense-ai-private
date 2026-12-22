// ฟีเจอร์ทดลอง: ล็อกไฟจราจรแบบสดบนหน้าจราจร (ตั้งค่า, ตัวควบคุม, overlay)
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/traffic/application/live_traffic_lock_controller.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_frame_worker.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_lock_tracker.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_signal_classifier.dart';
import 'package:colorsense_ai/features/traffic/presentation/live_traffic_lock_overlay.dart';
import 'package:colorsense_ai/core/device/live_frame_feature.dart';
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
        await openExperimental(tester);

        final sw = find.byKey(const Key('liveTrafficLockSwitch'));
        // หัวข้อก่อน: ส่วนฟีเจอร์ทดลองยาวขึ้น เลื่อนไปถึงคำเตือนแล้วหัวข้ออาจหลุดจาก cache
        await tester.scrollUntilVisible(
          find.text('Experimental features'),
          200,
          scrollable: find
              .descendant(
                of: find.byKey(const Key('settingsList')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(find.text('Experimental features'), findsOneWidget);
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
        // เลื่อนทีละ 200 อาจเลยสวิตช์ขึ้นไป (มีรายการต่อท้ายส่วนนี้แล้ว) จึงเลื่อนกลับให้เห็นสวิตช์
        await tester.ensureVisible(sw);
        await tester.pumpAndSettle();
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

        await tester.ensureVisible(sw);
        await tester.pumpAndSettle();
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
      await openExperimental(tester);
      await tester.scrollUntilVisible(
        find.text('ฟีเจอร์ทดลอง'),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('settingsList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('ฟีเจอร์ทดลอง'), findsOneWidget);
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
      await tester.ensureVisible(
        find.byKey(const Key('liveTrafficLockSwitch')),
      );
      await tester.pumpAndSettle();
      expect(find.text('ล็อกไฟจราจรแบบสด'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('liveTrafficLockBadge')),
          matching: find.text('ทดลอง'),
        ),
        findsOneWidget,
      );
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
      'รันโมเดลไม่เกิน 1 ครั้งต่อ 150 ms ทิ้งเฟรมระหว่างนั้น ไม่ต่อคิว',
      (tester) async {
        var now = Duration.zero;
        final model = FakeTrafficModel(_redProbs);
        final controller = LiveTrafficLockController(
          loadAnalyzer: () async => InlineTrafficFrameAnalyzer(model),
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
        expect(controller.processedFrames, inInclusiveRange(12, 13));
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

  group('ซูมและไฮไลต์เมื่อล็อก (ตัวควบคุม)', () {
    Future<
      (
        LiveTrafficLockController,
        FakeCamera,
        FakeZoomHost,
        FakeTrafficModel,
        _AimRecorder,
      )
    >
    started() async {
      final model = FakeTrafficModel(_redProbs);
      final recorder = _AimRecorder(InlineTrafficFrameAnalyzer(model));
      final controller = LiveTrafficLockController(
        loadAnalyzer: () async => recorder,
        config: const TrafficLockConfig(minFrameInterval: Duration.zero),
      );
      addTearDown(controller.dispose);
      final camera = FakeCamera();
      await camera.initialize();
      final host = FakeZoomHost();
      await controller.start(camera, zoom: host);
      return (controller, camera, host, model, recorder);
    }

    test('ล็อก → ขอซูม 2 เท่าครั้งเดียว, ปลดล็อก → ซูมกลับระดับเดิม', () async {
      final (c, camera, host, model, _) = await started();
      for (var i = 0; i < 2; i++) {
        camera.emit(redLamp());
      }
      expect(host.requests, isEmpty);
      camera.emit(redLamp());
      expect(c.value.lock.isLocked, isTrue);
      expect(host.requests, [2.0]);
      expect(c.value.zoomedIn, isTrue);
      // ยังล็อกอยู่: ไม่ขอซ้ำ
      for (var i = 0; i < 5; i++) {
        camera.emit(redLamp());
      }
      expect(host.requests, [2.0]);

      model.probabilities = [0.01, 0.02, 0.01, 0.96];
      for (var i = 0; i < 4; i++) {
        camera.emit(redLamp());
      }
      expect(c.value.lock.isLocked, isFalse);
      expect(host.requests, [2.0, 1.0]);
      expect(c.value.zoomedIn, isFalse);
      expect(c.value.target, isNull);
    });

    test('ผู้ใช้ซูมเองระหว่างล็อก: ปลดล็อกแล้วไม่ซูมคืนทับ', () async {
      final (c, camera, host, model, _) = await started();
      for (var i = 0; i < 3; i++) {
        camera.emit(redLamp());
      }
      expect(host.requests, [2.0]);
      host.manualZoomCount++;
      host.zoom = 3.2;
      camera.emit(redLamp());
      expect(c.value.zoomedIn, isFalse);
      model.probabilities = [0.01, 0.02, 0.01, 0.96];
      for (var i = 0; i < 4; i++) {
        camera.emit(redLamp());
      }
      expect(host.requests, [2.0]);
      expect(host.zoom, 3.2);
    });

    test('กรอบตรวจสีขยายตามซูมที่ทำ (ครอบส่วนเดิมของฉาก)', () async {
      final (_, camera, host, _, recorder) = await started();
      for (var i = 0; i < 3; i++) {
        camera.emit(redLamp());
      }
      expect(recorder.aims.last, closeTo(0.18, 1e-9));
      // กล้องซูมไปครึ่งทาง แล้วถึงเป้า
      host.zoom = 1.5;
      camera.emit(redLamp());
      expect(recorder.aims.last, closeTo(0.27, 1e-9));
      host.zoom = 2.0;
      camera.emit(redLamp());
      expect(recorder.aims.last, closeTo(0.36, 1e-9));
    });

    test('หาดวงไฟเจอ: ไฮไลต์ที่ดวงไฟ ซูมน้อยลงพอให้ยังอยู่ในจอ', () async {
      final (c, camera, host, _, _) = await started();
      final frame = lampFrame(0.66, 0.45);
      for (var i = 0; i < 3; i++) {
        camera.emit(frame);
      }
      final target = c.value.target!;
      expect(target.located, isTrue);
      expect(target.cx, closeTo(0.66, 0.03));
      expect(target.cy, closeTo(0.45, 0.03));
      expect(target.aspect, closeTo(0.75, 1e-9));
      expect(host.requests.single, closeTo(lockZoomFactor(target), 1e-9));
      expect(host.requests.single, lessThan(2.0));
    });

    test(
      'หาดวงไฟไม่เจอ (ทั้งภาพสีเดียว): ไฮไลต์ที่กรอบเล็ง ไม่เดาตำแหน่ง',
      () async {
        final (c, camera, host, _, _) = await started();
        for (var i = 0; i < 3; i++) {
          camera.emit(blueSky());
        }
        final target = c.value.target!;
        expect(target.located, isFalse);
        expect((target.cx, target.cy), (0.5, 0.5));
        expect(host.requests, [2.0]);
      },
    );

    test('ตำแหน่งดวงไฟนิ่ง: ขยับเล็กน้อยเฉลี่ย ไม่กระโดดตาม noise', () async {
      final (c, camera, _, _, _) = await started();
      for (var i = 0; i < 3; i++) {
        camera.emit(lampFrame(0.60, 0.45));
      }
      final first = c.value.target!.cx;
      camera.emit(lampFrame(0.64, 0.45));
      final moved = c.value.target!.cx;
      // ขยับไปครึ่งทาง (EMA) ไม่ใช่กระโดดไปทั้งหมด
      expect(moved, greaterThan(first));
      expect(moved, lessThan(0.63));
    });

    test('ไม่มีกล้องให้ซูม (zoom host เป็น null): ล็อกได้ตามปกติ', () async {
      final model = FakeTrafficModel(_redProbs);
      final c = LiveTrafficLockController(
        loadAnalyzer: () async => InlineTrafficFrameAnalyzer(model),
        config: const TrafficLockConfig(minFrameInterval: Duration.zero),
      );
      addTearDown(c.dispose);
      final camera = FakeCamera();
      await camera.initialize();
      await c.start(camera);
      for (var i = 0; i < 3; i++) {
        camera.emit(redLamp());
      }
      expect(c.value.lock.isLocked, isTrue);
      expect(c.value.zoomedIn, isFalse);
    });
  });

  group('ซูมและไฮไลต์บนหน้าจราจร', () {
    testWidgets('ล็อก: กล้องเลื่อนซูมเป็นขั้นเล็ก ๆ แบบ ease ไปที่ 2 เท่า', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      final camera = h.cameras.single;
      for (var i = 0; i < 3; i++) {
        camera.emit(redLamp());
      }
      await tester.pump();
      // ~60 fps ตลอด ~380 ms
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      final calls = camera.zoomCalls;
      expect(calls.length, greaterThanOrEqualTo(10), reason: '$calls');
      expect(calls.last, 2.0);
      for (var i = 1; i < calls.length; i++) {
        expect(calls[i], greaterThanOrEqualTo(calls[i - 1]));
        // ไม่มีขั้นไหนกระโดดเกิน 20% ของระยะทั้งหมด
        expect(calls[i] - calls[i - 1], lessThanOrEqualTo(0.2));
      }
      // ease: ขั้นแรกเล็กกว่าขั้นกลางทาง (ออกตัวนุ่ม)
      final mid = calls.length ~/ 2;
      expect(calls[0] - 1.0, lessThan(calls[mid] - calls[mid - 1]));
      expect(camera.zoom, 2.0);
      // แสดงว่าซูมเข้าหาดวงไฟแล้ว (ข้อความ + ไอคอน)
      expect(find.byKey(const Key('trafficLockZoomed')), findsOneWidget);
      expect(find.text('Zoomed in on the light'), findsOneWidget);
    });

    testWidgets('ปลดล็อก: ซูมออกนุ่ม ๆ กลับระดับเดิม และไฮไลต์จางหาย', (
      tester,
    ) async {
      final model = FakeTrafficModel(_redProbs);
      final h = await openTraffic(tester, model: model);
      final camera = h.cameras.single;
      await emit(tester, h, redLamp(), 3);
      expect(camera.zoom, 2.0);
      final before = camera.zoomCalls.length;

      model.probabilities = [0.01, 0.02, 0.01, 0.96];
      for (var i = 0; i < 4; i++) {
        camera.emit(redLamp());
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      // กลางทาง: วงไฮไลต์ยังอยู่ แต่กำลังจาง (ไม่หายวับ)
      expect(find.byKey(const Key('trafficLockRing')), findsOneWidget);
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byKey(const Key('trafficLockRing')),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, inExclusiveRange(0.0, 1.0));
      expect(camera.zoom, inExclusiveRange(1.0, 2.0));

      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trafficLockRing')), findsNothing);
      expect(camera.zoom, 1.0);
      final out = camera.zoomCalls.sublist(before);
      expect(out.length, greaterThan(2));
      for (var i = 1; i < out.length; i++) {
        expect(out[i], lessThanOrEqualTo(out[i - 1]));
      }
      expect(out.last, 1.0);
    });

    testWidgets('ลดการเคลื่อนไหว: ซูมเข้า/ออกทันทีครั้งเดียว ไม่มี animation', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final model = FakeTrafficModel(_redProbs);
      final h = await openTraffic(tester, model: model);
      final camera = h.cameras.single;
      for (var i = 0; i < 3; i++) {
        camera.emit(redLamp());
      }
      await tester.pump();
      expect(camera.zoomCalls, [2.0]);
      expect(tester.hasRunningAnimations, isFalse);
      expect(
        find.byKey(const Key('trafficLockHighlightLabel')),
        findsOneWidget,
      );

      model.probabilities = [0.01, 0.02, 0.01, 0.96];
      for (var i = 0; i < 4; i++) {
        camera.emit(redLamp());
      }
      await tester.pump();
      expect(camera.zoomCalls, [2.0, 1.0]);
      expect(find.byKey(const Key('trafficLockRing')), findsNothing);
      expect(find.byKey(const Key('trafficLockSearching')), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('ไฮไลต์: ป้ายข้างวงมีข้อความ + ไอคอน + ColorSym', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      await emit(tester, h, redLamp(), 3);
      final label = find.byKey(const Key('trafficLockHighlightLabel'));
      expect(label, findsOneWidget);
      // ทั้งภาพแดง: หาตำแหน่งดวงไฟไม่ได้ จึงบอกว่าอยู่ในกรอบเล็ง
      expect(
        textOf(tester, 'trafficLockHighlightText'),
        'Red light in the aim box',
      );
      expect(
        find.descendant(
          of: label,
          matching: find.byKey(const Key('trafficLockHighlightIcon')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: label, matching: find.byType(ColorSymSymbol)),
        findsOneWidget,
      );
      expect(find.byKey(const Key('trafficLockGlow')), findsOneWidget);
      // วงอยู่กลางพื้นที่ภาพสด (ตรงกรอบเล็ง)
      final area = tester.getRect(find.byKey(const Key('trafficLockOverlay')));
      final ring = tester.getCenter(find.byKey(const Key('trafficLockRing')));
      expect((ring - area.center).distance, lessThan(1));
    });

    testWidgets('ไม่แน่ใจ: ป้ายบอก "อาจเป็น" ไม่มีวงเรืองสี', (tester) async {
      final h = await openTraffic(tester);
      await emit(tester, h, blueSky(), 3);
      expect(textOf(tester, 'trafficLockHighlightText'), 'Maybe: Red light');
      final glow = tester.widget<Container>(
        find.byKey(const Key('trafficLockGlow')),
      );
      expect((glow.decoration! as BoxDecoration).boxShadow, isNull);
    });

    testWidgets('หาดวงไฟเจอนอกกรอบเล็ง: วงไปอยู่ที่ดวงไฟบนจอ แต่ยังไม่แน่ใจ', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      await emit(tester, h, lampFrame(0.62, 0.42), 3);
      // ดวงไฟไม่อยู่ในกรอบเล็ง ตัวตรวจสีจึงไม่ยืนยัน: บอก "อาจเป็น"
      expect(textOf(tester, 'trafficLockHighlightText'), 'Maybe: Red light');
      final area = tester.getRect(find.byKey(const Key('trafficLockOverlay')));
      final expected =
          area.topLeft + coverToScreen(area.size, 0.75, 0.62, 0.42);
      final ring = tester.getCenter(find.byKey(const Key('trafficLockRing')));
      expect((ring - expected).distance, lessThan(12));
      expect((ring - area.center).distance, greaterThan(30));
    });

    testWidgets(
      'หาดวงไฟเจอในกรอบเล็ง: ล็อกแน่ใจ วงอยู่ที่ดวงไฟ ป้ายบอก "ตรงนี้"',
      (tester) async {
        final h = await openTraffic(tester);
        await emit(tester, h, lampFrame(0.55, 0.48), 3);
        expect(textOf(tester, 'trafficLockHighlightText'), 'Red light here');
        expect(find.byKey(const Key('trafficLockBadge')), findsOneWidget);
        final area = tester.getRect(
          find.byKey(const Key('trafficLockOverlay')),
        );
        final expected =
            area.topLeft + coverToScreen(area.size, 0.75, 0.55, 0.48);
        final ring = tester.getCenter(find.byKey(const Key('trafficLockRing')));
        expect((ring - expected).distance, lessThan(12));
      },
    );

    testWidgets('ดวงไฟขยับ: วงเลื่อนตามแบบนุ่มนวล (ไม่กระโดด)', (tester) async {
      final h = await openTraffic(tester);
      await emit(tester, h, lampFrame(0.40, 0.42), 3);
      final start = tester.getCenter(find.byKey(const Key('trafficLockRing')));
      // ย้ายไกล (> 0.15): ตำแหน่งเป้าข้ามไปทันที แต่วงบนจอค่อย ๆ เลื่อน
      h.cameras.last.emit(lampFrame(0.62, 0.42));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final mid = tester.getCenter(find.byKey(const Key('trafficLockRing')));
      await tester.pumpAndSettle();
      final end = tester.getCenter(find.byKey(const Key('trafficLockRing')));
      expect(mid.dx, greaterThan(start.dx + 1));
      expect(mid.dx, lessThan(end.dx - 1));
    });

    testWidgets('ผู้ใช้เลื่อนแถบซูมระหว่างล็อก: ปลดล็อกแล้วไม่ซูมคืน', (
      tester,
    ) async {
      final model = FakeTrafficModel(_redProbs);
      final h = await openTraffic(tester, model: model);
      final camera = h.cameras.single;
      await emit(tester, h, redLamp(), 3);
      expect(camera.zoom, 2.0);
      await openZoomSlider(tester);
      final slider = tester.widget<Slider>(find.byKey(const Key('zoomSlider')));
      slider.onChanged!(3.0);
      await tester.pumpAndSettle();
      expect(camera.zoom, 3.0);
      model.probabilities = [0.01, 0.02, 0.01, 0.96];
      await emit(tester, h, redLamp(), 4);
      expect(find.byKey(const Key('trafficLockSearching')), findsOneWidget);
      expect(camera.zoom, 3.0);
    });

    testWidgets('ล็อก: การ์ดเปลี่ยนจากค้นหาเป็นล็อกแบบ cross-fade', (
      tester,
    ) async {
      final h = await openTraffic(tester);
      for (var i = 0; i < 3; i++) {
        h.cameras.last.emit(redLamp());
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // ระหว่างเปลี่ยน: เนื้อหาเก่าและใหม่อยู่พร้อมกัน (กำลัง fade)
      expect(find.byKey(const Key('trafficLockSearching')), findsOneWidget);
      expect(find.byKey(const Key('trafficLockText')), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trafficLockSearching')), findsNothing);
      expect(find.byKey(const Key('trafficLockText')), findsOneWidget);
    });

    testWidgets('ภาษาไทย: ป้ายไฮไลต์และข้อความซูมเป็นภาษาไทย', (tester) async {
      final h = await openTraffic(tester, language: 'th');
      await emit(tester, h, redLamp(), 3);
      expect(textOf(tester, 'trafficLockHighlightText'), 'ไฟแดง ในกรอบเล็ง');
      expect(find.text('ซูมเข้าหาดวงไฟแล้ว'), findsOneWidget);
    });
  });
}

/// ดวงไฟแดงกลมบนพื้นมืด บนภาพตั้งตรง 240x320 ที่ ([cx], [cy]) (สัดส่วนของภาพเต็ม)
LiveFrame lampFrame(double cx, double cy, {double r = 0.05}) =>
    bgraFrame(240, 320, (x, y) {
      final dx = (x + 0.5) / 240 - cx;
      final dy = ((y + 0.5) / 320 - cy) * 320 / 240;
      return dx * dx + dy * dy <= r * r ? (255, 30, 25) : (35, 35, 40);
    });

/// ซูมของหน้ากล้องปลอม (บันทึกระดับที่ฟีเจอร์ขอ)
class FakeZoomHost implements LiveZoomHost {
  @override
  double zoom = 1;

  @override
  double get minZoom => 1;

  @override
  double get maxZoom => 4;

  @override
  int manualZoomCount = 0;

  final List<double> requests = [];

  @override
  void animateZoomTo(double level) {
    requests.add(level);
    zoom = level.clamp(minZoom, maxZoom);
  }
}

/// บันทึกขนาดกรอบตรวจสีที่ตัวควบคุมส่งให้ตัววิเคราะห์
class _AimRecorder implements TrafficFrameAnalyzer {
  _AimRecorder(this.inner);

  final TrafficFrameAnalyzer inner;
  final List<double> aims = [];

  @override
  Future<TrafficFrameAnalysis?> analyze(
    LiveFrame frame, {
    double aim = TrafficSignalClassifier.aimFraction,
  }) {
    aims.add(aim);
    return inner.analyze(frame, aim: aim);
  }

  @override
  int get lastSubmitMicros => inner.lastSubmitMicros;

  @override
  Future<void> close() => inner.close();
}
