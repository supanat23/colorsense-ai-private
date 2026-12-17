import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/contrast.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// ตรวจคู่สีของธีมหนึ่งชุด คืนรายการที่ไม่ผ่าน (ว่าง = ผ่านทั้งหมด)
List<String> failingPairs(String themeId, Map<String, String> hex) {
  final fails = <String>[];
  for (final c in contrastChecks) {
    final ratio = contrastRatio(hex[c.foreground]!, hex[c.background]!);
    if (ratio < c.minimum) {
      fails.add('$themeId: $c = ${ratio.toStringAsFixed(2)}:1 '
          '(ต้องได้อย่างน้อย ${c.minimum}:1)');
    }
  }
  return fails;
}

void main() {
  group('contrastRatio ตามสูตร WCAG 2.x', () {
    test('#767676 บน #FFFFFF ≈ 4.54', () {
      expect(contrastRatio('#767676', '#FFFFFF'), closeTo(4.54, 0.005));
    });

    test('#000000 บน #FFFFFF = 21', () {
      expect(contrastRatio('#000000', '#FFFFFF'), closeTo(21, 1e-9));
    });

    test('ลำดับสีไม่มีผล และสีเดียวกันได้ 1', () {
      expect(contrastRatio('#FFFFFF', '#1F5FA8'),
          contrastRatio('#1F5FA8', '#FFFFFF'));
      expect(contrastRatio('#1F5FA8', '#1F5FA8'), 1);
    });

    test('ตรงกับค่าในรายงานของ contrast_check.py', () {
      expect(contrastRatio('#1B1E22', '#F6F6F3'), closeTo(15.45, 0.005));
      expect(contrastRatio('#8A9097', '#FFFFFF'), closeTo(3.22, 0.005));
      expect(contrastRatio('#6E6E6E', '#1C1C1C'), closeTo(3.34, 0.005));
    });

    test('แปลง HEX ไป-กลับไม่เพี้ยน', () {
      for (final h in ['#1F5FA8', '#000000', '#FFFFFF', '#E8CF6A']) {
        expect(colorToHex(colorFromHex(h)), h);
      }
    });
  });

  group('ชุดสีทั้ง 10 ธีม', () {
    final repo = loadTestThemes();

    test('มีครบ 10 ธีม ธีมละ 16 token', () {
      expect(repo.themeIds, hasLength(10));
      for (final id in repo.themeIds) {
        expect(repo.byId(id).toMap().keys, ColorTokens.names);
      }
    });

    test('ทุกคู่สีผ่านเกณฑ์ (26 คู่ × 10 ธีม = 260 คู่)', () {
      final fails = <String>[];
      var checked = 0;
      for (final id in repo.themeIds) {
        fails.addAll(failingPairs(id, repo.byId(id).toHexMap()));
        checked += contrastChecks.length;
      }
      expect(checked, 260);
      for (final f in fails) {
        // ignore: avoid_print
        print('FAIL $f');
      }
      expect(fails, isEmpty, reason: fails.join('\n'));
    });

    test('accent ทั้ง 3 แบบของ Normal ผ่านเกณฑ์ทั้ง Light และ Dark', () {
      final fails = <String>[];
      for (final b in Brightness.values) {
        for (final a in NormalAccent.values) {
          final hex = repo
              .tokensFor(VisionProfile.normal, b, accent: a)
              .toHexMap();
          fails.addAll(failingPairs('normal_${b.name}+${a.name}', hex));
        }
      }
      expect(fails, isEmpty, reason: fails.join('\n'));
    });

    test('accent มีผลเฉพาะโปรไฟล์ normal', () {
      final p = repo.tokensFor(VisionProfile.protanopia, Brightness.light,
          accent: NormalAccent.teal);
      expect(p, repo.byId('protanopia_light'));
    });

    test('ตัวตรวจจับคู่สีที่ต่ำกว่าเกณฑ์ได้จริง', () {
      final hex = repo.byId('normal_light').toHexMap()
        ..['textSecondary'] = '#AAAAAA';
      final fails = failingPairs('normal_light(แก้)', hex);
      expect(fails, isNotEmpty);
      expect(fails.first, contains('textSecondary / background'));
    });
  });

  test('assets/tokens ตรงกับ tools/theme_tokens.json', () {
    final asset = jsonDecode(File('assets/tokens/theme_tokens.json').readAsStringSync());
    final source = jsonDecode(File('tools/theme_tokens.json').readAsStringSync());
    expect(asset, source,
        reason: 'แก้สีที่ tools/theme_tokens.json แล้วคัดลอกมาที่ assets/tokens/');
  });
}
