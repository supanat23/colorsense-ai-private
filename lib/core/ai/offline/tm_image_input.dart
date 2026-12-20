import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

import 'hsv.dart';

/// ขนาดภาพอินพุตของโมเดล Teachable Machine (MobileNet)
const int tmInputSize = 224;

/// เตรียมอินพุตแบบเดียวกับ Teachable Machine
///
/// ตัดสี่เหลี่ยมจัตุรัสเต็มด้านสั้นของภาพ ให้จุดที่เลือก ([cx], [cy]) อยู่กลาง
/// (เลื่อนให้อยู่ในภาพ ถ้าเลือกกลางภาพจะเท่ากับการตัดกลางภาพของ TM)
/// ย่อเป็น 224x224 โดยเฉลี่ยพิกเซลย่อย แล้ว normalize เป็น (x - 127.5) / 127.5
/// อ่านภาพอย่างเดียว ไม่แก้ไขพิกเซลของภาพต้นฉบับ
Float32List tmPreprocess(img.Image image, {double cx = 0.5, double cy = 0.5}) {
  const inputSize = tmInputSize;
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

/// โมเดลจำแนกภาพ Teachable Machine ที่แปลงเป็น TFLite แล้ว
abstract interface class TmClassifier {
  /// [input] ขนาด 224*224*3 (RGB, ค่า -1..1) คืนความน่าจะเป็นทุกคลาส
  List<double> predict(Float32List input);

  void close();
}

/// รันโมเดลด้วย LiteRT (flutter_litert) บนเครื่อง ไม่ส่งภาพออกนอกเครื่อง
class LiteRtTmClassifier implements TmClassifier {
  LiteRtTmClassifier.fromBuffer(Uint8List bytes, {required int classCount})
    : _interpreter = Interpreter.fromBuffer(
        bytes,
        options: InterpreterOptions()..threads = 2,
      ) {
    final input = _interpreter.getInputTensor(0).shape;
    final output = _interpreter.getOutputTensor(0).shape;
    if (!listEquals(input, const [1, tmInputSize, tmInputSize, 3]) ||
        !listEquals(output, [1, classCount])) {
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
