import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/contrast.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/dashboard/home_shortcuts.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/smart_analysis/application/last_result.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/capture_page.dart';
import 'package:colorsense_ai/core/storage/data_wipe_service.dart';
import 'package:colorsense_ai/core/ui/reveal_page.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'dashboard_test.dart' show usePhoneView;
import 'helpers.dart';

class _Denied implements PermissionService {
  @override
  Future<CameraPermission> cameraStatus() async => CameraPermission.denied;
  @override
  Future<CameraPermission> requestCamera() async => CameraPermission.denied;
  @override
  Future<bool> openSystemSettings() async => true;
}

AnalysisResult analyze(int r, int g, int b) =>
    AnalysisPipeline(loadTestClassifier()).analyze(
      img.Image(width: 4, height: 4)..clear(img.ColorRgb8(r, g, b)),
      0.5,
      0.5,
    );

Finder k(String key) => find.byKey(Key(key));

Future<ProviderContainer> openHome(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  FakeTts? tts,
  bool resetPrefs = true,
}) async {
  usePhoneView(tester);
  final c = await makeContainer(
    prefs: {'settings.language': 'th', ...prefs},
    resetPrefs: resetPrefs,
    tts: tts,
    overrides: [permissionServiceProvider.overrideWithValue(_Denied())],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  return c;
}

List<String> ids(ProviderContainer c) => [
  for (final m in c.read(homeShortcutsProvider)) m.id,
];

void main() {
  group('แถบล่าง', () {
    testWidgets('เรียงหน้าหลัก ตัวช่วย [วิเคราะห์สี] เรียนรู้ ของฉัน '
        'ปุ่มกลางนูนและใหญ่กว่า', (tester) async {
      await openHome(tester);
      final xs = [
        for (final key in [
          'homeTab_home',
          'homeTab_helpers',
          'primaryActionButton',
          'homeTab_learn',
          'homeTab_mine',
        ])
          tester.getCenter(k(key)).dx,
      ];
      expect(xs, [...xs]..sort());
      expect(xs[2], closeTo(180, 1));
      final bar = tester.getRect(k('homeBar'));
      expect(tester.getRect(k('primaryActionButton')).top, lessThan(bar.top));
      // เส้นคั่น 1|2 และ 3|4
      expect(k('homeBarDivider_ตัวช่วย'), findsOneWidget);
      expect(k('homeBarDivider_ของฉัน'), findsOneWidget);
      expect(
        find.descendant(
          of: k('primaryActionButton'),
          matching: find.text('วิเคราะห์สี'),
        ),
        findsOneWidget,
      );
    });

    for (final tab in ['home', 'helpers', 'learn', 'mine']) {
      testWidgets('ปุ่มกลางเข้าหน้ากล้องจาก $tab แล้วกลับมาหัวข้อเดิม', (
        tester,
      ) async {
        await openHome(tester);
        await openHomeTab(tester, tab);
        // แตะส่วนที่นูนพ้นแถบก็ต้องได้
        await tester.tapAt(
          tester.getRect(k('primaryActionButton')).topCenter +
              const Offset(0, 10),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CapturePage), findsOneWidget);
        expect(k('homeBar'), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        final handle = tester.ensureSemantics();
        await tester.pump();
        expect(
          tester.getSemantics(k('homeTab_$tab')),
          isSemantics(isSelected: true, isButton: true),
        );
        handle.dispose();
      });
    }

    testWidgets('ตัวอักษรใหญ่สุดไม่ล้น และทุกปุ่มแตะได้', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openHome(tester, prefs: {'settings.fontScale': 1.6});
      expect(tester.takeException(), isNull);
      for (final tab in ['helpers', 'learn', 'mine', 'home']) {
        expect(tester.getSize(k('homeTab_$tab')).width, greaterThan(48));
        await openHomeTab(tester, tab);
        expect(tester.takeException(), isNull);
      }
    });

    test('ความคมชัดของแถบผ่านในทุกธีม', () {
      final repo = loadTestThemes();
      final all = <String, ColorTokens>{
        for (final p in VisionProfile.values)
          for (final b in Brightness.values) ...{
            '${p.name} ${b.name}': repo.tokensFor(p, b),
            'gradient ${p.name} ${b.name}': repo.gradientTokensFor(p, b),
          },
      };
      for (final MapEntry(key: name, value: t) in all.entries) {
        void check(String pair, Color a, Color b, double min) => expect(
          contrastRatioOf(a, b),
          greaterThanOrEqualTo(min),
          reason: '$name $pair',
        );
        check('ชื่อ', t.textPrimary, t.surface, 4.5);
        check('ไอคอนบนปุ่ม', t.buttonText, t.button, 4.5);
        check('ปุ่มกับแถบ', t.button, t.surface, 3);
        check('เส้นคั่นกับแถบ', t.border, t.surface, 3);
      }
    });
  });

  group('สีล่าสุด', () {
    testWidgets('ยังไม่มีสี: บอกให้กดปุ่มกล้อง ไม่มีปุ่มฟังเสียง', (
      tester,
    ) async {
      await openHome(tester);
      expect(find.textContaining('กดปุ่มกล้องด้านล่าง'), findsOneWidget);
      expect(k('lastColorSpeak'), findsNothing);
    });

    testWidgets('สีจากประวัติ แล้วเปลี่ยนเป็นผลใหม่ในรอบนี้ พร้อมเสียงอ่าน', (
      tester,
    ) async {
      final tts = FakeTts();
      final c = await openHome(tester, tts: tts);
      final history = c.read(analysisHistoryRepositoryProvider);
      await history.saveColorAnalysis(analyze(200, 30, 30), saveImage: false);
      // รายการที่ไม่มีค่าสีต้องไม่บังสีล่าสุด
      await history.saveTrafficAnalysis(
        signal: 'green',
        confidence: 1,
        source: 'offline',
        summaryTh: 'ไฟเขียว',
        summaryEn: 'Green',
        saveImage: false,
        at: DateTime.now().add(const Duration(minutes: 1)),
      );
      await tester.pumpAndSettle();
      ColorNameLabel label() => tester.widget(
        find.descendant(
          of: k('lastColorCard'),
          matching: find.byType(ColorNameLabel),
        ),
      );
      Color swatch() =>
          (tester.widget<Container>(k('lastColorSwatch')).decoration!
                  as BoxDecoration)
              .color!;
      expect(find.text('สีล่าสุดที่บันทึกไว้'), findsOneWidget);
      expect(label().reference.family, 'red');
      expect(swatch(), const Color.fromARGB(255, 200, 30, 30));
      await tester.tap(k('lastColorSpeak'));
      await tester.pumpAndSettle();
      expect(tts.spoken.last.text, contains(label().reference.nameTh));
      expect(tts.spoken.last.text, isNot(contains('ไฟเขียว')));

      c.read(lastAnalysisProvider.notifier).set(analyze(20, 60, 200));
      await tester.pumpAndSettle();
      expect(find.text('สีล่าสุดที่ดู'), findsOneWidget);
      expect(label().reference.family, 'blue');
      expect(swatch(), const Color.fromARGB(255, 20, 60, 200));
      await tester.tap(k('lastColorSpeak'));
      await tester.pumpAndSettle();
      expect(tts.spoken.last.text, contains('มั่นใจ'));
    });
  });

  test(
    'ลบข้อมูลทั้งหมดขณะหน้าหลักเฝ้าสีล่าสุดอยู่: ไม่ค้าง และสีหายไป',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final c = await makeContainer();
      addTearDown(c.dispose);
      final sub = c.listen(lastColorProvider, (_, _) {});
      addTearDown(sub.close);
      await c
          .read(analysisHistoryRepositoryProvider)
          .saveColorAnalysis(analyze(200, 30, 30), saveImage: false);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(sub.read()?.reference.family, 'red');
      await c
          .read(dataWipeServiceProvider)
          .wipeEverything()
          .timeout(const Duration(seconds: 10));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(sub.read(), isNull);
    },
  );

  group('ปุ่มกล้อง: กดค้างและแอนิเมชัน', () {
    const choices = [
      '/analyze',
      '/food/mango',
      '/food/banana',
      '/food/pork',
      '/food/beef',
      '/fashion',
      '/traffic',
    ];
    String path(ProviderContainer c) => topRoutePath(
      c.read(appRouterProvider).routerDelegate.currentConfiguration,
    );

    for (final scale in [1.0, 1.6]) {
      testWidgets('กดค้างแล้วเมนูค้างไว้ให้เลือก เปิดถูกหน้า x$scale', (
        tester,
      ) async {
        final c = await openHome(tester, prefs: {'settings.fontScale': scale});
        await openHomeTab(tester, 'learn');
        for (final loc in choices) {
          await tester.longPress(k('primaryActionButton'));
          await tester.pumpAndSettle();
          expect(k('cameraMenu'), findsOneWidget);
          expect(path(c), '/');
          expect(tester.takeException(), isNull);
          // เมนูอยู่เหนือแถบล่าง ไม่บังปุ่ม
          expect(
            tester.getRect(k('cameraMenu')).bottom,
            lessThan(tester.getRect(k('primaryActionButton')).top),
          );
          final item = k('cameraChoice_$loc');
          await tester.ensureVisible(item);
          await tester.tap(item);
          await tester.pumpAndSettle();
          expect(path(c), loc);
          expect(find.byType(CapturePage), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(path(c), '/');
          expect(k('dashboardCard_library'), findsOneWidget);
        }
        // แตะข้างนอก = ปิดเฉย ๆ
        await tester.longPress(k('primaryActionButton'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(180, 10));
        await tester.pumpAndSettle();
        expect(k('cameraMenu'), findsNothing);
        expect(path(c), '/');
      });
    }

    for (final scale in [1.0, 1.6]) {
      testWidgets('คำแนะนำกดค้าง: ขึ้นครั้งแรก ไม่ทับน้องหมึก '
          'ปิดแล้วไม่ขึ้นอีก x$scale', (tester) async {
        final prefs = {
          'settings.cameraHintSeen': false,
          'settings.fontScale': scale,
        };
        final c = await openHome(tester, prefs: prefs);
        expect(tester.takeException(), isNull);
        expect(k('cameraHoldArrow'), findsOneWidget);
        final hint = tester.getRect(k('cameraHint'));
        expect(hint.overlaps(tester.getRect(k('csOrb'))), isFalse);
        expect(
          hint.bottom,
          lessThanOrEqualTo(tester.getRect(k('primaryActionButton')).top),
        );
        // ย้ายน้องหมึกไปซ้าย คำแนะนำก็หลบให้
        await c
            .read(settingsProvider.notifier)
            .setOrbPlace(left: true, lift: 0);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(k('cameraHint')).overlaps(tester.getRect(k('csOrb'))),
          isFalse,
        );
        final close = k('cameraHintClose');
        expect(tester.getSize(close).shortestSide, greaterThanOrEqualTo(48));
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(k('cameraHint'), findsNothing);
        final again = await makeContainer(resetPrefs: false);
        addTearDown(again.dispose);
        expect(again.read(settingsProvider).cameraHintSeen, isTrue);
      });
    }

    testWidgets('ใช้ปุ่มกล้องแล้วคำแนะนำหายไป', (tester) async {
      await openHome(tester, prefs: {'settings.cameraHintSeen': false});
      await tester.longPress(k('primaryActionButton'));
      await tester.pumpAndSettle();
      expect(k('cameraMenu'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(k('cameraHint'), findsNothing);
    });

    testWidgets('ปุ่มและรายการแตะได้อย่างน้อย 48x48', (tester) async {
      final handle = tester.ensureSemantics();
      await openHome(tester, prefs: {'settings.cameraHintSeen': false});
      void big(String key) {
        final size = tester.getSize(k(key));
        expect(size.width, greaterThanOrEqualTo(48), reason: key);
        expect(size.height, greaterThanOrEqualTo(48), reason: key);
      }

      Future<void> guideline() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      await guideline();
      for (final key in [
        'editShortcuts',
        'guideButton',
        'primaryActionButton',
        'homeTab_home',
        'homeTab_helpers',
        'homeTab_learn',
        'homeTab_mine',
      ]) {
        big(key);
      }
      await tester.tap(k('editShortcuts'));
      await tester.pumpAndSettle();
      await guideline();
      big('editShortcuts');
      await tester.tap(k('homeShortcut_0'));
      await tester.pumpAndSettle();
      await guideline();
      big('shortcutChoice_game');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.longPress(k('primaryActionButton'));
      await tester.pumpAndSettle();
      await guideline();
      for (final loc in choices) {
        big('cameraChoice_$loc');
      }
      handle.dispose();
    });

    testWidgets('เสียงอ่านหน้าจอเปิดเมนูได้ด้วยคำสั่งกดค้าง', (tester) async {
      final handle = tester.ensureSemantics();
      await openHome(tester);
      final node = tester.getSemantics(k('primaryActionButton'));
      expect(node.label, contains('วิเคราะห์สี'));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      node.owner!.performAction(node.id, SemanticsAction.longPress);
      await tester.pumpAndSettle();
      expect(k('cameraMenu'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('หน้ากล้องขยายจากปุ่ม และหดกลับที่ปุ่มตอนย้อน', (tester) async {
      await openHome(tester);
      final button = tester.getRect(k('primaryActionButton')).topCenter;
      RevealClipper clip() => tester
          .widgetList<ClipPath>(find.byType(ClipPath))
          .map((w) => w.clipper)
          .whereType<RevealClipper>()
          .single;
      await tester.tap(k('primaryActionButton'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final opening = clip().progress;
      expect(opening, inExclusiveRange(0, 1));
      const size = Size(360, 740);
      final center = clip().origin.within(size);
      expect(center.dx, closeTo(button.dx, 1));
      expect(center.dy, closeTo(button.dy + 36, 1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(clip().progress, greaterThan(opening));
      await tester.pumpAndSettle();
      // คลุมถึงมุมจอที่ไกลที่สุด
      expect(clip().radiusFor(size), greaterThanOrEqualTo(center.distance));

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(clip().progress, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(find.byType(CapturePage), findsNothing);
      expect(k('homeBar'), findsOneWidget);
    });

    testWidgets('ลดการเคลื่อนไหว: เปลี่ยนหน้าทันที', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openHome(tester);
      await tester.tap(k('primaryActionButton'));
      await tester.pump();
      await tester.pump();
      final clip = tester
          .widgetList<ClipPath>(find.byType(ClipPath))
          .firstWhere((w) => w.clipper is RevealClipper);
      expect((clip.clipper! as RevealClipper).progress, 1);
      expect(clip.clipBehavior, Clip.none);
    });
  });

  group('ปุ่มลัด', () {
    testWidgets('ค่าเริ่มต้น 3 ปุ่ม แตะแล้วเปิดฟีเจอร์', (tester) async {
      final c = await openHome(tester);
      expect(ids(c), ['food', 'fashion', 'traffic']);
      for (var i = 0; i < 3; i++) {
        expect(k('homeShortcut_$i').hitTestable(), findsOneWidget);
      }
      await tester.tap(k('homeShortcut_0'));
      await tester.pumpAndSettle();
      expect(
        topRoutePath(
          c.read(appRouterProvider).routerDelegate.currentConfiguration,
        ),
        '/food',
      );
    });

    testWidgets('เลือกเอง: เปลี่ยน สลับช่อง และจำไว้หลังเปิดแอปใหม่', (
      tester,
    ) async {
      final c = await openHome(tester);
      await tester.tap(k('editShortcuts'));
      await tester.pumpAndSettle();
      Future<void> pick(int slot, String id) async {
        await tester.tap(k('homeShortcut_$slot'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(k('shortcutChoice_$id'));
        await tester.tap(k('shortcutChoice_$id'));
        await tester.pumpAndSettle();
      }

      await pick(1, 'game');
      expect(ids(c), ['food', 'game', 'traffic']);
      // เลือกตัวที่อยู่ช่องอื่น: สลับที่กัน ไม่ซ้ำ
      await pick(0, 'traffic');
      expect(ids(c), ['traffic', 'game', 'food']);

      // ปุ่มย้อนออกจากโหมดเลือกก่อน
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('แตะเพื่อเปลี่ยน'), findsNothing);
      expect(k('homeBackHint'), findsNothing);

      final again = await makeContainer(resetPrefs: false);
      addTearDown(again.dispose);
      expect(ids(again), ['traffic', 'game', 'food']);
      await again.read(settingsProvider.notifier).resetToDefaults();
      expect(ids(again), ['food', 'fashion', 'traffic']);
    });

    test('ค่าที่บันทึกไว้เสีย: ตัดตัวซ้ำและที่ไม่รู้จัก ครบ 3 เสมอ', () async {
      final c = await makeContainer(
        prefs: {
          'settings.homeShortcuts': ['gone', 'chat', 'chat'],
        },
      );
      addTearDown(c.dispose);
      expect(ids(c), ['chat', 'food', 'fashion']);
    });
  });
}
