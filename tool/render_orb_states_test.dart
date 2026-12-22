// เรนเดอร์ภาพ CS Orb ทุกสถานะเป็น PNG สำหรับดูหน้าตา (ไม่อยู่ในชุดเทสต์ปกติ)
//
//   flutter test tool/render_orb_states_test.dart
//
// ภาพอยู่ที่ build/orb_renders/<ธีม>_<สถานะ>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:colorsense_ai/core/orb/orb_state.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers.dart';

/// ไอคอนจริง (เทสต์ปกติใช้ฟอนต์ทดแทน ไอคอนจะเป็นกล่อง)
Future<void> loadIconFont() async {
  final artifacts = File(Platform.resolvedExecutable).parent.parent.parent;
  final font = File(
    '${artifacts.path}/material_fonts/materialicons-regular.otf',
  );
  final loader = FontLoader('MaterialIcons')
    ..addFont(
      font.readAsBytes().then(
        (b) => ByteData.sublistView(Uint8List.fromList(b)),
      ),
    );
  await loader.load();
}

void main() {
  const themes = {
    'normal_light': {'settings.themeMode': 'light'},
    'normal_dark': {'settings.themeMode': 'dark'},
    'deuteranopia_dark': {
      'settings.themeMode': 'dark',
      'settings.visionProfile': 'deuteranopia',
    },
    'gradient_dark': {
      'settings.themeMode': 'dark',
      'settings.gradientTheme': true,
    },
  };

  for (final theme in themes.entries) {
    testWidgets('render ${theme.key}', (tester) async {
      await tester.runAsync(loadIconFont);
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await makeContainer(
        prefs: {'settings.language': 'en', ...theme.value},
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      final out = Directory('build/orb_renders')..createSync(recursive: true);

      for (final s in OrbState.values) {
        c.read(orbActivityProvider.notifier).set(s);
        await tester.pump();
        // กลางจังหวะของ animation (error = ช่วงกระตุก)
        await tester.pump(
          Duration(milliseconds: s == OrbState.error ? 120 : 300),
        );
        final boundary = find
            .descendant(
              of: find.byKey(const Key('csOrb')),
              matching: find.byType(RepaintBoundary),
            )
            .first;
        final render = tester.renderObject<RenderRepaintBoundary>(boundary);
        final bytes = await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 4);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          return data!.buffer.asUint8List();
        });
        File('${out.path}/${theme.key}_${s.name}.png').writeAsBytesSync(bytes!);
      }
      c.read(orbActivityProvider.notifier).clear();
      await tester.pumpAndSettle();
    });
  }
}
