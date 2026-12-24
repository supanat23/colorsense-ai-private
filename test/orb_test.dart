import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/device/speech_input.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/navigation/feature_module.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/orb/cs_orb.dart';
import 'package:colorsense_ai/core/orb/orb_state.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:colorsense_ai/features/history/presentation/history_page.dart';
import 'package:colorsense_ai/features/settings/settings_page.dart';
import 'package:colorsense_ai/features/smart_analysis/application/last_result.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/capture_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

class _DeniedPermissions implements PermissionService {
  @override
  Future<CameraPermission> cameraStatus() async => CameraPermission.denied;

  @override
  Future<CameraPermission> requestCamera() async => CameraPermission.denied;

  @override
  Future<bool> openSystemSettings() async => true;
}

class OrbHarness {
  OrbHarness(this.c, this.tts, this.network, this.speech, this.db, this.images);

  final ProviderContainer c;
  final FakeTts tts;
  final FakeNetworkStatus network;
  final FakeSpeechInput speech;
  final AppDatabase db;
  final HistoryImageStore images;

  /// เส้นทางของหน้าที่อยู่บนสุด
  String get path {
    final config = c
        .read(appRouterProvider)
        .routerDelegate
        .currentConfiguration;
    RouteMatchBase last = config.matches.last;
    while (last is ShellRouteMatch) {
      last = last.matches.last;
    }
    return last is ImperativeRouteMatch
        ? last.matches.uri.path
        : last.matchedLocation;
  }
}

Future<OrbHarness> openApp(
  WidgetTester tester, {
  String lang = 'th',
  List<SpeechCapture> captures = const [],
  bool holdSpeech = false,
}) async {
  usePhoneView(tester);
  late AppDatabase db;
  late HistoryImageStore images;
  await tester.runAsync(() async {
    db = await makeTestDatabase();
    images = makeTestImageStore();
  });
  final tts = FakeTts();
  final network = FakeNetworkStatus();
  final speech = FakeSpeechInput([...captures], hold: holdSpeech);
  final c = await makeContainer(
    prefs: {'settings.language': lang},
    tts: tts,
    network: network,
    speech: speech,
    database: db,
    images: images,
    overrides: [
      permissionServiceProvider.overrideWithValue(_DeniedPermissions()),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  return OrbHarness(c, tts, network, speech, db, images);
}

String orbLabel(WidgetTester tester) =>
    tester.getSemantics(find.byKey(const Key('orbSemantics'))).label;

/// ให้งานแบบ async จริง (ฐานข้อมูล) ทำงาน แล้ววาดหน้าใหม่
Future<void> settleAsync(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  group('สถานะของ Orb', () {
    testWidgets(
      'เปลี่ยนสถานะแล้ว semantics label และไอคอนเปลี่ยน (ไม่สื่อด้วยสีอย่างเดียว)',
      (tester) async {
        final h = await openApp(tester);
        final handle = tester.ensureSemantics();
        expect(orbLabel(tester), 'น้องหมึก CS Orb: พร้อมช่วยแล้ว');
        expect(find.byKey(const Key('orbIcon_idle')), findsOneWidget);
        expect(find.byKey(const Key('orbBubble')), findsNothing);

        const expected = {
          OrbState.listening: 'กำลังฟัง…',
          OrbState.processing: 'ขอคิดแป๊บนะ…',
          OrbState.speaking: 'กำลังพูด…',
          OrbState.error: 'มีปัญหานิดหน่อย',
        };
        final labels = <String>{orbLabel(tester)};
        for (final e in expected.entries) {
          h.c.read(orbActivityProvider.notifier).set(e.key);
          await tester.pump();
          expect(orbLabel(tester), 'น้องหมึก CS Orb: ${e.value}');
          expect(find.byKey(Key('orbIcon_${e.key.name}')), findsOneWidget);
          // มีข้อความกำกับบนจอด้วย ไม่ใช่แค่ไอคอน/สี
          expect(
            find.descendant(
              of: find.byKey(const Key('orbBubble')),
              matching: find.text(e.value),
            ),
            findsOneWidget,
          );
          labels.add(orbLabel(tester));
        }
        expect(labels, hasLength(5), reason: 'ทุกสถานะมี label ต่างกัน');

        h.c.read(orbActivityProvider.notifier).clear();
        await tester.pumpAndSettle();
        expect(orbLabel(tester), 'น้องหมึก CS Orb: พร้อมช่วยแล้ว');
        expect(
          tester.getSemantics(find.byKey(const Key('orbSemantics'))),
          matchesSemantics(
            label: 'น้องหมึก CS Orb: พร้อมช่วยแล้ว',
            hint: 'แตะเพื่อคุยหรือเปิดปุ่มลัด กดค้างเพื่อสั่งด้วยเสียง',
            isButton: true,
            isLiveRegion: true,
            hasTapAction: true,
            hasLongPressAction: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'ไม่มีเครือข่าย: แสดง offline และกลับเป็นปกติเมื่อเชื่อมต่อ (en)',
      (tester) async {
        final h = await openApp(tester, lang: 'en');
        final handle = tester.ensureSemantics();
        h.network.setOnline(false);
        await tester.pumpAndSettle();
        expect(orbLabel(tester), 'Inky, the CS Orb: Offline');
        expect(find.byKey(const Key('orbIcon_offline')), findsOneWidget);
        expect(find.text('Offline'), findsOneWidget);

        // งานชั่วคราวแสดงก่อน offline แล้วกลับมา offline
        h.c.read(orbActivityProvider.notifier).set(OrbState.speaking);
        await tester.pump();
        expect(orbLabel(tester), 'Inky, the CS Orb: Speaking…');
        h.c.read(orbActivityProvider.notifier).clear();
        await tester.pump();
        expect(orbLabel(tester), 'Inky, the CS Orb: Offline');

        h.network.setOnline(true);
        await tester.pumpAndSettle();
        expect(orbLabel(tester), 'Inky, the CS Orb: Ready to help');
        handle.dispose();
      },
    );

    test(
      'resolveOrbState: งานชั่วคราวมาก่อน ไม่มีงาน + ไม่มีเครือข่าย = offline',
      () {
        expect(resolveOrbState(activity: null, online: true), OrbState.idle);
        expect(
          resolveOrbState(activity: null, online: false),
          OrbState.offline,
        );
        expect(
          resolveOrbState(activity: OrbState.listening, online: false),
          OrbState.listening,
        );
      },
    );

    testWidgets(
      'animation ต่างกันตามสถานะ และหยุดเมื่อเปิด "ลดการเคลื่อนไหว"',
      (tester) async {
        final h = await openApp(tester);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: 'idle นิ่ง');
        h.c.read(orbActivityProvider.notifier).set(OrbState.listening);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester.binding.hasScheduledFrame,
          isTrue,
          reason: 'listening มี animation',
        );
        h.c.read(orbActivityProvider.notifier).clear();
        await tester.pumpAndSettle();

        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpAndSettle();
        for (final s in [
          OrbState.listening,
          OrbState.processing,
          OrbState.speaking,
        ]) {
          h.c.read(orbActivityProvider.notifier).set(s);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(
            tester.binding.hasScheduledFrame,
            isFalse,
            reason: '$s ต้องนิ่ง',
          );
          expect(find.byKey(Key('orbIcon_${s.name}')), findsOneWidget);
        }
        h.c.read(orbActivityProvider.notifier).clear();
        await tester.pump();
      },
    );

    testWidgets(
      'กดค้าง: แสดงกำลังฟัง แถบคลื่นเสียงรับระดับเสียง แล้วเปิดหน้าตามคำสั่ง',
      (tester) async {
        final h = await openApp(
          tester,
          holdSpeech: true,
          captures: [
            const SpeechCapture(SpeechCaptureStatus.ok, ['เปิดประวัติ']),
          ],
        );
        final handle = tester.ensureSemantics();
        await tester.longPress(find.byKey(const Key('csOrb')));
        await tester.pump();
        await tester.pump();
        expect(orbLabel(tester), 'น้องหมึก CS Orb: กำลังฟัง…');
        expect(find.byKey(const Key('orbIcon_listening')), findsOneWidget);
        expect(
          h.speech.levels.hasListener,
          isTrue,
          reason: 'ฟังระดับเสียงเฉพาะตอนกำลังฟัง',
        );
        h.speech.levels.add(0.8);
        await tester.pump(const Duration(milliseconds: 50));

        h.speech.release();
        await tester.pumpAndSettle();
        expect(h.path, '/history');
        expect(find.byType(HistoryPage), findsOneWidget);
        expect(h.speech.levels.hasListener, isFalse);
        expect(orbLabel(tester), 'น้องหมึก CS Orb: พร้อมช่วยแล้ว');
        handle.dispose();
      },
    );
  });

  group('ปุ่มลัด 2x2', () {
    Future<void> openPanel(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('csOrb')));
      await tester.pumpAndSettle();
    }

    testWidgets('มี 4 ปุ่มเรียงตาม registry', (tester) async {
      await openApp(tester);
      await openPanel(tester);
      final ids = [
        'analyze_color',
        'speak_last',
        'open_history',
        'open_settings',
      ];
      for (final id in ids) {
        expect(find.byKey(Key('orbShortcut_$id')), findsOneWidget, reason: id);
      }
      Offset at(String id) =>
          tester.getCenter(find.byKey(Key('orbShortcut_$id')));
      // 2x2: แถวบน วิเคราะห์สี | อ่านสีล่าสุด, แถวล่าง ประวัติ | ตั้งค่า
      expect(at('analyze_color').dy, at('speak_last').dy);
      expect(at('analyze_color').dx, lessThan(at('speak_last').dx));
      expect(at('open_history').dy, greaterThan(at('analyze_color').dy));
      expect(at('open_history').dx, at('analyze_color').dx);
      expect(at('open_settings').dy, at('open_history').dy);
    });

    testWidgets('วิเคราะห์สี → หน้ากล้อง (ไม่มี Orb ในหน้ากล้อง)', (
      tester,
    ) async {
      final h = await openApp(tester);
      await openPanel(tester);
      await tester.tap(find.byKey(const Key('orbShortcut_analyze_color')));
      await tester.pumpAndSettle();
      expect(h.path, '/analyze');
      expect(find.byType(CapturePage), findsOneWidget);
      expect(find.byType(CsOrb), findsNothing);
    });

    testWidgets(
      'ประวัติ → หน้าประวัติ, ตั้งค่า → หน้าตั้งค่า (มี Orb ทั้งสองหน้า)',
      (tester) async {
        final h = await openApp(tester);
        await openPanel(tester);
        await tester.tap(find.byKey(const Key('orbShortcut_open_history')));
        await tester.pumpAndSettle();
        expect(h.path, '/history');
        expect(find.byType(HistoryPage), findsOneWidget);
        expect(find.byType(CsOrb), findsOneWidget);

        await openPanel(tester);
        await tester.tap(find.byKey(const Key('orbShortcut_open_settings')));
        await tester.pumpAndSettle();
        expect(h.path, '/settings');
        expect(find.byType(SettingsPage), findsOneWidget);
        expect(find.byType(CsOrb), findsOneWidget);
      },
    );

    testWidgets(
      'อ่านสีล่าสุด: ยังไม่มีผล / ผลที่บันทึกไว้ / ผลล่าสุดในรอบนี้',
      (tester) async {
        final h = await openApp(tester);
        await openPanel(tester);
        await tester.tap(find.byKey(const Key('orbShortcut_speak_last')));
        await tester.pump();
        await settleAsync(tester);
        expect(
          h.tts.spoken.last.text,
          'ยังไม่มีสีให้อ่านเลย ลองถ่ายดูสีก่อนนะ',
        );
        expect(h.path, '/', reason: 'ไม่เปลี่ยนหน้า');
        await tester.pump(const Duration(seconds: 7));

        AnalysisResult analyze(int r, int g, int b) =>
            AnalysisPipeline(loadTestClassifier()).analyze(
              img.Image(width: 4, height: 4)..clear(img.ColorRgb8(r, g, b)),
              0.5,
              0.5,
            );
        await tester.runAsync(
          () => AnalysisHistoryRepository(
            h.db,
            h.images,
          ).saveColorAnalysis(analyze(255, 0, 0), saveImage: false),
        );
        await openPanel(tester);
        await tester.tap(find.byKey(const Key('orbShortcut_speak_last')));
        await tester.pump();
        await settleAsync(tester);
        expect(h.tts.spoken.last.text, 'อันล่าสุดที่บันทึกไว้คือ แดง');

        h.c.read(lastAnalysisProvider.notifier).set(analyze(0, 0, 255));
        await openPanel(tester);
        await tester.tap(find.byKey(const Key('orbShortcut_speak_last')));
        await tester.pump();
        await settleAsync(tester);
        expect(h.tts.spoken.last.text, contains('น้ำเงิน'));
        expect(h.tts.spoken.last.text, isNot(contains('บันทึกไว้')));
        await tester.pumpAndSettle();
      },
    );
  });

  group('ตำแหน่งของ Orb', () {
    testWidgets(
      'อยู่มุมขวาล่าง ขนาดตาม orbSize บนหน้าหลัก แต่ไม่อยู่ในแบบคัดกรอง',
      (tester) async {
        final h = await openApp(tester);
        final body = find.byKey(const Key('orbBody'));
        final orb = tester.getRect(body);
        expect(tester.getSize(body), const Size(orbSize, orbSize));
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(orb.center.dx, greaterThan(screen.width * 0.75));
        // ชิดเหนือแถบหัวข้อด้านล่าง ไม่ทับแถบ
        final bar = tester.getTopLeft(find.byKey(const Key('homeBar'))).dy;
        expect(bar - orb.bottom, inInclusiveRange(0, 40));

        h.c.read(appRouterProvider).push('/screening');
        await tester.pumpAndSettle();
        expect(find.byType(CsOrb), findsNothing);
        h.c.read(appRouterProvider).pop();
        await tester.pumpAndSettle();
        expect(find.byType(CsOrb), findsOneWidget);
      },
    );

    test('module ใหม่เพิ่มปุ่มลัดได้เองผ่าน registry (เรียงตาม order)', () {
      final registry = FeatureRegistry([
        ...featureModules,
        const _ExtraModule(),
      ]);
      expect(registry.orbShortcuts.first.id, 'extra');
      expect(
        registry.orbShortcuts
            .take(FeatureRegistry.orbShortcutSlots)
            .map((s) => s.id),
        ['extra', 'analyze_color', 'speak_last', 'open_history'],
      );
      expect(
        registry.noOrbRoutes.whereType<GoRoute>().map((r) => r.path),
        containsAll(['/analyze', '/screening', '/welcome']),
      );
    });
  });
}

class _ExtraModule extends FeatureModule {
  const _ExtraModule();

  @override
  String get id => 'extra';

  @override
  String title(l10n) => 'Extra';

  @override
  IconData get icon => Icons.extension;

  @override
  FeatureGroup get group => FeatureGroup.learning;

  @override
  String get location => '/extra';

  @override
  List<RouteBase> get routes => [
    GoRoute(path: location, builder: (_, _) => const SizedBox()),
  ];

  @override
  bool get showOnDashboard => false;

  @override
  List<OrbShortcut> get orbShortcuts => [
    OrbShortcut(
      id: 'extra',
      icon: Icons.extension,
      label: (_) => 'Extra',
      location: location,
      order: 1,
    ),
  ];
}
