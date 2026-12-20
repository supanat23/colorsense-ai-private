// Benchmark ก่อน/หลังของการวิเคราะห์เฟรมภาพสด (รันใน flutter test ได้ ใช้โมเดลจริง
// ผ่าน LiteRT ถ้าโหลดได้) พิมพ์ตารางเวลาและตรวจว่าเธรดหลักไม่ต้องรอโมเดลแล้ว
//
// เฟรมสังเคราะห์ขนาดเท่ากล้องจริง (ResolutionPreset.high = 1280x720)
// ตัวเลขจากเครื่อง PC ในโหมด JIT ของ flutter test ใช้เทียบก่อน/หลัง ไม่ใช่เวลาบนมือถือ
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/live_target.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_frame_worker.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_light_model.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_signal_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../live_frames.dart';
import 'legacy_live_pipeline.dart';

class _ConstModel implements TrafficLightModel {
  @override
  List<double> predict(Float32List input) => const [0.1, 0.7, 0.1, 0.1];

  @override
  void close() {}
}

Uint8List? _modelBytes() {
  final f = File('assets/models/traffic_light.tflite');
  return f.existsSync() ? f.readAsBytesSync() : null;
}

/// โมเดลจริงถ้าสร้างได้บนเครื่องนี้ ไม่เช่นนั้นโมเดลปลอม (วัดเฉพาะงานรอบโมเดล)
TrafficLightModel Function() _modelFactory() {
  final bytes = _modelBytes();
  if (bytes != null) {
    try {
      LiteRtTrafficLightModel.fromBuffer(bytes).close();
      return liteRtModelFactory(bytes);
    } on Object {
      // ไม่มีไลบรารี LiteRT บนเครื่องนี้
    }
  }
  return _ConstModel.new;
}

double _median(List<int> xs) {
  final s = [...xs]..sort();
  return s[s.length ~/ 2].toDouble();
}

double _ms(double micros) => micros / 1000;

void main() {
  // Android YUV_420_888 (U/V สลับ) และ iOS BGRA ขนาด 1280x720 เซนเซอร์หมุน 90°
  (int, int, int) scene(int x, int y) {
    final dx = x - 700, dy = y - 330;
    if (dx * dx + dy * dy < 30 * 30) return (255, 40, 30);
    return ((x * 7) & 255, (y * 3) & 255, (x + y) & 255);
  }

  final frames = {
    'YUV420 1280x720': yuvFrame(1280, 720, scene, rotation: 90),
    'BGRA 1280x720': bgraFrame(1280, 720, scene, rotation: 90),
  };

  test('ไฟจราจร: เวลาบนเธรดหลักต่อเฟรม ก่อน vs หลัง', () async {
    final create = _modelFactory();
    final model = create();
    final realModel = model is LiteRtTrafficLightModel;
    const classifier = TrafficSignalClassifier();
    const n = 25;
    final report = StringBuffer()
      ..writeln()
      ..writeln(
        'model: ${realModel ? 'LiteRT (จริง)' : 'ปลอม'}, n=$n (median)',
      );

    for (final MapEntry(key: name, value: frame) in frames.entries) {
      // ก่อน: แปลงทั้งภาพ + preprocess + โมเดล + ตรวจสี บนเธรดหลัก
      List<int> legacy() {
        final times = <int>[];
        for (var i = 0; i < n + 3; i++) {
          final sw = Stopwatch()..start();
          final image = legacyLiveFrameToImage(frame)!;
          TrafficLightModelRunner.run(model, image);
          classifier.classify(image);
          if (i >= 3) times.add(sw.elapsedMicroseconds);
        }
        return times;
      }

      // หลัง (สำรอง): งานเดียวกันด้วยตัวประมวลผลที่ใช้บัฟเฟอร์ซ้ำ
      List<int> inline() {
        final p = TrafficFrameProcessor(model);
        final times = <int>[];
        for (var i = 0; i < n + 3; i++) {
          final sw = Stopwatch()..start();
          p.process(frame);
          if (i >= 3) times.add(sw.elapsedMicroseconds);
        }
        return times;
      }

      final before = _median(legacy());
      final after = _median(inline());

      // เฉพาะขั้นแปลง/ย่อภาพเป็น 224x224 + เตรียมอินพุตโมเดล (ไม่รวมโมเดล)
      final sampler = LiveSquareSampler(TrafficLightModelRunner.inputSize);
      final input = Float32List(sampler.rgb.length);
      final convBefore = <int>[], convAfter = <int>[];
      for (var i = 0; i < n + 3; i++) {
        var sw = Stopwatch()..start();
        TrafficLightModelRunner.preprocess(legacyLiveFrameToImage(frame)!);
        if (i >= 3) convBefore.add(sw.elapsedMicroseconds);
        sw = Stopwatch()..start();
        sampler.sample(frame);
        TrafficLightModelRunner.normalizeInto(sampler.rgb, input);
        if (i >= 3) convAfter.add(sw.elapsedMicroseconds);
      }

      // หลัง (ค่าเริ่มต้น): worker isolate เธรดหลักแค่คัดลอกจัตุรัสกลางภาพแล้วส่ง
      final worker = await IsolateTrafficFrameAnalyzer.spawn(create);
      final submit = <int>[], latency = <int>[], work = <int>[];
      for (var i = 0; i < n + 3; i++) {
        final sw = Stopwatch()..start();
        final pending = worker.analyze(frame);
        final s = worker.lastSubmitMicros;
        final result = await pending;
        if (i >= 3) {
          submit.add(s);
          latency.add(sw.elapsedMicroseconds);
          work.add(result!.workMicros);
        }
      }
      await worker.close();
      final packet = LiveFramePacket.centerSquare(frame)!;
      final full = frame.planes.fold<int>(0, (a, p) => a + p.bytes.length);

      report
        ..writeln('[$name]')
        ..writeln(
          '  แปลงภาพ→อินพุตโมเดล: ก่อน ${_ms(_median(convBefore)).toStringAsFixed(2)}'
          ' ms → หลัง ${_ms(_median(convAfter)).toStringAsFixed(2)} ms',
        )
        ..writeln(
          '  ก่อน  เธรดหลัก (แปลง+โมเดล+ตรวจสี): '
          '${_ms(before).toStringAsFixed(2)} ms',
        )
        ..writeln(
          '  หลัง  ตัวประมวลผลใหม่บน isolate เดียว: '
          '${_ms(after).toStringAsFixed(2)} ms',
        )
        ..writeln(
          '  หลัง  worker: เธรดหลัก ${_ms(_median(submit)).toStringAsFixed(3)} ms'
          ' (คัดลอก ${packet.byteCount ~/ 1024} KB จาก ${full ~/ 1024} KB)'
          ', ใน worker ${_ms(_median(work)).toStringAsFixed(2)} ms'
          ', ส่ง→ได้ผล ${_ms(_median(latency)).toStringAsFixed(2)} ms',
        );

      // เธรดหลักไม่ต้องรอแปลงภาพและโมเดลแล้ว
      expect(_median(submit), lessThan(before / 5), reason: name);
      // งานรอบโมเดลเร็วขึ้นด้วย (ไม่สร้าง img.Image / Pixel ต่อพิกเซล)
      expect(after, lessThan(before), reason: name);
      expect(_median(convAfter), lessThan(_median(convBefore)), reason: name);
    }
    model.close();
    print(report);
  });

  test('สีสด: เวลาวัดสีรอบจุดเล็งต่อเฟรม ก่อน vs หลัง', () {
    const n = 300;
    final report = StringBuffer()..writeln();
    for (final MapEntry(key: name, value: frame) in frames.entries) {
      List<int> run(Object? Function() f) {
        final times = <int>[];
        for (var i = 0; i < n + 20; i++) {
          final sw = Stopwatch()..start();
          f();
          if (i >= 20) times.add(sw.elapsedMicroseconds);
        }
        return times;
      }

      final before = _median(run(() => legacySampleLiveFrame(frame)));
      final after = _median(run(() => sampleLiveFrame(frame)));
      report.writeln(
        '[$name] sampleLiveFrame ก่อน ${before.toStringAsFixed(0)} µs'
        ' → หลัง ${after.toStringAsFixed(0)} µs',
      );
      // ไม่ใช่คอขวด (หลักสิบไมโครวินาที): ตรวจแค่ว่าไม่ช้าลงผิดปกติ
      expect(after, lessThan(before * 3 + 50), reason: name);

      // กรอบที่ย้ายได้ + สีเด่น (ใช้บัฟเฟอร์ซ้ำ) เทียบกับค่าเฉลี่ยตัดขอบเดิม
      final box = LiveBoxSampler();
      for (final size in LiveSampleSize.values) {
        final t = _median(
          run(
            () => box.sample(
              frame,
              fx: 0.3,
              fy: 0.6,
              fraction: size.baseFraction,
            ),
          ),
        );
        report.writeln(
          '[$name] LiveBoxSampler ${size.name} ${t.toStringAsFixed(0)} µs',
        );
        expect(t, lessThan(after * 6 + 400), reason: '$name ${size.name}');
      }
    }
    print(report);
  });
}
