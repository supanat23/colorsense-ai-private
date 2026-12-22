import 'package:colorsense_ai/core/orb/cs_orb.dart';
import 'package:colorsense_ai/core/orb/octopus_mascot.dart';
import 'package:colorsense_ai/core/orb/orb_state.dart';
import 'package:colorsense_ai/core/theme/mascot_palette.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

OctopusPainter octopus(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(const Key('octopus'))).painter!
        as OctopusPainter;

Future<dynamic> openHome(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  usePhoneView(tester);
  final c = await makeContainer(prefs: {'settings.language': 'en', ...prefs});
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  return c;
}

void main() {
  group('CS Orb ปลาหมึก', () {
    testWidgets('ทุกสถานะวาดเอฟเฟกต์ของตัวเอง ไอคอนและ semantics ตรงสถานะ', (
      tester,
    ) async {
      final c = await openHome(tester);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(octopus(tester).state, OrbState.idle);
      for (final s in OrbState.values) {
        c.read(orbActivityProvider.notifier).set(s);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(octopus(tester).state, s);
        expect(find.byKey(Key('orbIcon_${s.name}')), findsOneWidget);
        expect(
          tester.getSemantics(find.byKey(const Key('orbSemantics'))).label,
          l10n.orbSemantics(orbStateLabel(l10n, s)),
        );
        expect(tester.takeException(), isNull);
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('csOrb')),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
      c.read(orbActivityProvider.notifier).clear();
      await tester.pumpAndSettle();
    });

    testWidgets('สถานะที่เคลื่อนไหวได้ ค่า progress เปลี่ยนตามเวลา', (
      tester,
    ) async {
      final c = await openHome(tester);
      for (final s in [
        OrbState.listening,
        OrbState.processing,
        OrbState.speaking,
        OrbState.error,
      ]) {
        c.read(orbActivityProvider.notifier).set(s);
        await tester.pump();
        final before = octopus(tester).progress;
        await tester.pump(const Duration(milliseconds: 200));
        expect(octopus(tester).progress, isNot(before), reason: '$s');
      }
      c.read(orbActivityProvider.notifier).clear();
      await tester.pumpAndSettle();
    });

    testWidgets('ตอนว่าง: ขยับเป็นระยะแล้วหยุดวาด (ไม่กินแบตตลอดเวลา)', (
      tester,
    ) async {
      await openHome(tester);
      expect(tester.binding.hasScheduledFrame, isFalse);
      final rest = octopus(tester).progress;
      await tester.pump(octopusIdleRest);
      await tester.pump(const Duration(milliseconds: 600));
      expect(octopus(tester).progress, isNot(rest));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('ลดการเคลื่อนไหว: ทุกสถานะนิ่ง รวมถึงตอนว่าง', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final c = await openHome(tester);
      for (final s in OrbState.values) {
        c.read(orbActivityProvider.notifier).set(s);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        final still = octopus(tester).progress;
        await tester.pump(const Duration(milliseconds: 300));
        expect(octopus(tester).progress, still, reason: '$s');
        expect(find.byKey(Key('orbIcon_${s.name}')), findsOneWidget);
      }
      c.read(orbActivityProvider.notifier).clear();
      await tester.pump();
      await tester.pump(octopusIdleRest * 2);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    test('หนวดมี 7 สี ไม่ซ้ำกัน', () {
      expect(MascotPalette.tentacles.toSet(), hasLength(7));
    });

    for (final gradient in [false, true]) {
      testWidgets(
        'ทุก Vision Profile × สว่าง/มืด ที่ fontScale 1.6 ไม่ล้น (gradient: $gradient)',
        (tester) async {
          for (final p in VisionProfile.values) {
            for (final mode in ['light', 'dark']) {
              final c = await openHome(
                tester,
                prefs: {
                  'settings.visionProfile': p.name,
                  'settings.themeMode': mode,
                  'settings.fontScale': 1.6,
                  'settings.gradientTheme': gradient,
                },
              );
              for (final s in OrbState.values) {
                c.read(orbActivityProvider.notifier).set(s);
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 100));
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '${p.name}/$mode/$s',
                );
              }
              c.read(orbActivityProvider.notifier).clear();
              await tester.pumpAndSettle();
              await tester.pumpWidget(const SizedBox());
            }
          }
        },
      );
    }
  });
}
