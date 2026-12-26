import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import 'color_math.dart';
import 'light_correction.dart';
import 'pixel_sampler.dart';

/// สีอ้างอิงหนึ่งสีจาก `assets/data/color_references.json`
@immutable
class ColorReference {
  ColorReference({
    required this.id,
    required this.nameTh,
    required this.nameEn,
    required this.hex,
    required this.family,
    required this.colorSymCode,
    List<String> samples = const [],
  }) : rgb = _parseHex(hex),
       lab = _labOfHex(hex),
       sampleLabs = List.unmodifiable(samples.map(_labOfHex));

  factory ColorReference.fromJson(Map<String, dynamic> json) => ColorReference(
    id: json['id'] as String,
    nameTh: json['name_th'] as String,
    nameEn: json['name_en'] as String,
    hex: (json['hex'] as String).toUpperCase(),
    family: json['family'] as String,
    colorSymCode: json['colorsym_code'] as String,
    samples: ((json['samples'] as List?) ?? const []).cast<String>(),
  );

  final String id;
  final String nameTh;
  final String nameEn;
  final String hex;

  /// ตระกูลสี เช่น red, blue, grey
  final String family;

  /// รหัสสัญลักษณ์ ColorSym ตัวอักษรเดียว เช่น R, B, A
  final String colorSymCode;
  final RgbSample rgb;
  final Lab lab;

  /// เฉดอื่นที่เรียกด้วยชื่อเดียวกัน (เช่น น้ำเงินสดกับน้ำเงินหม่น)
  /// ใช้จับคู่เท่านั้น สีที่ใช้แสดงยังเป็น [hex]
  final List<Lab> sampleLabs;

  /// ΔE00 จาก [measured] ถึงเฉดที่ใกล้ที่สุดของสีนี้
  double distanceTo(Lab measured) {
    var best = ciede2000(measured, lab);
    for (final s in sampleLabs) {
      final d = ciede2000(measured, s);
      if (d < best) best = d;
    }
    return best;
  }

  /// ชื่อสีตามภาษา ('th' ได้ชื่อไทย ภาษาอื่นได้ชื่ออังกฤษ)
  String nameFor(String languageCode) => languageCode == 'th' ? nameTh : nameEn;

  static RgbSample _parseHex(String hex) {
    final v = int.parse(hex.replaceFirst('#', ''), radix: 16);
    return RgbSample((v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF);
  }

  static Lab _labOfHex(String hex) {
    final c = _parseHex(hex);
    return rgbToLab(c.r, c.g, c.b);
  }
}

/// ระดับความมั่นใจของการจับคู่สี
enum ConfidenceLevel { high, medium, low }

/// สีอ้างอิงหนึ่งสีพร้อมระยะห่าง ΔE00 จากสีที่วัดได้
@immutable
class ReferenceDistance {
  const ReferenceDistance(this.reference, this.deltaE);

  final ColorReference reference;
  final double deltaE;
}

/// ผลการจับคู่สีที่วัดได้กับสีอ้างอิง
@immutable
class ColorMatch {
  const ColorMatch({
    required this.reference,
    required this.rgb,
    required this.lab,
    required this.deltaE,
    required this.confidence,
    required this.level,
    required this.alternatives,
    this.lightAdjusted = false,
  });

  /// สีอ้างอิงที่ใกล้ที่สุด
  final ColorReference reference;

  /// ค่าสีจริงที่วัดได้ (ไม่ผ่านธีม)
  final RgbSample rgb;
  final Lab lab;

  /// ΔE00 ระหว่างสีที่วัดได้กับเฉดที่ใกล้ที่สุดของ [reference]
  final double deltaE;

  /// ความมั่นใจ 0..1 (ยิ่ง ΔE น้อยยิ่งสูง)
  final double confidence;
  final ConfidenceLevel level;

  /// สีอ้างอิงที่ใกล้รองลงมา 3 อันดับ
  final List<ReferenceDistance> alternatives;

  /// ชื่อสีมาจากค่าที่ชดเชยแสงแล้ว (ส่วน [rgb] และ [lab] ยังเป็นค่าจริงจากภาพ)
  final bool lightAdjusted;

  String get hex => rgb.hex;
  String get family => reference.family;

  /// ความมั่นใจต่ำ: ให้แสดงว่า "ใกล้เคียง <ชื่อ>"
  bool get isApproximate => level == ConfidenceLevel.low;

  String nameFor(String languageCode) => reference.nameFor(languageCode);
}

/// ΔE ไม่เกินค่านี้ถือว่ามั่นใจสูง
const double highConfidenceMaxDeltaE = 5;

/// ΔE ไม่เกินค่านี้ (แต่เกินค่าสูง) ถือว่ามั่นใจปานกลาง
const double mediumConfidenceMaxDeltaE = 12;

/// ΔE ที่ความมั่นใจลดลงเหลือ 0
const double zeroConfidenceDeltaE = 25;

ConfidenceLevel confidenceLevelFor(double deltaE) {
  if (deltaE <= highConfidenceMaxDeltaE) return ConfidenceLevel.high;
  if (deltaE <= mediumConfidenceMaxDeltaE) return ConfidenceLevel.medium;
  return ConfidenceLevel.low;
}

/// แปลง ΔE เป็นความมั่นใจ 0..1 แบบเส้นตรง
///
/// ΔE 0 → 1.0, ΔE 5 → 0.8, ΔE 12 → 0.52, ΔE ≥ 25 → 0
double confidenceFor(double deltaE) =>
    (1 - deltaE / zeroConfidenceDeltaE).clamp(0.0, 1.0);

/// สีที่มืดกว่า L* นี้และมี chroma ต่ำกว่า [darkNeutralMaxChroma]
/// เรียกเป็นดำหรือเทาเท่านั้น สูงกว่านี้ตายังแยกออกว่าติดเขียว แดง หรือม่วง
const double darkNeutralMaxLightness = 30;
const double darkNeutralMaxChroma = 6;
const Set<String> _neutralFamilies = {'black', 'grey'};

/// จำแนกสีโดยหาสีอ้างอิงที่ ΔE00 น้อยที่สุด ทำงานในเครื่องทั้งหมด
class ColorClassifier {
  ColorClassifier(List<ColorReference> references)
    : references = List.unmodifiable(references) {
    if (references.isEmpty) {
      throw ArgumentError('ต้องมีสีอ้างอิงอย่างน้อย 1 สี');
    }
  }

  factory ColorClassifier.fromJsonString(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final colors = (json['colors'] as List)
        .cast<Map<String, dynamic>>()
        .map(ColorReference.fromJson)
        .toList();
    return ColorClassifier(colors);
  }

  static const assetPath = 'assets/data/color_references.json';

  static Future<ColorClassifier> load(AssetBundle bundle) async =>
      ColorClassifier.fromJsonString(await bundle.loadString(assetPath));

  final List<ColorReference> references;

  /// [light] ชดเชยแสงก่อนหาชื่อสี (ไม่เปลี่ยนค่าที่วัดได้)
  ColorMatch classify(RgbSample rgb, {LightCorrection? light}) {
    final lab = rgbToLab(rgb.r, rgb.g, rgb.b);
    final seen = light?.apply(rgb);
    final target = seen == null ? lab : rgbToLab(seen.r, seen.g, seen.b);
    final ranked = [
      for (final ref in references)
        ReferenceDistance(ref, ref.distanceTo(target)),
    ];
    // มืดและแทบไม่มีสี = ดำหรือเทา: สีจาง ๆ ระดับนี้มักมาจาก noise หรือแสง
    final neutral =
        target.l < darkNeutralMaxLightness &&
        math.sqrt(target.a * target.a + target.b * target.b) <
            darkNeutralMaxChroma;
    int tinted(ReferenceDistance d) =>
        neutral && !_neutralFamilies.contains(d.reference.family) ? 1 : 0;
    ranked.sort((x, y) {
      final byTint = tinted(x) - tinted(y);
      return byTint != 0 ? byTint : x.deltaE.compareTo(y.deltaE);
    });
    final best = ranked.first;
    return ColorMatch(
      reference: best.reference,
      rgb: rgb,
      lab: lab,
      deltaE: best.deltaE,
      confidence: confidenceFor(best.deltaE),
      level: confidenceLevelFor(best.deltaE),
      alternatives: List.unmodifiable(ranked.skip(1).take(3)),
      lightAdjusted: light != null,
    );
  }
}

/// ตัวจำแนกสีที่โหลดชุดสีอ้างอิงแล้ว (override ใน main และในเทสต์)
final colorClassifierProvider = Provider<ColorClassifier>(
  (ref) => throw UnimplementedError(
    'ต้อง override colorClassifierProvider ด้วย ColorClassifier ที่โหลดแล้ว',
  ),
);
