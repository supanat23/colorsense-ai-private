import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/core/vision/simulation_matrices.dart';
import 'package:colorsense_ai/core/vision/vision_simulation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'helpers.dart';
import 'live_frames.dart';
import 'settings_test.dart' show openSettings, scrollTo, tapKey;

double _toLinear(int v) {
  final c = v / 255;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

int _toSrgb(double v) {
  final c = v.clamp(0.0, 1.0);
  final e = c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return (e * 255).round();
}

List<int> _expected(VisionProfile type, int severity, List<int> rgb) {
  final m = simulationMatrix(type, severity);
  final l = [for (final c in rgb) _toLinear(c)];
  return [
    for (var r = 0; r < 3; r++)
      _toSrgb(
        [for (var c = 0; c < 3; c++) m[r * 3 + c] * l[c]]
            .reduce((a, b) => a + b),
      ),
  ];
}

const _on = {
  'settings.simulateVision': true,
  'settings.simulatedVision': 'protanopia',
  'settings.simulationSeverity': 7,
};

/// การจำลองที่ครอบ [of] อยู่จริงบนหน้าจอ
VisionSimulation? _simulationOver(WidgetTester tester, Finder of) => tester
    .widget<SimulatedColors>(
      find.ancestor(of: of, matching: find.byType(SimulatedColors)),
    )
    .simulation;

void main() {
  test(
    'เมทริกซ์ทุกระดับคงสีขาวไว้ และระดับสูงสุดตรงกับ tools/contrast_check.py',
    () {
      for (final type in simulatedVisionTypes) {
        for (var s = 1; s <= 10; s++) {
          final m = simulationMatrix(type, s);
          for (var r = 0; r < 3; r++) {
            expect(m[r * 3] + m[r * 3 + 1] + m[r * 3 + 2], closeTo(1, 1e-4));
          }
        }
      }
      final script = File('tools/contrast_check.py').readAsStringSync();
      for (final (name, table) in [
        ('protan', protanMatrices),
        ('deutan', deutanMatrices),
        ('tritan', tritanMatrices),
      ]) {
        final body = script.split('"$name": ').last.split(']]').first;
        final values = RegExp(r'-?\d\.\d+')
            .allMatches(body)
            .map((m) => double.parse(m[0]!))
            .toList();
        expect(table.last, values, reason: name);
      }
    },
  );

  testWidgets('พิกเซลที่วาดตรงกับสูตร ทุกประเภทและความรุนแรง', (tester) async {
    const colors = [
      [204, 51, 51],
      [51, 204, 102],
      [51, 102, 204],
      [240, 200, 60],
      [128, 128, 128],
      [255, 255, 255],
    ];
    for (final type in simulatedVisionTypes) {
      for (final severity in [1, 5, 10]) {
        final key = GlobalKey();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: key,
                child: SimulatedColors(
                  simulation: (type: type, severity: severity),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final c in colors)
                        Container(
                          width: 10,
                          height: 10,
                          color: Color.fromARGB(255, c[0], c[1], c[2]),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          for (final (i, c) in colors.indexed) {
            final want = _expected(type, severity, c);
            final at = (5 * image.width + i * 10 + 5) * 4;
            for (var ch = 0; ch < 3; ch++) {
              // GPU เก็บค่าระหว่างทาง 8 บิต ช่องที่มืดจึงคลาดได้มากกว่า
              expect(
                data.getUint8(at + ch),
                closeTo(want[ch], want[ch] < 60 ? 8 : 3),
                reason: '$type $severity $c ช่อง $ch',
              );
            }
          }
          image.dispose();
        });
      }
    }
  });

  testWidgets('ตั้งค่า: เปิด เลือกประเภท เลื่อนความรุนแรง แล้วบันทึกไว้', (
    tester,
  ) async {
    final h = await openSettings(tester);
    expect(h.c.read(visionSimulationProvider), isNull);
    expect(find.byKey(const Key('simulationSeveritySlider')), findsNothing);

    await tapKey(tester, 'simulateVisionSwitch');
    expect(h.c.read(visionSimulationProvider), (
      type: VisionProfile.deuteranopia,
      severity: 10,
    ));
    final themeBefore = h.c.read(settingsProvider).visionProfile;
    await tapKey(tester, 'simType_tritanopia');

    final slider = find.byKey(const Key('simulationSeveritySlider'));
    await scrollTo(tester, slider);
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    await tester.drag(slider, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(h.c.read(visionSimulationProvider), (
      type: VisionProfile.tritanopia,
      severity: 1,
    ));
    expect(find.text('ความรุนแรง 10%'), findsOneWidget);
    expect(
      tester
          .widget<SimulatedColors>(find.byKey(const Key('simulationPreview')))
          .simulation,
      h.c.read(visionSimulationProvider),
    );
    // ชุดสีของแอปไม่เปลี่ยน
    expect(h.c.read(settingsProvider).visionProfile, themeBefore);

    final reopened = (await makeSettingsStore(reset: false)).load();
    expect(reopened.simulateVision, isTrue);
    expect(reopened.simulatedVision, VisionProfile.tritanopia);
    expect(reopened.simulationSeverity, 1);
  });

  test('ค่าที่บันทึกผิดรูปแบบใช้ค่าที่ปลอดภัย', () async {
    final s = (await makeSettingsStore(
      initial: {
        'settings.simulatedVision': 'normal',
        'settings.simulationSeverity': 99,
      },
    )).load();
    expect(s.simulateVision, isFalse);
    expect(s.simulatedVision, VisionProfile.deuteranopia);
    expect(s.simulationSeverity, 10);
  });

  testWidgets('ปิดอยู่: กล้องแสดงสีจริง ไม่มีป้าย', (tester) async {
    await openCapture(tester);
    final preview = find.byKey(const Key('fakePreview'));
    expect(_simulationOver(tester, preview), isNull);
    expect(find.byKey(const Key('simulationBadge')), findsNothing);
  });

  testWidgets('กล้องสด: ภาพจำลองมีป้าย ชื่อสีสดยังเป็นสีจริง แตะป้ายแล้วปิด', (
    tester,
  ) async {
    final h = await openCapture(tester, prefs: _on);
    final preview = find.byKey(const Key('fakePreview'));
    expect(_simulationOver(tester, preview), (
      type: VisionProfile.protanopia,
      severity: 7,
    ));
    expect(find.text('Simulated: red is hard to see 70%'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      h.cameras.last.emit(bgraFrame(64, 48, (_, _) => (204, 51, 51)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    final swatch = tester.widget<Container>(
      find.byKey(const Key('liveColorSwatch')),
    );
    final c = (swatch.decoration! as BoxDecoration).color!;
    expect((c.r * 255).round(), greaterThan(190));
    expect((c.g * 255).round(), lessThan(65));

    await tester.tap(find.byKey(const Key('simulationBadge')));
    await tester.pumpAndSettle();
    expect(h.container.read(settingsProvider).simulateVision, isFalse);
    expect(find.byKey(const Key('simulationBadge')), findsNothing);
    expect(_simulationOver(tester, preview), isNull);
  });

  testWidgets('รูปถ่าย: ค่า RGB เท่าเดิมทั้งตอนจำลองและปิดจำลอง', (
    tester,
  ) async {
    final h = await openCapture(tester, prefs: _on);
    await tester.tap(find.byKey(const Key('shutterButton')));
    await tester.pumpAndSettle();
    final photo = find.byKey(const Key('photoZoomViewer'));
    expect(_simulationOver(tester, photo)?.severity, 7);
    final simulated = rgbText(tester);
    expect(simulated, contains('51, 102, 204'));

    await tester.tap(find.byKey(const Key('simulationBadge')));
    await tester.pumpAndSettle();
    expect(_simulationOver(tester, photo), isNull);
    expect(rgbText(tester), simulated);
    expect(h.container.read(settingsProvider).simulateVision, isFalse);
  });

  testWidgets('ไฟจราจรแสดงสีจริงเสมอ ทั้งกล้องสดและรูปถ่าย', (tester) async {
    await openCapture(tester, path: '/traffic', prefs: _on);
    expect(
      _simulationOver(tester, find.byKey(const Key('fakePreview'))),
      isNull,
    );
    expect(find.byKey(const Key('simulationBadge')), findsNothing);
    await tester.tap(find.byKey(const Key('shutterButton')));
    await tester.pumpAndSettle();
    expect(
      _simulationOver(tester, find.byKey(const Key('photoZoomViewer'))),
      isNull,
    );
    expect(find.byKey(const Key('simulationBadge')), findsNothing);
  });

  testWidgets('ตัวอักษรใหญ่สุด: ป้ายและตัวเลือกไม่ล้นจอ', (tester) async {
    await tester.runAsync(loadAppFonts);
    await openCapture(
      tester,
      language: 'th',
      fontScale: 1.6,
      prefs: {..._on, 'settings.simulatedVision': 'tritanopia'},
    );
    expect(tester.takeException(), isNull);
    final badge = tester.getRect(find.byKey(const Key('simulationBadge')));
    expect(badge.left, greaterThanOrEqualTo(0));
    expect(badge.right, lessThanOrEqualTo(360));
  });
}
