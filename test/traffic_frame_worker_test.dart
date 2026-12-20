// ล็อกไฟจราจรแบบสด: งานบน worker isolate, การย่อภาพที่ใช้บัฟเฟอร์ซ้ำ,
// การหาตำแหน่งดวงไฟ และการเลือกระดับซูม
import 'dart:async';
import 'dart:io' show sleep;
import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/features/traffic/application/lit_blob.dart';
import 'package:colorsense_ai/features/traffic/application/live_traffic_lock_controller.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_frame_worker.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_light_model.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_signal_classifier.dart';
import 'package:colorsense_ai/features/traffic/presentation/live_traffic_lock_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Offset, Size;

import 'live_frames.dart';
import 'perf/legacy_live_pipeline.dart';

const _red = [0.02, 0.95, 0.02, 0.01];

/// โมเดลปลอมที่ส่งข้าม isolate ได้ (ไม่มีสถานะร่วมกับเทสต์)
class _FixedModel implements TrafficLightModel {
  _FixedModel(this.probabilities, {this.delay = Duration.zero});

  final List<double> probabilities;
  final Duration delay;
  Float32List? lastInput;

  @override
  List<double> predict(Float32List input) {
    lastInput = Float32List.fromList(input);
    if (delay > Duration.zero) sleep(delay); // จำลองโมเดลที่ใช้เวลานาน
    return probabilities;
  }

  @override
  void close() {}
}

TrafficLightModel _redModel() => _FixedModel(_red);
TrafficLightModel _slowRedModel() =>
    _FixedModel(_red, delay: const Duration(milliseconds: 150));
TrafficLightModel _brokenModel() => throw StateError('no model');

/// เฟรมที่วาดตามพิกัดของภาพตั้งตรง (สัดส่วน 0..1) แล้วแปลงเป็นภาพเซนเซอร์
LiveFrame uprightFrame(
  int uprightW,
  int uprightH,
  (int, int, int) Function(double fx, double fy) at, {
  int rotation = 0,
  bool yuv = false,
}) {
  final rotated = rotation % 180 != 0;
  final w = rotated ? uprightH : uprightW;
  final h = rotated ? uprightW : uprightH;
  (int, int, int) rgbAt(int x, int y) {
    final sx = (x + 0.5) / w, sy = (y + 0.5) / h;
    // ย้อนกลับของ uprightToSensor
    final (fx, fy) = switch (rotation) {
      90 => (1 - sy, sx),
      180 => (1 - sx, 1 - sy),
      270 => (sy, 1 - sx),
      _ => (sx, sy),
    };
    return at(fx, fy);
  }

  return yuv
      ? yuvFrame(w, h, rgbAt, rotation: rotation)
      : bgraFrame(w, h, rgbAt, rotation: rotation);
}

/// ดวงไฟแดงกลมบนพื้นมืด จุดกลาง ([cx], [cy]) รัศมี [r] (สัดส่วนของด้านสั้น)
(int, int, int) Function(double, double) redLampAt(
  double cx,
  double cy,
  double r, {
  double aspect = 0.75,
}) => (fx, fy) {
  // ระยะในหน่วยของด้านสั้น
  final dx = (fx - cx) * (aspect < 1 ? 1 : aspect);
  final dy = (fy - cy) * (aspect < 1 ? 1 / aspect : 1);
  return dx * dx + dy * dy <= r * r ? (255, 30, 25) : (35, 35, 40);
};

void main() {
  group('ผลเท่าโค้ดเดิม (ปรับความเร็วแล้วค่าไม่เปลี่ยน)', () {
    final frames = <String, LiveFrame>{
      'YUV420 สลับ หมุน 90°': yuvFrame(
        96,
        72,
        (x, y) => ((x * 37) & 255, (y * 11) & 255, (x * y) & 255),
        rotation: 90,
      ),
      'YUV420 แยก plane หมุน 270°': yuvFrame(
        80,
        60,
        (x, y) => ((x * 5) & 255, (y * 9) & 255, (x + 3 * y) & 255),
        interleaved: false,
        rotation: 270,
      ),
      'NV21': nv21Frame(
        64,
        48,
        (x, y) => ((x * 13) & 255, (y * 17) & 255, (x ^ y) & 255),
      ),
      'BGRA หมุน 180°': bgraFrame(
        70,
        50,
        (x, y) => ((x * 3) & 255, (y * 5) & 255, (x * 7 + y) & 255),
        rotation: 180,
      ),
    };

    for (final MapEntry(key: name, value: frame) in frames.entries) {
      test('ย่อภาพจัตุรัส 224 และ sampleLiveFrame: $name', () {
        final legacy = legacyLiveFrameToImage(frame)!;
        final now = liveFrameToImage(frame)!;
        expect(now.width, legacy.width);
        expect(
          now.buffer.asUint8List(),
          legacy.buffer.asUint8List(),
          reason: 'ทุกพิกเซลต้องเท่าเดิม',
        );
        for (final (fx, fy) in [(0.5, 0.5), (0.2, 0.7), (0.9, 0.1)]) {
          final a = legacySampleLiveFrame(frame, fx: fx, fy: fy)!;
          final b = sampleLiveFrame(frame, fx: fx, fy: fy)!;
          // ค่าเฉลี่ยหลังตัดพิกเซลสุดขั้ว: ลำดับของพิกเซลที่สว่างเท่ากันอาจต่าง
          expect((a.r - b.r).abs(), lessThanOrEqualTo(1));
          expect((a.g - b.g).abs(), lessThanOrEqualTo(1));
          expect((a.b - b.b).abs(), lessThanOrEqualTo(1));
          expect(b.pixelCount, a.pixelCount);
        }
      });
    }

    test('normalizeInto เท่ากับ preprocess ของหน้าถ่ายภาพ', () {
      final image = liveFrameToImage(frames.values.first)!;
      final legacy = TrafficLightModelRunner.preprocess(image);
      final out = Float32List(legacy.length);
      TrafficLightModelRunner.normalizeInto(image.buffer.asUint8List(), out);
      expect(out, legacy);
    });

    test('ตัวประมวลผลใช้บัฟเฟอร์เดิมซ้ำ และให้อินพุตโมเดลเท่าโค้ดเดิม', () {
      final model = _FixedModel(_red);
      final p = TrafficFrameProcessor(model);
      for (final frame in frames.values) {
        final a = p.process(frame)!;
        final legacyImage = legacyLiveFrameToImage(frame)!;
        expect(
          model.lastInput,
          TrafficLightModelRunner.preprocess(legacyImage),
        );
        expect(
          a.colorCheck,
          const TrafficSignalClassifier().classify(legacyImage).signal,
        );
        expect(a.probabilities, _red);
      }
    });

    test('อ่านเฟรมอย่างเดียว ไม่แก้ไขบัฟเฟอร์ของเฟรม', () {
      final frame = frames.values.first;
      final before = [for (final p in frame.planes) List<int>.of(p.bytes)];
      TrafficFrameProcessor(_FixedModel(_red)).process(frame);
      LiveFramePacket.centerSquare(frame)!.open();
      sampleLiveFrame(frame);
      expect([for (final p in frame.planes) p.bytes], before);
    });
  });

  group('สำเนาเฟรมส่งข้าม isolate (LiveFramePacket)', () {
    for (final (name, make) in [
      (
        'YUV420 สลับ',
        (int w, int h, RgbAt c, int r) => yuvFrame(w, h, c, rotation: r),
      ),
      (
        'YUV420 แยก',
        (int w, int h, RgbAt c, int r) =>
            yuvFrame(w, h, c, rotation: r, interleaved: false),
      ),
      (
        'BGRA',
        (int w, int h, RgbAt c, int r) => bgraFrame(w, h, c, rotation: r),
      ),
      ('NV21', (int w, int h, RgbAt c, int r) => nv21Frame(w, h, c)),
    ]) {
      test('ตัดเฉพาะจัตุรัสกลางภาพ แล้วได้ภาพ 224 เท่าเฟรมเต็ม: $name', () {
        final frame = make(
          128,
          96,
          (x, y) => ((x * 29) & 255, (y * 7) & 255, (x * 3 + y) & 255),
          90,
        );
        final packet = LiveFramePacket.centerSquare(frame)!;
        expect(packet.width, 96);
        expect(packet.height, 96);
        expect(packet.sourceWidth, 128);
        // คัดลอกน้อยกว่าทั้งเฟรม
        final full = frame.planes.fold<int>(0, (n, p) => n + p.bytes.length);
        expect(packet.byteCount, lessThan(full));
        final cropped = packet.open();
        final a = LiveSquareSampler(32)..sample(frame);
        final b = LiveSquareSampler(32)..sample(cropped);
        expect(b.rgb, a.rgb);
      });
    }

    test('แถวสุดท้ายของ plane สีสั้นกว่า stride (Android): ไม่ crash', () {
      final f = yuvFrame(64, 48, solid(200, 40, 40));
      final u = f.planes[1];
      final short = LiveFrame(
        width: f.width,
        height: f.height,
        format: f.format,
        planes: [
          f.planes[0],
          LivePlane(
            bytes: Uint8List.sublistView(u.bytes, 0, u.bytes.length - 9),
            bytesPerRow: u.bytesPerRow,
            bytesPerPixel: 2,
          ),
          f.planes[2],
        ],
      );
      final opened = LiveFramePacket.centerSquare(short)!.open();
      expect(LiveSquareSampler(16).sample(opened), isTrue);
    });
  });

  group('หาตำแหน่งดวงไฟ (findLitBlob)', () {
    LiveSquareSampler render(
      (int, int, int) Function(double, double) at, {
      int size = 224,
    }) => LiveSquareSampler(size)..sample(uprightFrame(240, 240, at));

    test('ดวงไฟแดงดวงเดียวนอกกลางภาพ: หาเจอ ตำแหน่งและขนาดใกล้จริง', () {
      final s = render(redLampAt(0.7, 0.3, 0.06, aspect: 1));
      final blob = findLitBlob(s.rgb, 224, TrafficSignal.red)!;
      expect(blob.cx, closeTo(0.7, 0.02));
      expect(blob.cy, closeTo(0.3, 0.02));
      expect(blob.radius, closeTo(0.06, 0.02));
      expect(blob.share, 1.0);
    });

    test('สีไม่ตรงกับสีเป้า: ไม่เจอ', () {
      final s = render(redLampAt(0.5, 0.5, 0.06, aspect: 1));
      expect(findLitBlob(s.rgb, 224, TrafficSignal.green), isNull);
    });

    test('ไม่มีดวงไฟ / จุดเล็กเกินไป: ไม่เดา', () {
      expect(
        findLitBlob(render((_, _) => (35, 35, 40)).rgb, 224, TrafficSignal.red),
        isNull,
      );
      final tiny = render(redLampAt(0.5, 0.5, 0.008, aspect: 1));
      expect(findLitBlob(tiny.rgb, 224, TrafficSignal.red), isNull);
    });

    test('ดวงไฟสีเดียวกันสองดวงขนาดเท่ากัน: กำกวม ไม่เลือกให้', () {
      final a = redLampAt(0.3, 0.5, 0.05, aspect: 1);
      final b = redLampAt(0.7, 0.5, 0.05, aspect: 1);
      final s = render((fx, fy) {
        final p = a(fx, fy);
        return p.$1 > 200 ? p : b(fx, fy);
      });
      expect(findLitBlob(s.rgb, 224, TrafficSignal.red), isNull);
    });

    test('พื้นที่สีแดงใหญ่ (ผนัง ป้าย): ไม่ใช่ดวงไฟ', () {
      final s = render((fx, fy) => fx < 0.8 ? (230, 30, 30) : (35, 35, 40));
      expect(findLitBlob(s.rgb, 224, TrafficSignal.red), isNull);
    });

    test('ตัวประมวลผล: แปลงตำแหน่งเป็นสัดส่วนของภาพเต็ม ทุกองศาการหมุน', () {
      for (final rotation in [0, 90, 180, 270]) {
        // ภาพตั้งตรง 240x320 (แนวตั้ง) ดวงไฟที่ (0.62, 0.42)
        final frame = uprightFrame(
          240,
          320,
          redLampAt(0.62, 0.42, 0.05),
          rotation: rotation,
          yuv: rotation.isEven && rotation != 0,
        );
        final a = TrafficFrameProcessor(_FixedModel(_red)).process(frame)!;
        expect(a.uprightWidth, 240, reason: 'rotation $rotation');
        expect(a.uprightHeight, 320);
        final blob = a.blob!;
        expect(blob.cx, closeTo(0.62, 0.02), reason: 'rotation $rotation');
        expect(blob.cy, closeTo(0.42, 0.02), reason: 'rotation $rotation');
      }
    });

    test('โมเดลบอกไม่พบไฟ: ไม่หาตำแหน่ง', () {
      final frame = uprightFrame(240, 320, redLampAt(0.5, 0.5, 0.05));
      final a = TrafficFrameProcessor(
        _FixedModel(const [0.01, 0.01, 0.01, 0.97]),
      ).process(frame)!;
      expect(a.blob, isNull);
    });
  });

  group('worker isolate', () {
    final frame = uprightFrame(
      240,
      320,
      redLampAt(0.55, 0.45, 0.05),
      rotation: 90,
      yuv: true,
    );

    test('ผลจาก worker เท่ากับการวิเคราะห์บน isolate หลัก', () async {
      final worker = await IsolateTrafficFrameAnalyzer.spawn(_redModel);
      addTearDown(worker.close);
      final inline = InlineTrafficFrameAnalyzer(_redModel());
      final a = (await worker.analyze(frame))!;
      final b = (await inline.analyze(frame))!;
      expect(a.probabilities, b.probabilities);
      expect(a.colorCheck, b.colorCheck);
      expect(a.uprightWidth, b.uprightWidth);
      expect(a.blob!.cx, closeTo(b.blob!.cx, 0.01));
      expect(a.blob!.cy, closeTo(b.blob!.cy, 0.01));
    });

    test('ยังทำเฟรมก่อนไม่เสร็จ: ทิ้งเฟรมใหม่ทันที ไม่ต่อคิว', () async {
      final worker = await IsolateTrafficFrameAnalyzer.spawn(_slowRedModel);
      addTearDown(worker.close);
      final first = worker.analyze(frame);
      expect(worker.busy, isTrue);
      expect(await worker.analyze(frame), isNull);
      expect(await worker.analyze(frame), isNull);
      expect(await first, isNotNull);
      expect(worker.busy, isFalse);
      expect(await worker.analyze(frame), isNotNull);
    });

    test('isolate หลัก (UI) ไม่ถูกบล็อกระหว่างโมเดลทำงาน', () async {
      // โมเดลใช้เวลา 150 ms ต่อเฟรม
      final worker = await IsolateTrafficFrameAnalyzer.spawn(_slowRedModel);
      addTearDown(worker.close);
      final ticks = <Duration>[];
      final clock = Stopwatch()..start();
      final timer = Timer.periodic(
        const Duration(milliseconds: 4),
        (_) => ticks.add(clock.elapsed),
      );
      final submit = Stopwatch()..start();
      final pending = worker.analyze(frame);
      final submitMicros = submit.elapsedMicroseconds;
      final result = await pending;
      final total = clock.elapsed;
      timer.cancel();
      expect(result, isNotNull);
      expect(total, greaterThanOrEqualTo(const Duration(milliseconds: 150)));
      // ระหว่างนั้น event loop ของ isolate หลักยังเดินตลอด (ช่องว่างไม่เกิน ~1 frame)
      var maxGap = Duration.zero;
      for (var i = 1; i < ticks.length; i++) {
        final gap = ticks[i] - ticks[i - 1];
        if (gap > maxGap) maxGap = gap;
      }
      expect(ticks.length, greaterThan(15));
      expect(maxGap, lessThan(const Duration(milliseconds: 60)));
      // เธรดหลักใช้เวลาแค่คัดลอก + ส่งเฟรม
      expect(submitMicros, lessThan(20000));

      // เทียบ: วิเคราะห์บน isolate หลักบล็อกทั้ง 150 ms
      final inline = InlineTrafficFrameAnalyzer(_slowRedModel());
      final blocked = Stopwatch()..start();
      await inline.analyze(frame);
      expect(
        blocked.elapsed,
        greaterThanOrEqualTo(const Duration(milliseconds: 150)),
      );
    });

    test('ปิดแล้ว: งานค้างได้ null และเฟรมใหม่ถูกทิ้ง', () async {
      final worker = await IsolateTrafficFrameAnalyzer.spawn(_slowRedModel);
      final pending = worker.analyze(frame);
      await worker.close();
      expect(await pending, isNull);
      expect(await worker.analyze(frame), isNull);
    });

    test('สร้างโมเดลใน worker ไม่ได้: spawn โยน exception', () async {
      await expectLater(
        IsolateTrafficFrameAnalyzer.spawn(_brokenModel),
        throwsStateError,
      );
    });
  });

  group('เลือกระดับซูมเมื่อล็อก (lockZoomFactor)', () {
    test('ไม่รู้ตำแหน่งดวงไฟ: ซูม 2 เท่าเข้าหากรอบเล็งกลางจอ', () {
      expect(lockZoomFactor(null), 2.0);
      expect(lockZoomFactor(const LiveTrafficTarget.reticle()), 2.0);
    });

    test('ดวงไฟเล็กกลางจอ: ซูมเต็ม 2 เท่า', () {
      expect(
        lockZoomFactor(
          const LiveTrafficTarget(cx: 0.5, cy: 0.5, radius: 0.04, aspect: 0.75),
        ),
        2.0,
      );
    });

    test('ดวงไฟอยู่ค่อนขอบ: ซูมน้อยลงพอให้ยังอยู่ในจอ', () {
      const t = LiveTrafficTarget(
        cx: 0.68,
        cy: 0.5,
        radius: 0.04,
        aspect: 0.75,
      );
      final f = lockZoomFactor(t);
      expect(f, lessThan(2.0));
      expect(f, greaterThan(1.0));
      // หลังซูม ขอบดวงไฟยังห่างกลางจอไม่เกินส่วนที่มองเห็น (~28% ของความกว้าง)
      expect(((t.cx - 0.5).abs() + 0.04) * f, lessThanOrEqualTo(0.28 + 1e-9));
    });

    test('ดวงไฟใหญ่อยู่แล้ว / อยู่ริมขอบ: ไม่ซูม', () {
      expect(
        lockZoomFactor(
          const LiveTrafficTarget(cx: 0.5, cy: 0.5, radius: 0.25, aspect: 0.75),
        ),
        1.0,
      );
      expect(
        lockZoomFactor(
          const LiveTrafficTarget(
            cx: 0.95,
            cy: 0.5,
            radius: 0.04,
            aspect: 0.75,
          ),
        ),
        1.0,
      );
    });
  });

  test('ตำแหน่งบนจอแบบ cover: กลางภาพอยู่กลางจอ ด้านกว้างถูกตัด', () {
    const size = Size(360, 640);
    expect(coverToScreen(size, 0.75, 0.5, 0.5), const Offset(180, 320));
    // ภาพ 3:4 บนจอ 9:16: สูงเต็มจอ กว้าง 480 ถูกตัดซ้ายขวาข้างละ 60
    expect(coverToScreen(size, 0.75, 0, 0), const Offset(-60, 0));
    expect(coverToScreen(size, 0.75, 1, 1), const Offset(420, 640));
  });
}
