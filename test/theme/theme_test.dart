import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  final repo = loadTestThemes();

  test('ThemeRepository คืนชุดสีตรงกับตาราง PLAN.md หัวข้อ 4.3', () {
    expect(
      repo.tokensFor(VisionProfile.protanopia, Brightness.light).toHexMap()['success'],
      '#0B5CAD',
    );
    expect(
      repo.tokensFor(VisionProfile.tritanopia, Brightness.dark).toHexMap()['buttonText'],
      '#2A0A16',
    );
    expect(
      repo.tokensFor(VisionProfile.normal, Brightness.dark).toHexMap()['background'],
      '#121417',
    );
  });

  test('buildAppTheme map token ไปยัง ColorScheme และแนบ ColorTokens', () {
    for (final p in VisionProfile.values) {
      for (final b in Brightness.values) {
        final t = repo.tokensFor(p, b);
        final theme = buildAppTheme(t);
        expect(theme.useMaterial3, isTrue);
        expect(theme.brightness, b, reason: '${p.name}_${b.name}');
        expect(theme.colorScheme.primary, t.primary);
        expect(theme.colorScheme.onPrimary, t.buttonText);
        expect(theme.colorScheme.surface, t.surface);
        expect(theme.colorScheme.onSurface, t.textPrimary);
        expect(theme.colorScheme.error, t.error);
        expect(theme.colorScheme.outline, t.border);
        expect(theme.scaffoldBackgroundColor, t.background);
        expect(theme.extension<ColorTokens>(), t);
      }
    }
  });

  test('fontScale ขยายขนาดตัวอักษร', () {
    final t = repo.tokensFor(VisionProfile.normal, Brightness.light);
    final normal = buildAppTheme(t).textTheme.bodyLarge!.fontSize!;
    final large = buildAppTheme(t, fontScale: 1.6).textTheme.bodyLarge!.fontSize!;
    expect(large, closeTo(normal * 1.6, 0.01));
  });

  test('ColorTokens.lerp ที่ t=0 และ t=1 ได้ค่าปลายทาง', () {
    final a = repo.byId('normal_light');
    final b = repo.byId('normal_dark');
    expect(a.lerp(b, 0), a);
    expect(a.lerp(b, 1), b);
  });
}
