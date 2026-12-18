import 'dart:io';

import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_helpers.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  test('ไฟล์ฟอนต์และใบอนุญาต SIL OFL อยู่ใน assets และประกาศใน pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final f in [
      'NotoSans-Regular.ttf',
      'NotoSans-Bold.ttf',
      'NotoSansThai-Regular.ttf',
      'NotoSansThai-Bold.ttf',
      'OFL-NotoSans.txt',
      'OFL-NotoSansThai.txt',
    ]) {
      expect(File('assets/fonts/$f').existsSync(), isTrue, reason: f);
      expect(pubspec, contains('assets/fonts/$f'), reason: f);
    }
    expect(
      File('assets/fonts/OFL-NotoSansThai.txt').readAsStringSync(),
      contains('SIL OPEN FONT LICENSE'),
    );
  });

  test('ธีมใช้ Noto Sans + Noto Sans Thai กับทุกสไตล์ตัวอักษร', () {
    final tokens = loadTestThemes().tokensFor(
      VisionProfile.normal,
      Brightness.light,
    );
    final theme = buildAppTheme(tokens, fontScale: 1.0);
    final styles = [
      theme.textTheme.bodyLarge,
      theme.textTheme.titleMedium,
      theme.textTheme.headlineSmall,
      theme.textTheme.labelLarge,
    ];
    for (final s in styles) {
      expect(s!.fontFamily, 'NotoSans');
      expect(s.fontFamilyFallback, ['NotoSansThai']);
    }
  });

  test('ข้อความไทยพร้อมสระและวรรณยุกต์: บรรทัดสูงพอ ไม่ถูกตัด', () {
    // วรรณยุกต์/สระบนต้องอยู่ในกรอบบรรทัดของฟอนต์ ไม่ล้นเหนือหรือใต้กล่อง
    for (final text in ['ผู้ใช้ที่ได้รับ', 'ก้ำ ปั๊ม น้ำ', 'ฟ้าปลอดโปร่ง']) {
      final plain = TextPainter(
        text: const TextSpan(
          text: 'กขค',
          style: TextStyle(fontFamily: appFontFamily, fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final marked = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: appFontFamily,
            fontFamilyFallback: appFontFallback,
            fontSize: 16,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final lines = marked.computeLineMetrics();
      expect(lines, hasLength(1), reason: text);
      // ความสูงบรรทัด (ascent + descent จากฟอนต์ไทย) ต้องไม่น้อยกว่าบรรทัดพื้นฐาน
      expect(marked.height, greaterThanOrEqualTo(plain.height), reason: text);
      expect(lines.first.ascent, greaterThan(16 * 0.9), reason: text);
      expect(lines.first.descent, greaterThan(16 * 0.2), reason: text);
    }
  });
}
