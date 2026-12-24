import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart' show immutable;

import 'ai_mode.dart';
import 'offline/color_classifier.dart';
import 'offline/dominant_color.dart';
import 'offline/pixel_sampler.dart';
import 'offline/white_reference.dart';

/// ผลวิเคราะห์สีหนึ่งจุดของภาพ (รูปแบบ JSON ตาม PLAN หัวข้อ 3)
@immutable
class AnalysisResult {
  const AnalysisResult({
    required this.feature,
    required this.x,
    required this.y,
    required this.match,
    required this.source,
    required this.durationMs,
  });

  final String feature;

  /// จุดที่วัด เป็นสัดส่วน 0..1 ของภาพที่หมุนตาม EXIF แล้ว
  final double x;
  final double y;
  final ColorMatch match;

  /// 'offline' หรือ 'online'
  final String source;

  /// เวลาที่ใช้ตั้งแต่วัดสีถึงได้ผล (มิลลิวินาที)
  final int durationMs;

  RgbSample get rgb => match.rgb;
  String get hex => match.hex;
  double get confidence => match.confidence;

  Map<String, Object?> toJson() => {
    'feature': feature,
    'point': [x, y],
    'color': {
      'hex': match.hex,
      'rgb': [match.rgb.r, match.rgb.g, match.rgb.b],
      'lab': [
        for (final v in match.lab.toList()) double.parse(v.toStringAsFixed(1)),
      ],
    },
    'match': {
      'name_th': match.reference.nameTh,
      'name_en': match.reference.nameEn,
      'family': match.reference.family,
      'colorsym_code': match.reference.colorSymCode,
      'delta_e': double.parse(match.deltaE.toStringAsFixed(2)),
    },
    'confidence': double.parse(match.confidence.toStringAsFixed(2)),
    'source': source,
    'duration_ms': durationMs,
  };
}

/// ขั้นตอนวิเคราะห์สีแบบออฟไลน์: ภาพ + จุด → sampleDominantAt → classify → ผล
class AnalysisPipeline {
  AnalysisPipeline(this.classifier, {this.feature = 'smart_analysis'});

  final ColorClassifier classifier;
  final String feature;

  /// วิเคราะห์จุด ([fx], [fy]) เป็นสัดส่วน 0..1 ของ [image]
  ///
  /// อ่านพิกเซลอย่างเดียว ไม่แก้ไขภาพต้นฉบับ
  /// [white] ของสีขาวในภาพ ใช้ชดเชยแสงตอนเรียกชื่อสีเท่านั้น
  AnalysisResult analyze(
    img.Image image,
    double fx,
    double fy, {
    WhiteReference? white,
  }) {
    final stopwatch = Stopwatch()..start();
    final sample = sampleDominantAt(image, fx, fy);
    final match = classifier.classify(sample, white: white);
    stopwatch.stop();
    return AnalysisResult(
      feature: feature,
      x: fx,
      y: fy,
      match: match,
      source: AiMode.offline.name,
      durationMs: stopwatch.elapsedMilliseconds,
    );
  }

  /// หาสีเด่นในกรอบกลางภาพ (k-means k=3 บนภาพย่อ) แล้วจำแนกสี
  ///
  /// ใช้เมื่อผู้ใช้ไม่ได้แตะเลือกจุด จุดของผลคือกลางภาพ
  AnalysisResult analyzeDominant(img.Image image) {
    final stopwatch = Stopwatch()..start();
    final dominant = dominantColor(image);
    final match = classifier.classify(dominant.sample);
    stopwatch.stop();
    return AnalysisResult(
      feature: feature,
      x: 0.5,
      y: 0.5,
      match: match,
      source: AiMode.offline.name,
      durationMs: stopwatch.elapsedMilliseconds,
    );
  }
}

final analysisPipelineProvider = Provider<AnalysisPipeline>(
  (ref) => AnalysisPipeline(ref.watch(colorClassifierProvider)),
);
