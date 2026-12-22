// Microinteraction: ปุ่มถ่าย, ตัวบอกซูม, การ์ดผล, สวิตช์ เปิด/ปิด, แบนเนอร์ข้อผิดพลาด,
// Orb ตามสถานะ, skeleton ระหว่างโหลด และเส้นทาง "ลดการเคลื่อนไหว"
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/accessibility/tts_service.dart';
import 'package:colorsense_ai/core/api/online_ai_client.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/orb/cs_orb.dart';
import 'package:colorsense_ai/core/orb/orb_state.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/ui/appear.dart';
import 'package:colorsense_ai/core/ui/motion.dart';
import 'package:colorsense_ai/core/ui/shutter_flash.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'helpers.dart';

/// บันทึกคำสั่ง haptic ที่ส่งไปยังระบบ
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

void reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

double shutterScale(WidgetTester tester) => tester
    .widget<AnimatedScale>(
      find.descendant(
        of: find.byKey(const Key('shutterPressScale')),
        matching: find.byType(AnimatedScale),
      ),
    )
    .scale;

double zoomIndicatorOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(find.byKey(const Key('zoomIndicator')))
    .opacity;

/// ค่าความทึบของ [Appear] ตัวแรกที่ครอบ [of]
double appearOpacity(WidgetTester tester, Finder of) {
  final appear = find.ancestor(of: of, matching: find.byType(Appear)).first;
  return tester
      .widget<FadeTransition>(
        find
            .descendant(of: appear, matching: find.byType(FadeTransition))
            .first,
      )
      .opacity
      .value;
}

Future<SettingsOpen> openSettingsEn(WidgetTester tester, {FakeTts? tts}) async {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final c = await makeContainer(prefs: {'settings.language': 'en'}, tts: tts);
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).push('/settings');
  await tester.pumpAndSettle();
  return SettingsOpen(tts ?? FakeTts());
}

class SettingsOpen {
  SettingsOpen(this.tts);
  final FakeTts tts;
}

Finder inTile(String key, String text) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

/// เลื่อนหน้าตั้งค่าจนเห็น [key] กลางจอ
Future<Finder> showInSettings(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  final page = find
      .descendant(
        of: find.byKey(const Key('settingsList')),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(target, 200, scrollable: page);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  return target;
}

void main() {
  group('ปุ่มถ่ายภาพ', () {
    testWidgets('กดค้างแล้วย่อเหลือ 0.92 ปล่อยแล้วคืนขนาด', (tester) async {
      await openCapture(tester);
      expect(shutterScale(tester), 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('shutterButton'))),
      );
      await tester.pump();
      expect(shutterScale(tester), 0.92);
      await tester.pump(Motion.fast);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(shutterScale(tester), 1);
    });

    testWidgets('กดถ่าย: สั่นแบบ lightImpact แล้วได้ภาพ', (tester) async {
      await openCapture(tester);
      final haptics = recordHaptics(tester);
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
      expect(haptics, contains('HapticFeedbackType.lightImpact'));
      expect(find.byKey(const Key('analysisResult')), findsOneWidget);
    });

    for (final themeId in ['normal_light', 'normal_dark']) {
      testWidgets('แสงแฟลชวาบแล้วจางหายเอง ($themeId)', (tester) async {
        final theme = buildAppTheme(loadTestThemes().byId(themeId));
        Widget app(int trigger) => MaterialApp(
          theme: theme,
          home: Scaffold(body: ShutterFlash(trigger: trigger)),
        );
        await tester.pumpWidget(app(0));
        expect(find.byKey(const Key('shutterFlash')), findsNothing);

        await tester.pumpWidget(app(1));
        await tester.pump(const Duration(milliseconds: 20));
        final box = tester.widget<ColoredBox>(
          find.descendant(
            of: find.byKey(const Key('shutterFlash')),
            matching: find.byType(ColoredBox),
          ),
        );
        expect(box.color.a, greaterThan(0.5));
        // แฟลชต้องสว่าง ทั้งธีมสว่างและธีมมืด
        expect(box.color.computeLuminance(), greaterThan(0.5));

        await tester.pumpAndSettle();
        expect(find.byKey(const Key('shutterFlash')), findsNothing);
      });
    }
  });

  group('ตัวบอกระดับซูม', () {
    testWidgets('แสดงขณะซูม ค่าเปลี่ยนตาม แล้วจางหายหลัง ~1.5 วินาที', (
      tester,
    ) async {
      await openCapture(tester);
      expect(zoomIndicatorOpacity(tester), 0);
      await openZoomSlider(tester);

      await tester.drag(
        find.byKey(const Key('zoomSlider')),
        const Offset(600, 0),
      );
      await tester.pump();
      expect(zoomIndicatorOpacity(tester), 1);
      await tester.pump(Motion.medium);
      expect(
        find.descendant(
          of: find.byKey(const Key('zoomIndicator')),
          matching: find.text('4.0x'),
        ),
        findsOneWidget,
      );

      // ยังไม่ถึงเวลา: ยังแสดงอยู่
      await tester.pump(const Duration(milliseconds: 1000));
      expect(zoomIndicatorOpacity(tester), 1);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(zoomIndicatorOpacity(tester), 0);
      // แถบซูมด้านล่างยังบอกค่าเสมอ
      expect(textOf(tester, 'zoomValueText'), '4.0x');
    });
  });

  group('การ์ดผลลัพธ์', () {
    testWidgets('เลื่อนขึ้น + ค่อย ๆ ชัด แล้วแสดงชื่อสีพร้อม ColorSym ครบ', (
      tester,
    ) async {
      await openCapture(tester);
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final result = find.byKey(const Key('analysisResult'));
      expect(result, findsOneWidget);
      expect(appearOpacity(tester, result), lessThan(1));

      await tester.pumpAndSettle();
      expect(appearOpacity(tester, result), 1);
      expect(
        find.descendant(of: result, matching: find.byType(ColorSymSymbol)),
        findsWidgets,
      );
    });
  });

  group('ลดการเคลื่อนไหว (disableAnimations)', () {
    testWidgets('ไม่มี animation: การ์ด ซูม ปุ่มถ่าย และแฟลช', (tester) async {
      reduceMotion(tester);
      await openCapture(tester);

      // ปุ่มถ่ายย่อทันที (duration 0)
      final scale = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byKey(const Key('shutterPressScale')),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scale.duration, Duration.zero);

      // ตัวบอกซูมแสดง/ซ่อนทันที
      await openZoomSlider(tester);
      await tester.drag(
        find.byKey(const Key('zoomSlider')),
        const Offset(600, 0),
      );
      await tester.pump();
      expect(
        tester
            .widget<AnimatedOpacity>(find.byKey(const Key('zoomIndicator')))
            .duration,
        Duration.zero,
      );
      await tester.pump(Motion.zoomIndicatorHold);
      await tester.pump();
      expect(zoomIndicatorOpacity(tester), 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      // กดถ่าย: ไม่วาบ การ์ดผลแสดงเต็มทันทีในเฟรมแรก
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pump();
      expect(find.byKey(const Key('shutterFlash')), findsNothing);
      await tester.pump();
      await tester.pump();
      final result = find.byKey(const Key('analysisResult'));
      expect(result, findsOneWidget);
      expect(appearOpacity(tester, result), 1);
    });

    testWidgets('สวิตช์และแบนเนอร์ไม่มี animation ค้าง', (tester) async {
      reduceMotion(tester);
      await openSettingsEn(
        tester,
        tts: FakeTts(failure: SpeakOutcome.noEngine),
      );
      await tester.tap(await showInSettings(tester, 'autoSpeakSwitch'));
      await tester.pump();
      // ป้ายเปลี่ยนทันทีและไม่เด้ง (สวิตช์ของ Material เลื่อนหัวเองตามปกติ)
      expect(inTile('autoSpeakSwitch', 'OFF'), findsOneWidget);
      final label = find.descendant(
        of: find.byKey(const Key('autoSpeakSwitch')),
        matching: find.byKey(const Key('onOffLabel')),
      );
      expect(tester.widget<ScaleTransition>(label).scale.value, 1);
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.widget<ScaleTransition>(label).scale.value, 1);

      await tester.tap(await showInSettings(tester, 'testSpeechButton'));
      await tester.pump();
      await tester.pump();
      final banner = find.byKey(const Key('errorBanner'));
      expect(banner, findsOneWidget);
      expect(
        tester
            .widget<FadeTransition>(
              find
                  .descendant(of: banner, matching: find.byType(FadeTransition))
                  .first,
            )
            .opacity
            .value,
        1,
      );
    });
  });

  group('สวิตช์', () {
    testWidgets('มีป้าย ON/OFF เป็นข้อความ สลับแล้วเด้งและสั่นเบา ๆ', (
      tester,
    ) async {
      await openSettingsEn(tester);
      final haptics = recordHaptics(tester);
      await showInSettings(tester, 'autoSpeakSwitch');
      expect(inTile('autoSpeakSwitch', 'ON'), findsOneWidget);

      await tester.tap(await showInSettings(tester, 'autoSpeakSwitch'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final label = find.descendant(
        of: find.byKey(const Key('autoSpeakSwitch')),
        matching: find.byKey(const Key('onOffLabel')),
      );
      expect(tester.widget<ScaleTransition>(label).scale.value, greaterThan(1));
      expect(haptics, contains('HapticFeedbackType.selectionClick'));

      await tester.pumpAndSettle();
      expect(tester.widget<ScaleTransition>(label).scale.value, 1);
      expect(inTile('autoSpeakSwitch', 'OFF'), findsOneWidget);

      await showInSettings(tester, 'metricsSwitch');
      expect(inTile('metricsSwitch', 'OFF'), findsOneWidget);
    });

    testWidgets('ภาษาไทยแสดง เปิด/ปิด', (tester) async {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await makeContainer(prefs: {'settings.language': 'th'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/settings');
      await tester.pumpAndSettle();
      await showInSettings(tester, 'autoSpeakSwitch');
      expect(inTile('autoSpeakSwitch', 'เปิด'), findsOneWidget);
      await showInSettings(tester, 'metricsSwitch');
      expect(inTile('metricsSwitch', 'ปิด'), findsOneWidget);
    });
  });

  group('แบนเนอร์ข้อผิดพลาด', () {
    testWidgets(
      'ไม่มีเสียงอ่าน: แบนเนอร์เลื่อนลงมาพร้อมไอคอน ข้อความ และปิดได้',
      (tester) async {
        await openSettingsEn(
          tester,
          tts: FakeTts(failure: SpeakOutcome.noEngine),
        );
        await tester.tap(await showInSettings(tester, 'testSpeechButton'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        final banner = find.byKey(const Key('errorBanner'));
        expect(banner, findsOneWidget);
        final slide = tester.widget<SlideTransition>(
          find
              .descendant(of: banner, matching: find.byType(SlideTransition))
              .first,
        );
        expect(
          slide.position.value.dy,
          lessThan(0),
          reason: 'เลื่อนลงจากด้านบน',
        );

        await tester.pumpAndSettle();
        expect(slide.position.value, Offset.zero);
        expect(
          find.descendant(
            of: banner,
            matching: find.byIcon(Icons.record_voice_over_outlined),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: banner,
            matching: find.byKey(const Key('voiceHelpTitle')),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('thaiVoiceDismiss')));
        await tester.pumpAndSettle();
        expect(banner, findsNothing);
      },
    );
  });

  group('Orb', () {
    testWidgets('ทุกสถานะ (ยกเว้น idle) มีข้อความและไอคอนกำกับ', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await makeContainer(prefs: {'settings.language': 'en'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      expect(find.byKey(const Key('orbIcon_idle')), findsOneWidget);
      for (final s in [
        OrbState.listening,
        OrbState.processing,
        OrbState.speaking,
        OrbState.error,
      ]) {
        c.read(orbActivityProvider.notifier).set(s);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final bubble = find.byKey(const Key('orbBubble'));
        expect(
          find.descendant(
            of: bubble,
            matching: find.text(orbStateLabel(l10n, s)),
          ),
          findsOneWidget,
          reason: '$s',
        );
        expect(
          find.descendant(of: bubble, matching: find.byIcon(orbStateIcon(s))),
          findsOneWidget,
        );
        expect(find.byKey(Key('orbIcon_${s.name}')), findsOneWidget);
      }
      // กลับเป็น idle แล้ว animation หยุด (pumpAndSettle จบได้)
      c.read(orbActivityProvider.notifier).clear();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('orbBubble')), findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('Skeleton ระหว่างโหลด', () {
    testWidgets('รอ Online AI: แสดง skeleton + ข้อความ ไม่ใช่วงหมุน', (
      tester,
    ) async {
      await openCapture(
        tester,
        prefs: {
          'settings.aiMode': 'online',
          'settings.onlineImageConsent': true,
        },
        extraOverrides: [
          onlineAiClientProvider.overrideWithValue(FakeOnlineAiClient.hang()),
          onlineAiConfigProvider.overrideWithValue(testOnlineConfig),
        ],
      );
      await tester.tap(find.byKey(const Key('galleryButton')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final loading = find.byKey(const Key('onlineLoading'));
      expect(loading, findsOneWidget);
      expect(
        find.descendant(
          of: loading,
          matching: find.byKey(const Key('skeleton')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: loading,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: loading, matching: find.byType(Text)),
        findsOneWidget,
        reason: 'มีข้อความบอกว่ากำลังโหลด',
      );
      // ปล่อยให้หมดเวลา แล้วกลับเป็นผลออฟไลน์ (skeleton หายไป)
      await tester.pump(onlineAiTimeout + const Duration(milliseconds: 100));
      await tester.pump();
      expect(loading, findsNothing);
    });
  });
}
