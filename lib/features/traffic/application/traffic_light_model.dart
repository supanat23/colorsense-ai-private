import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/ai/offline/hsv.dart';
import 'traffic_signal_classifier.dart';

/// คลาสของโมเดล Teachable Machine ตามลำดับ `labels` ใน
/// assets/models/traffic_light_metadata.json
/// (ไฟเขียว, ไฟแดง, ไฟเหลือง, ไม่พบไฟจราจร) ห้ามสลับลำดับ
enum TrafficLightClass { green, red, yellow, noLight }

/// คำตอบของโมเดลหลังผ่านเกณฑ์ความมั่นใจ
enum TrafficModelVerdict { red, yellow, green, noLight, unsure }

class TrafficLightModelResult {
  const TrafficLightModelResult({
    required this.verdict,
    required this.top,
    required this.confidence,
    required this.probabilities,
  });

  final TrafficModelVerdict verdict;

  /// คลาสที่ได้คะแนนสูงสุด (แม้ verdict เป็น unsure)
  final TrafficLightClass top;

  /// ความน่าจะเป็นของ [top] 0..1
  final double confidence;

  /// ความน่าจะเป็นทุกคลาส ตามลำดับ [TrafficLightClass.values]
  final List<double> probabilities;

  /// สีไฟที่โมเดลฟันธง (null เมื่อไม่พบไฟหรือไม่แน่ใจ)
  TrafficSignal? get signal => switch (verdict) {
    TrafficModelVerdict.red => TrafficSignal.red,
    TrafficModelVerdict.yellow => TrafficSignal.yellow,
    TrafficModelVerdict.green => TrafficSignal.green,
    _ => null,
  };
}

/// โมเดลจำแนกภาพไฟจราจร (Teachable Machine, MobileNet 224x224) แปลงเป็น TFLite
///
/// เป็นตัวช่วยเสริม ผลหลักของหน้าจราจรยังมาจาก [TrafficSignalClassifier]
abstract interface class TrafficLightModel {
  /// [input] ขนาด 224*224*3 (RGB, ค่า -1..1) คืนความน่าจะเป็น 4 คลาส
  List<double> predict(Float32List input);

  void close();
}

class TrafficLightModelRunner {
  const TrafficLightModelRunner._();

  static const int inputSize = 224;
  static const int classCount = 4;

  /// ต่ำกว่านี้ถือว่าไม่แน่ใจ ไม่ฟันธง
  static const double minConfidence = 0.8;

  /// แปลงความน่าจะเป็นเป็นคำตอบ
  static TrafficLightModelResult interpret(
    List<double> probabilities, {
    double threshold = minConfidence,
  }) {
    if (probabilities.length != classCount) {
      throw ArgumentError.value(probabilities.length, 'probabilities');
    }
    var best = 0;
    for (var i = 1; i < classCount; i++) {
      if (probabilities[i] > probabilities[best]) best = i;
    }
    final top = TrafficLightClass.values[best];
    final confidence = probabilities[best];
    final verdict = !(confidence >= threshold)
        ? TrafficModelVerdict.unsure
        : switch (top) {
            TrafficLightClass.green => TrafficModelVerdict.green,
            TrafficLightClass.red => TrafficModelVerdict.red,
            TrafficLightClass.yellow => TrafficModelVerdict.yellow,
            TrafficLightClass.noLight => TrafficModelVerdict.noLight,
          };
    return TrafficLightModelResult(
      verdict: verdict,
      top: top,
      confidence: confidence,
      probabilities: List.unmodifiable(probabilities),
    );
  }

  /// เตรียมอินพุตแบบเดียวกับ Teachable Machine
  ///
  /// ตัดสี่เหลี่ยมจัตุรัสเต็มด้านสั้นของภาพ ให้จุดที่เลือก ([cx], [cy]) อยู่กลาง
  /// (เลื่อนให้อยู่ในภาพ ถ้าเลือกกลางภาพจะเท่ากับการตัดกลางภาพของ TM)
  /// ย่อเป็น 224x224 โดยเฉลี่ยพิกเซลย่อย แล้ว normalize เป็น (x - 127.5) / 127.5
  /// อ่านภาพอย่างเดียว ไม่แก้ไขพิกเซลของภาพต้นฉบับ
  static Float32List preprocess(
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
  }) {
    final region = AimRegion.of(image, cx, cy, 1);
    final out = Float32List(inputSize * inputSize * 3);
    final scale = region.size / inputSize;
    final n = scale.ceil().clamp(1, 4);
    final maxX = region.left + region.size - 1;
    final maxY = region.top + region.size - 1;
    var i = 0;
    for (var oy = 0; oy < inputSize; oy++) {
      for (var ox = 0; ox < inputSize; ox++) {
        var r = 0.0, g = 0.0, b = 0.0;
        for (var sy = 0; sy < n; sy++) {
          final y = math.min(
            maxY,
            region.top + ((oy + (sy + 0.5) / n) * scale).floor(),
          );
          for (var sx = 0; sx < n; sx++) {
            final x = math.min(
              maxX,
              region.left + ((ox + (sx + 0.5) / n) * scale).floor(),
            );
            final p = image.getPixel(x, y);
            r += p.r;
            g += p.g;
            b += p.b;
          }
        }
        final count = n * n;
        out[i++] = (r / count - 127.5) / 127.5;
        out[i++] = (g / count - 127.5) / 127.5;
        out[i++] = (b / count - 127.5) / 127.5;
      }
    }
    return out;
  }

  /// normalize ภาพ RGB ขนาด [inputSize] x [inputSize] ที่ย่อแล้ว ([rgb] ทีละแถว)
  /// ลง [out] แบบเดียวกับ [preprocess] (x - 127.5) / 127.5 โดยไม่จองหน่วยความจำใหม่
  static void normalizeInto(Uint8List rgb, Float32List out) {
    final n = inputSize * inputSize * 3;
    if (rgb.length < n || out.length < n) {
      throw ArgumentError('expected $n values');
    }
    for (var i = 0; i < n; i++) {
      out[i] = (rgb[i] - 127.5) / 127.5;
    }
  }

  static TrafficLightModelResult run(
    TrafficLightModel model,
    img.Image image, {
    double cx = 0.5,
    double cy = 0.5,
  }) => interpret(model.predict(preprocess(image, cx: cx, cy: cy)));
}

/// รันโมเดลด้วย LiteRT (flutter_litert) บนเครื่อง ไม่ส่งภาพออกนอกเครื่อง
class LiteRtTrafficLightModel implements TrafficLightModel {
  LiteRtTrafficLightModel.fromBuffer(Uint8List bytes)
    : _interpreter = Interpreter.fromBuffer(
        bytes,
        options: InterpreterOptions()..threads = 2,
      ) {
    final input = _interpreter.getInputTensor(0).shape;
    final output = _interpreter.getOutputTensor(0).shape;
    const size = TrafficLightModelRunner.inputSize;
    if (!listEquals(input, const [1, size, size, 3]) ||
        !listEquals(output, const [1, TrafficLightModelRunner.classCount])) {
      _interpreter.close();
      throw StateError('unexpected model shape $input -> $output');
    }
  }

  final Interpreter _interpreter;

  @override
  List<double> predict(Float32List input) {
    _interpreter.getInputTensor(0).asFloat32View().setAll(0, input);
    _interpreter.invoke();
    return List<double>.of(_interpreter.getOutputTensor(0).asFloat32View());
  }

  @override
  void close() => _interpreter.close();
}

const trafficLightModelAsset = 'assets/models/traffic_light.tflite';

/// โหลดโมเดลครั้งแรกที่ใช้ ถ้าโหลดไม่ได้ (เช่น เครื่องไม่รองรับ) คืน null
/// หน้าจราจรยังใช้การวิเคราะห์สีได้ตามปกติ
final trafficLightModelProvider = FutureProvider<TrafficLightModel?>((
  ref,
) async {
  try {
    final data = await rootBundle.load(trafficLightModelAsset);
    final model = LiteRtTrafficLightModel.fromBuffer(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    ref.onDispose(model.close);
    return model;
  } catch (e) {
    debugPrint('traffic light model unavailable: $e');
    return null;
  }
});
