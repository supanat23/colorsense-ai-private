import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/ai/offline/color_math.dart';

/// กฎทฤษฎีสีที่ใช้แนะนำ
enum HarmonyRule {
  /// สีกลาง (ขาว เทา ดำ กรมท่า เบจ) เข้ากับทุกสี
  neutral,

  /// สีตรงข้ามบนวงล้อสี (hue + 180°)
  complementary,

  /// สีใกล้เคียง (hue ± 30°)
  analogous,

  /// โทนเดียวกัน เปลี่ยนความสว่าง
  monochromatic,

  /// เสื้อผ้าเป็นสีกลาง: ใช้สีสดเป็นจุดเด่น
  accent,
}

/// สี LCh (CIELAB แบบพิกัดเชิงขั้ว) hue เป็นองศา 0–360
class Lch {
  const Lch(this.l, this.c, this.h);

  final double l;
  final double c;
  final double h;

  factory Lch.fromLab(Lab lab) {
    final c = math.sqrt(lab.a * lab.a + lab.b * lab.b);
    var h = math.atan2(lab.b, lab.a) * 180 / math.pi;
    if (h < 0) h += 360;
    return Lch(lab.l, c, h);
  }

  Lab toLab() {
    final rad = h * math.pi / 180;
    return Lab(l, c * math.cos(rad), c * math.sin(rad));
  }

  Lch rotate(double degrees) => Lch(l, c, (h + degrees) % 360);

  Lch withLightness(double value) => Lch(value.clamp(0, 100).toDouble(), c, h);
}

/// ชุดสีที่แนะนำหนึ่งชุด
class OutfitSuggestion {
  const OutfitSuggestion(this.rule, this.colors);

  final HarmonyRule rule;

  /// สีที่แนะนำ (snap เป็นสีใน color_references แล้ว)
  final List<ColorReference> colors;
}

/// แนะนำสีเสื้อผ้าที่เข้ากันด้วยกฎทฤษฎีสีบน LCh (ทำงานออฟไลน์ทั้งหมด)
class FashionAdvisor {
  FashionAdvisor(this.references);

  final List<ColorReference> references;

  /// สีกลางตามที่กำหนด
  static const neutralIds = ['white', 'grey', 'black', 'navy', 'beige'];

  /// ต่ำกว่านี้ถือว่าเสื้อผ้าเป็นสีกลาง (hue ไม่มีความหมาย)
  static const double neutralChroma = 12;

  /// ระยะ hue ของสีใกล้เคียง และการเปลี่ยนความสว่างของโทนเดียวกัน
  static const double analogousStep = 30;
  static const double monoStep = 25;

  ColorReference _ref(String id) => references.firstWhere((r) => r.id == id);

  /// สีอ้างอิงที่ใกล้ [target] ที่สุด (CIEDE2000) โดยไม่ซ้ำกับ [exclude]
  ColorReference snap(Lab target, {Set<String> exclude = const {}}) {
    ColorReference? best;
    var bestD = double.infinity;
    for (final r in references) {
      if (exclude.contains(r.id)) continue;
      final d = ciede2000(target, r.lab);
      if (d < bestD) {
        bestD = d;
        best = r;
      }
    }
    return best!;
  }

  /// แนะนำ 3–4 ชุดสำหรับเสื้อผ้าสี [garment] (Lab ที่วัดได้)
  /// [garmentRefId] คือสีอ้างอิงของเสื้อผ้า (ไม่แนะนำสีเดียวกันซ้ำ)
  List<OutfitSuggestion> suggest(Lab garment, {required String garmentRefId}) {
    final lch = Lch.fromLab(garment);
    final used = {garmentRefId};
    ColorReference pick(Lab target) {
      final r = snap(target, exclude: used);
      used.add(r.id);
      return r;
    }

    final suggestions = <OutfitSuggestion>[
      OutfitSuggestion(HarmonyRule.neutral, _neutrals(lch, garmentRefId)),
    ];
    used.addAll(suggestions.first.colors.map((c) => c.id));

    if (lch.c < neutralChroma) {
      // เสื้อผ้าสีกลาง: hue ไม่มีความหมาย ใช้สีสดเป็นจุดเด่นแทนสีตรงข้าม/ใกล้เคียง
      suggestions.add(
        OutfitSuggestion(HarmonyRule.accent, [
          for (final id in ['red', 'bright_blue', 'green'])
            if (!used.contains(id)) _ref(id),
        ]),
      );
    } else {
      suggestions.add(
        OutfitSuggestion(HarmonyRule.complementary, [
          pick(lch.rotate(180).toLab()),
        ]),
      );
      suggestions.add(
        OutfitSuggestion(HarmonyRule.analogous, [
          pick(lch.rotate(-analogousStep).toLab()),
          pick(lch.rotate(analogousStep).toLab()),
        ]),
      );
    }

    // โทนเดียวกัน: สว่างขึ้นและเข้มลง (ไม่เกินช่วงที่ยังเห็นเป็นสี)
    final lighter = lch.withLightness(math.min(lch.l + monoStep, 92));
    final darker = lch.withLightness(math.max(lch.l - monoStep, 12));
    suggestions.add(
      OutfitSuggestion(HarmonyRule.monochromatic, [
        pick(lighter.toLab()),
        pick(darker.toLab()),
      ]),
    );
    return suggestions;
  }

  /// สีกลาง 2 สีที่ต่างความสว่างจากเสื้อผ้ามากที่สุด (ให้ดูตัดกันชัด)
  List<ColorReference> _neutrals(Lch garment, String garmentRefId) {
    final candidates =
        [
          for (final id in neutralIds)
            if (id != garmentRefId) _ref(id),
        ]..sort(
          (x, y) => (y.lab.l - garment.l).abs().compareTo(
            (x.lab.l - garment.l).abs(),
          ),
        );
    return candidates.take(2).toList();
  }
}

final fashionAdvisorProvider = Provider<FashionAdvisor>(
  (ref) => FashionAdvisor(ref.watch(colorClassifierProvider).references),
);
