import 'package:colorsense_ai/app.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/dev/theme_preview_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Widget buildApp(ProviderContainer container) => UncontrolledProviderScope(
      container: container,
      child: const ColorSenseApp(),
    );

ProviderContainer makeContainer() => ProviderContainer(
      overrides: [themeRepositoryProvider.overrideWithValue(loadTestThemes())],
    );

ColorTokens currentTokens(WidgetTester tester) =>
    tester.element(find.byType(ThemePreviewPage)).tokens;

void main() {
  testWidgets('หน้าแรกแสดงชื่อแอป ColorSense AI', (tester) async {
    final c = makeContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();

    expect(find.text('ColorSense AI'), findsOneWidget);
  });

  testWidgets('ค่าเริ่มต้นเป็น normal + ตามระบบ', (tester) async {
    final c = makeContainer();
    addTearDown(c.dispose);
    expect(c.read(visionProfileProvider), VisionProfile.normal);
    expect(c.read(themeModeProvider), AppThemeMode.system);
  });

  testWidgets('เปลี่ยนโปรไฟล์และ Light/Dark ในหน้าตัวอย่างแล้วสีเปลี่ยน โปรไฟล์ไม่เด้งกลับ',
      (tester) async {
    final c = makeContainer();
    addTearDown(c.dispose);
    final repo = c.read(themeRepositoryProvider);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    expect(find.byType(ThemePreviewPage), findsOneWidget);
    expect(currentTokens(tester), repo.byId('normal_light'));

    // เลือก Protanopia จาก dropdown
    c.read(visionProfileProvider.notifier).select(VisionProfile.protanopia);
    await tester.pumpAndSettle();
    expect(currentTokens(tester), repo.byId('protanopia_light'));

    // เปิดโหมดมืด
    await tester.tap(find.byKey(const Key('darkSwitch')));
    await tester.pumpAndSettle();
    expect(c.read(themeModeProvider), AppThemeMode.dark);
    expect(c.read(visionProfileProvider), VisionProfile.protanopia);
    expect(currentTokens(tester), repo.byId('protanopia_dark'));

    // ปิดโหมดมืดแล้วโปรไฟล์ยังเป็น Protanopia
    await tester.tap(find.byKey(const Key('darkSwitch')));
    await tester.pumpAndSettle();
    expect(currentTokens(tester), repo.byId('protanopia_light'));
  });

  testWidgets('หน้าตัวอย่างแสดงสถานะด้วยไอคอนต่างรูปทรงทั้ง 3 แบบ และปุ่ม disabled',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = makeContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.warning_rounded), findsOneWidget);
    expect(find.byIcon(Icons.disabled_by_default), findsOneWidget);
    final disabled = tester.widgetList<FilledButton>(find.byType(FilledButton))
        .where((b) => b.onPressed == null);
    expect(disabled, isNotEmpty);
  });

  testWidgets('เลือก accent ของ Normal แล้ว token accent เปลี่ยน', (tester) async {
    final c = makeContainer();
    addTearDown(c.dispose);
    final repo = c.read(themeRepositoryProvider);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ChoiceChip).at(1)); // teal
    await tester.pumpAndSettle();
    expect(currentTokens(tester).accent, repo.byId('normal_light').secondary);
  });
}
