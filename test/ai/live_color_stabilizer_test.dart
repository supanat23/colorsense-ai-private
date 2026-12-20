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

    test(
      'เล็งสีใหม่ค้างไว้: เปลี่ยนเป็นสีใหม่ครั้งเดียว ไม่ไหลผ่านสีกลาง ๆ',
      () {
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
        expect(changes, 1);
      },
    );

    test('ตอบสนองเร็ว: เล็งสีใหม่แล้วเปลี่ยนชื่อสีในเฟรมที่ 2', () {
      final s = LiveColorStabilizer(classifier.classify);
      s.add(red);
      for (var i = 0; i < 5; i++) {
        s.add(red);
      }
      expect(s.add(blue), isFalse); // เฟรมเดียวยังไม่เชื่อ
      expect(s.stable!.reference.id, idOf(red));
      expect(s.add(blue), isTrue); // เฟรมที่ 2 ยืนยัน: เปลี่ยนทันที
      expect(s.stable!.reference.id, idOf(blue));
      // ค่าสีข้ามไปที่สีใหม่เลย ไม่ค้างอยู่กลางทาง
      expect(s.smoothed, blue);
    });

    test(
      'เทียบค่าเดิม (EMA 0.35 + ต้องนิ่ง 3 ครั้ง): เร็วขึ้นอย่างน้อย 3 เท่า',
      () {
        int framesToSwitch(LiveColorStabilizer s) {
          for (var i = 0; i < 10; i++) {
            s.add(red);
          }
          for (var i = 1; i <= 50; i++) {
            s.add(blue);
            if (s.stable!.reference.id == idOf(blue)) return i;
          }
          return 999;
        }

        final before = framesToSwitch(
          LiveColorStabilizer(
            classifier.classify,
            alpha: 0.35,
            requiredStreak: 3,
            snapDistance: double.infinity,
          ),
        );
        final after = framesToSwitch(LiveColorStabilizer(classifier.classify));
        expect(after, 2);
        expect(before, greaterThanOrEqualTo(3 * after));
        // อัตราเฟรมเดิม 220 ms → ใหม่ 100 ms
        final beforeMs = before * 220;
        final afterMs = after * liveMinFrameInterval.inMilliseconds;
        expect(afterMs, lessThan(beforeMs / 4));
      },
    );

    test('ค่าแกว่งเล็กน้อย (noise ±10) รอบสีเดิม: ชื่อสีไม่เปลี่ยนเลย', () {
      final s = LiveColorStabilizer(classifier.classify);
      s.add(red);
      var changes = 0;
      for (var i = 0; i < 60; i++) {
        final d = (i * 7) % 21 - 10;
        if (s.add(RgbSample(red.r + d, red.g - d, red.b + d))) changes++;
      }
      expect(changes, 0);
      expect(s.stable!.reference.id, idOf(red));
    });

    test('เฟรมผิดปกติสองเฟรมติดที่ไม่ตรงกัน: ไม่เปลี่ยน', () {
      final s = LiveColorStabilizer(classifier.classify);
      s.add(red);
      expect(s.add(blue), isFalse);
      expect(s.add(const RgbSample(240, 240, 40)), isFalse);
      expect(s.add(red), isFalse);
      expect(s.stable!.reference.id, idOf(red));
      expect(s.smoothed, red);
    });

    test('hysteresis: ต้องได้ผลใหม่ติดกันครบ requiredStreak ครั้ง', () {
      // alpha 1 = ไม่เฉลี่ย ทดสอบ hysteresis อย่างเดียว
      final s = LiveColorStabilizer(
        classifier.classify,
        alpha: 1,
        requiredStreak: 3,
        snapDistance: double.infinity,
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
      final s = LiveColorStabilizer(
        classifier.classify,
        alpha: 0.5,
        snapDistance: double.infinity,
      );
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
    test('ไม่เร็วกว่า 100ms และทิ้งเฟรมระหว่างที่ยังประมวลผล', () {
      var now = Duration.zero;
      final t = FrameThrottle(now: () => now);
      expect(liveMinFrameInterval, const Duration(milliseconds: 100));
      expect(t.tryBegin(), isTrue);
      t.end();
      now = const Duration(milliseconds: 60);
      expect(t.tryBegin(), isFalse);
      now = const Duration(milliseconds: 100);
      expect(t.tryBegin(), isTrue);
      // ยังไม่ end: ทิ้งเฟรมแม้เวลาผ่านไปนานแล้ว
      now = const Duration(seconds: 2);
      expect(t.busy, isTrue);
      expect(t.tryBegin(), isFalse);
      t.end();
      expect(t.tryBegin(), isTrue);
    });

    test('กล้อง 30fps นาน 1 วินาที ประมวลผลไม่เกิน 10 เฟรม', () {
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
      expect(processed, inInclusiveRange(9, 10));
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

    test('จำกัดอัตราเฟรมด้วยค่าเริ่มต้น (~10 fps)', () async {
      var now = Duration.zero;
      final (c, camera) = await started(
        now: () => now,
        config: const LiveColorConfig(),
      );
      for (var i = 0; i < 60; i++) {
        now = Duration(microseconds: (i * 1000000 / 30).round());
        camera.emit(solidFrame(204, 51, 51));
      }
      expect(c.processedFrames, inInclusiveRange(19, 20));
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
