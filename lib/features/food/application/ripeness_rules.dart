import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai/offline/hsv.dart';

/// ระดับความสุก
enum RipenessStage { unripe, ripening, ripe, overripe, unknown }

enum FoodKind { fruit, meat }

/// เงื่อนไขสีหนึ่งช่วง (ทุกค่าที่กำหนดต้องตรง)
class HsvRange {
  const HsvRange({
    this.hueFrom,
    this.hueTo,
    this.sMin = 0,
    this.sMax = 1,
    this.vMin = 0,
    this.vMax = 1,
  });

  factory HsvRange.fromJson(Map<String, dynamic> j) {
    final hue = (j['hue'] as List?)?.cast<num>();
    return HsvRange(
      hueFrom: hue?[0].toDouble(),
      hueTo: hue?[1].toDouble(),
      sMin: (j['s_min'] as num? ?? 0).toDouble(),
      sMax: (j['s_max'] as num? ?? 1).toDouble(),
      vMin: (j['v_min'] as num? ?? 0).toDouble(),
      vMax: (j['v_max'] as num? ?? 1).toDouble(),
    );
  }

  final double? hueFrom;
  final double? hueTo;
  final double sMin;
  final double sMax;
  final double vMin;
  final double vMax;

  bool matches(Hsv p) {
    if (p.s < sMin || p.s > sMax || p.v < vMin || p.v > vMax) return false;
    if (hueFrom == null) return true;
    return hueFrom! <= hueTo!
        ? p.h >= hueFrom! && p.h < hueTo!
        : p.h >= hueFrom! || p.h < hueTo!;
  }
}

/// กลุ่มสีของผิว เช่น เขียว เหลือง จุดดำ
class SkinColorClass {
  const SkinColorClass(this.id, this.refId, this.match);

  factory SkinColorClass.fromJson(Map<String, dynamic> j) =>
      SkinColorClass(j['id'] as String, j['ref'] as String, [
        for (final m in j['match'] as List)
          HsvRange.fromJson(m as Map<String, dynamic>),
      ]);

  final String id;

  /// id ใน color_references (ใช้แสดงชื่อสีพร้อม ColorADD)
  final String refId;
  final List<HsvRange> match;

  bool matches(Hsv p) => match.any((r) => r.matches(p));
}

/// กฎหนึ่งข้อ: ทุกเงื่อนไขต้องตรง
class RipenessRule {
  const RipenessRule(this.stage, {this.min = const {}, this.max = const {}});

  factory RipenessRule.fromJson(Map<String, dynamic> j) => RipenessRule(
    RipenessStage.values.byName(j['stage'] as String),
    min: _thresholds(j['min']),
    max: _thresholds(j['max']),
  );

  static Map<String, double> _thresholds(Object? j) => {
    for (final e in (j as Map<String, dynamic>? ?? {}).entries)
      e.key: (e.value as num).toDouble(),
  };

  final RipenessStage stage;

  /// key เป็น id ของกลุ่มสี หรือหลายกลุ่มรวมกันด้วย + เช่น `yellow+orange`
  final Map<String, double> min;
  final Map<String, double> max;

  static double shareOf(String key, Map<String, double> shares) =>
      key.split('+').fold(0.0, (sum, id) => sum + (shares[id] ?? 0));

  /// ระยะห่างที่น้อยที่สุดจากเกณฑ์ (ติดลบ = ไม่ผ่าน)
  double margin(Map<String, double> shares) {
    var m = double.infinity;
    for (final e in min.entries) {
      final d = shareOf(e.key, shares) - e.value;
      if (d < m) m = d;
    }
    for (final e in max.entries) {
      final d = e.value - shareOf(e.key, shares);
      if (d < m) m = d;
    }
    return m;
  }

  bool matches(Map<String, double> shares) => margin(shares) >= 0;
}

/// ชนิดอาหารและกฎของมัน
class FoodType {
  const FoodType({
    required this.id,
    required this.kind,
    required this.nameTh,
    required this.nameEn,
    required this.aim,
    required this.minCoverage,
    required this.classes,
    required this.rules,
    this.noteTh,
    this.noteEn,
  });

  factory FoodType.fromJson(Map<String, dynamic> j) => FoodType(
    id: j['id'] as String,
    kind: FoodKind.values.byName(j['kind'] as String),
    nameTh: j['name_th'] as String,
    nameEn: j['name_en'] as String,
    aim: (j['aim'] as num).toDouble(),
    minCoverage: (j['min_coverage'] as num).toDouble(),
    classes: [
      for (final c in j['classes'] as List)
        SkinColorClass.fromJson(c as Map<String, dynamic>),
    ],
    rules: [
      for (final r in j['rules'] as List)
        RipenessRule.fromJson(r as Map<String, dynamic>),
    ],
    noteTh: j['note_th'] as String?,
    noteEn: j['note_en'] as String?,
  );

  final String id;
  final FoodKind kind;
  final String nameTh;
  final String nameEn;

  /// ขนาดกรอบเล็ง: สัดส่วนของด้านสั้นของภาพ
  final double aim;
  final double minCoverage;
  final List<SkinColorClass> classes;
  final List<RipenessRule> rules;
  final String? noteTh;
  final String? noteEn;

  String name(String languageCode) => languageCode == 'th' ? nameTh : nameEn;
  String? note(String languageCode) => languageCode == 'th' ? noteTh : noteEn;
}

/// กฎความสุกทั้งหมดจาก `assets/data/ripeness_rules.json`
class RipenessRules {
  RipenessRules(List<FoodType> foods) : foods = List.unmodifiable(foods);

  factory RipenessRules.fromJsonString(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return RipenessRules([
      for (final f in json['foods'] as List)
        FoodType.fromJson(f as Map<String, dynamic>),
    ]);
  }

  static const assetPath = 'assets/data/ripeness_rules.json';

  static Future<RipenessRules> load(AssetBundle bundle) async =>
      RipenessRules.fromJsonString(await bundle.loadString(assetPath));

  final List<FoodType> foods;

  FoodType? byId(String id) {
    for (final f in foods) {
      if (f.id == id) return f;
    }
    return null;
  }
}

/// กฎความสุกที่โหลดแล้ว (override ใน main และในเทสต์)
final ripenessRulesProvider = Provider<RipenessRules>(
  (ref) => throw UnimplementedError(
    'ต้อง override ripenessRulesProvider ด้วย RipenessRules ที่โหลดแล้ว',
  ),
);
