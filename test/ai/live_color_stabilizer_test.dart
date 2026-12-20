// โหมดสีสด: ทำให้นิ่ง (EMA + hysteresis), จำกัดอัตราเฟรม, ตัวควบคุมสตรีม
import 'package:colorsense_ai/core/ai/offline/live_color_stabilizer.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:colorsense_ai/features/smart_analysis/application/live_color_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../capture_harness.dart';
import '../helpers.dart';
import '../live_frames.dart';

void main() {
  final classifier = loadTestClassifier();
  const red = RgbSample(204, 51, 51);
  const blue = RgbSample(51, 102, 204);
  String idOf(RgbSample s) => classifier.classify(s).reference.id;

  group('LiveColorStabilizer', () {
    test('ผลแรกแสดงทันที', () {
      final s = LiveColorStabilizer(classifier.classify);
      expect(s.stable, isNull);
      expect(s.add(red), isTrue);
      expect(s.stable!.reference.id, idOf(red));
    });

    test('เฟรมผิดปกติเฟรมเดียว (เช่น มือบัง) ไม่ทำให้ชื่อสีกะพริบ', () {
      final s = LiveColorStabilizer(classifier.classify);
      s.add(red);
      for (var i = 0; i < 10; i++) {
        s.add(red);
      }
      for (var i = 0; i < 5; i++) {
        expect(s.add(blue), isFalse);
        expect(s.add(red), isFalse);
        expect(s.add(red), isFalse);
      }
      expect(s.stable!.reference.id, idOf(red));
    });

    test('สีสลับไปมาทุกเฟรม: ไม่เปลี่ยนชื่อสีที่แสดงทุกเฟรม', () {
      final s = LiveColorStabilizer(classifier.classify);
      var changes = 0;
      for (var i = 0; i < 40; i++) {
        if (s.add(i.isEven ? red : blue)) changes++;
      }
      // ผลแรก + เปลี่ยนไปยังค่าเฉลี่ยกลาง ๆ อย่างมากไม่กี่ครั้ง
      expect(changes, lessThanOrEqualTo(3));
    });

    test('เล็งสีใหม่ค้างไว้: เปลี่ยนเป็นสีใหม่ และต้องคงที่ 3 ครั้งก่อน', () {
      final s = LiveColorStabilizer(classifier.classify);
      s.add(red);
      var changes = 0;
      String? lastShown;
      for (var i = 0; i < 25; i++) {
        if (s.add(blue)) {
          changes++;
          lastShown = s.stable!.reference.id;
        }
      }
      expect(lastShown, idOf(blue));
      expect(changes, lessThanOrEqualTo(3));
    });

    test('hysteresis: ต้องได้ผลใหม่ติดกันครบ requiredStreak ครั้ง', () {
      // alpha 1 = ไม่เฉลี่ย ทดสอบ hysteresis อย่างเดียว
      final s = LiveColorStabilizer(
        classifier.classify,
        alpha: 1,
        requiredStreak: 3,
      );
      s.add(red);
      expect(s.add(blue), isFalse);
      expect(s.add(blue), isFalse);
      expect(s.stable!.reference.id, idOf(red));
      expect(s.add(blue), isTrue);
      expect(s.stable!.reference.id, idOf(blue));
      // ขาดตอน: นับใหม่
      expect(s.add(red), isFalse);
      expect(s.add(blue), isFalse);
      expect(s.add(red), isFalse);
      expect(s.add(red), isFalse);
      expect(s.add(red), isTrue);
    });

    test('EMA เฉลี่ยค่าสี', () {
      final s = LiveColorStabilizer(classifier.classify, alpha: 0.5);
      s.add(const RgbSample(100, 100, 100));
      s.add(const RgbSample(200, 0, 100));
      expect(s.smoothed, const RgbSample(150, 50, 100));
    });

    test('reset ล้างค่า', () {
      final s = LiveColorStabilizer(classifier.classify)..add(red);
      s.reset();
      expect(s.stable, isNull);
      expect(s.smoothed, isNull);
    });
  });

  group('FrameThrottle', () {
    test('ไม่เร็วกว่า 220ms และทิ้งเฟรมระหว่างที่ยังประมวลผล', () {
      var now = Duration.zero;
      final t = FrameThrottle(now: () => now);
      expect(liveMinFrameInterval, const Duration(milliseconds: 220));
      expect(t.tryBegin(), isTrue);
      t.end();
      now = const Duration(milliseconds: 100);
      expect(t.tryBegin(), isFalse);
      now = const Duration(milliseconds: 220);
      expect(t.tryBegin(), isTrue);
      // ยังไม่ end: ทิ้งเฟรมแม้เวลาผ่านไปนานแล้ว
      now = const Duration(seconds: 2);
      expect(t.busy, isTrue);
      expect(t.tryBegin(), isFalse);
      t.end();
      expect(t.tryBegin(), isTrue);
    });

    test('กล้อง 30fps นาน 1 วินาที ประมวลผลไม่เกิน 5 เฟรม', () {
      var now = Duration.zero;
      final t = FrameThrottle(now: () => now);
      var processed = 0;
      for (var i = 0; i < 30; i++) {
        now = Duration(microseconds: (i * 1000000 / 30).round());
        if (t.tryBegin()) {
          processed++;
          t.end();
        }
      }
      expect(processed, inInclusiveRange(4, 5));
    });
  });

  group('LiveColorController', () {
    Future<(LiveColorController, FakeCamera)> started({
      bool supported = true,
      bool throws = false,
      Duration Function()? now,
      LiveColorConfig config = const LiveColorConfig(
        minFrameInterval: Duration.zero,
      ),
    }) async {
      final camera = FakeCamera(
        liveSupported: supported,
        liveStartThrows: throws,
      );
      await camera.initialize();
      final c = LiveColorController(
        classifier: classifier,
        config: config,
        now: now,
      );
      addTearDown(c.dispose);
      await c.start(camera);
      return (c, camera);
    }

    test('เริ่ม → ได้ชื่อสี → หยุดแล้วเฟรมที่มาทีหลังถูกทิ้ง', () async {
      final (c, camera) = await started();
      expect(c.value.status, LiveColorStatus.running);
      expect(camera.streaming, isTrue);
      expect(c.value.match, isNull);

      camera.emit(solidFrame(204, 51, 51));
      expect(c.value.match!.reference.id, idOf(red));

      final emitter = camera.emit;
      await c.stop();
      expect(camera.streaming, isFalse);
      expect(camera.liveStops, 1);
      expect(c.value.status, LiveColorStatus.idle);
      expect(c.value.match, isNull);
      emitter(solidFrame(51, 102, 204));
      expect(c.value.match, isNull);
    });

    test('แจ้ง UI เฉพาะเมื่อชื่อสีเปลี่ยน ไม่ใช่ทุกเฟรม', () async {
      final (c, camera) = await started();
      var notifications = 0;
      c.addListener(() => notifications++);
      for (var i = 0; i < 20; i++) {
        camera.emit(solidFrame(204, 51, 51));
      }
      expect(c.processedFrames, 20);
      expect(notifications, 1);
    });

    test('จำกัดอัตราเฟรมด้วยค่าเริ่มต้น (~4.5 fps)', () async {
      var now = Duration.zero;
      final (c, camera) = await started(
        now: () => now,
        config: const LiveColorConfig(),
      );
      for (var i = 0; i < 60; i++) {
        now = Duration(microseconds: (i * 1000000 / 30).round());
        camera.emit(solidFrame(204, 51, 51));
      }
      expect(c.processedFrames, inInclusiveRange(9, 10));
    });

    test('กล้องไม่รองรับสตรีมภาพ: unavailable และไม่เริ่มสตรีม', () async {
      final (c, camera) = await started(supported: false);
      expect(c.value.status, LiveColorStatus.unavailable);
      expect(camera.liveStarts, 0);
    });

    test('startImageStream โยน exception: unavailable ไม่ crash', () async {
      final (c, camera) = await started(throws: true);
      expect(c.value.status, LiveColorStatus.unavailable);
      expect(camera.streaming, isFalse);
    });

    test('dispose หยุดสตรีม', () async {
      final camera = FakeCamera();
      await camera.initialize();
      final c = LiveColorController(classifier: classifier);
      await c.start(camera);
      expect(camera.streaming, isTrue);
      c.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(camera.streaming, isFalse);
    });
  });
}
