// จุดวัดสีสดที่ย้ายได้: แปลงพิกัด (cover + หมุน + ซูม) ขนาดกรอบตามซูม และสีเด่นในกรอบ
import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/live_target.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../live_frames.dart';

void main() {
  group('แปลงจุดที่แตะบนจอเป็นจุดบนภาพ (BoxFit.cover)', () {
    // จอ 360x740 ภาพสดแนวตั้ง 3:4 → ขยายเป็น 555x740 ตัดซ้าย/ขวาข้างละ 97.5
    const viewport = Size(360, 740);
    const aspect = 3 / 4;

    test('กลางจอ = กลางภาพ', () {
      final (fx, fy) = previewToUpright(
        const Offset(180, 370),
        viewport,
        aspect,
      );
      expect(fx, closeTo(0.5, 1e-9));
      expect(fy, closeTo(0.5, 1e-9));
    });

    test('มุมจอคิดส่วนที่ถูกตัดออก', () {
      final (fx, fy) = previewToUpright(Offset.zero, viewport, aspect);
      expect(fx, closeTo(97.5 / 555, 1e-9));
      expect(fy, closeTo(0, 1e-9));
      final (rx, by) = previewToUpright(
        const Offset(360, 740),
        viewport,
        aspect,
      );
      expect(rx, closeTo(457.5 / 555, 1e-9));
      expect(by, closeTo(1, 1e-9));
    });

    test('จอกว้างกว่าภาพ (แท็บเล็ตแนวนอน): ตัดบน/ล่างแทน', () {
      const wide = Size(1000, 500);
      final (fx, fy) = previewToUpright(Offset.zero, wide, aspect);
      expect(fx, closeTo(0, 1e-9));
      // ภาพขยายเป็น 1000x1333.3 ตัดบนล่างข้างละ 416.7
      expect(fy, closeTo(416.6667 / 1333.3333, 1e-4));
    });

    test('ไปกลับได้ค่าเดิม และช่วงที่มองเห็นตรงกับมุมจอ', () {
      for (final p in const [
        Offset(10, 20),
        Offset(300, 600),
        Offset(90, 700),
      ]) {
        final (fx, fy) = previewToUpright(p, viewport, aspect);
        final back = uprightToPreview(fx, fy, viewport, aspect);
        expect(back.dx, closeTo(p.dx, 1e-6));
        expect(back.dy, closeTo(p.dy, 1e-6));
      }
      final visible = visibleUprightRect(viewport, aspect);
      expect(visible.left, closeTo(97.5 / 555, 1e-9));
      expect(visible.right, closeTo(457.5 / 555, 1e-9));
      expect(visible.top, 0);
      expect(visible.bottom, 1);
    });

    test('แตะนอกภาพถูกบีบให้อยู่ในภาพ', () {
      final (fx, fy) = previewToUpright(
        const Offset(-5000, 9000),
        viewport,
        aspect,
      );
      expect(fx, 0);
      expect(fy, 1);
    });

    test('ซูม: เฟรมจากกล้องซูมแล้ว จุดบนจอไม่ขึ้นกับระดับซูม '
        'ส่วนเฟรมเต็มที่ไม่ซูมแปลงด้วยการตัดกลางภาพ', () {
      // ซูม 1x ไม่เปลี่ยนอะไร
      expect(zoomedToFullFrame(0.8, 0.2, 1), (0.8, 0.2));
      // ซูม 2x: ขอบภาพที่เห็น = 1/4 และ 3/4 ของเฟรมเต็ม
      final (x, y) = zoomedToFullFrame(1, 0, 2);
      expect(x, closeTo(0.75, 1e-9));
      expect(y, closeTo(0.25, 1e-9));
      final (cx, cy) = zoomedToFullFrame(0.5, 0.5, 4);
      expect((cx, cy), (0.5, 0.5));
      // ค่าซูมผิด ๆ ถือเป็น 1x
      expect(zoomedToFullFrame(0.1, 0.9, double.nan), (0.1, 0.9));
    });

    test('ขนาดกรอบบนจอตรงกับสัดส่วนของด้านสั้นของภาพที่ขยายแล้ว', () {
      expect(sampleBoxOnScreen(0.1, viewport, aspect), closeTo(55.5, 1e-9));
    });

    test('ตำแหน่งตาราง 3x3', () {
      expect(regionOf(0.1, 0.1), LivePointRegion.topLeft);
      expect(regionOf(0.5, 0.1), LivePointRegion.top);
      expect(regionOf(0.9, 0.1), LivePointRegion.topRight);
      expect(regionOf(0.1, 0.5), LivePointRegion.left);
      expect(regionOf(0.5, 0.5), LivePointRegion.center);
      expect(regionOf(0.9, 0.5), LivePointRegion.right);
      expect(regionOf(0.1, 0.9), LivePointRegion.bottomLeft);
      expect(regionOf(0.5, 0.9), LivePointRegion.bottom);
      expect(regionOf(0.9, 0.9), LivePointRegion.bottomRight);
    });
  });

  group('หมุนตามเซนเซอร์: วัดตรงจุดที่ผู้ใช้เลือกทุกองศา', () {
    // เฟรมดิบ 64x48 พื้นน้ำเงิน มีจุดแดง 7x7 ที่พิกัดเซนเซอร์ (sx, sy)
    LiveFrame spotFrame(int sx, int sy, int rotation) => bgraFrame(
      64,
      48,
      (x, y) => (x - sx).abs() <= 3 && (y - sy).abs() <= 3
          ? (0xCC, 0x22, 0x22)
          : (0x22, 0x44, 0xCC),
      rotation: rotation,
    );

    for (final rotation in [0, 90, 180, 270]) {
      test('$rotation°', () {
        // จุดบนภาพตั้งตรง (ซ้ายบน) → พิกัดเซนเซอร์ที่ต้องวางจุดแดง
        const fx = 0.25, fy = 0.3;
        final (sx, sy) = uprightToSensor(fx, fy, rotation);
        final frame = spotFrame((sx * 63).round(), (sy * 47).round(), rotation);
        final sampler = LiveBoxSampler();
        final hit = sampler.sample(frame, fx: fx, fy: fy, fraction: 0.06)!;
        expect(hit.rgb.r, greaterThan(0xB0));
        expect(hit.rgb.b, lessThan(0x40));
        // กลางภาพยังเป็นพื้นน้ำเงิน
        final center = sampler.sample(frame, fraction: 0.06)!;
        expect(center.rgb.b, greaterThan(0xB0));
      });
    }
  });

  group('ขนาดกรอบ', () {
    test('เล็ก < กลาง < ใหญ่ และค่าเริ่มต้นคือกลาง', () {
      expect(
        LiveSampleSize.small.baseFraction,
        lessThan(LiveSampleSize.medium.baseFraction),
      );
      expect(
        LiveSampleSize.medium.baseFraction,
        lessThan(LiveSampleSize.large.baseFraction),
      );
      expect(const AppSettings().liveSampleSize, LiveSampleSize.medium);
    });

    test('ย่อตามซูม: ซูม 4x เหลือครึ่งหนึ่ง และไม่เล็กกว่าขั้นต่ำ', () {
      for (final size in LiveSampleSize.values) {
        final at1 = effectiveSampleFraction(size, 1);
        expect(at1, size.baseFraction);
        expect(effectiveSampleFraction(size, 2), lessThan(at1));
        expect(
          effectiveSampleFraction(size, 4),
          closeTo(
            size.baseFraction / 2 < liveMinSampleFraction
                ? liveMinSampleFraction
                : size.baseFraction / 2,
            1e-12,
          ),
        );
        expect(
          effectiveSampleFraction(size, 100),
          greaterThanOrEqualTo(liveMinSampleFraction),
        );
      }
      // ซูมต่ำกว่า 1 หรือค่าผิด ไม่ขยายกรอบ
      expect(effectiveSampleFraction(LiveSampleSize.large, 0.5), 0.05);
      expect(effectiveSampleFraction(LiveSampleSize.large, double.nan), 0.05);
    });
  });

  group('สีเด่นในกรอบ', () {
    test(
      'พื้นหลังล้นเข้าขอบกรอบ: สีเด่นยังเป็นสีวัตถุ ส่วนค่าเฉลี่ยเพี้ยน',
      () {
        // กรอบ 21x21 ที่กลางเฟรม วัตถุแดง 15x15 (51%) ล้อมด้วยพื้นหลังเทาอ่อน
        const object = (0xC8, 0x28, 0x28);
        const background = (0xE6, 0xE6, 0xE6);
        final frame = bgraFrame(
          201,
          201,
          (x, y) => (x - 100).abs() <= 7 && (y - 100).abs() <= 7
              ? object
              : background,
        );
        final s = LiveBoxSampler().sample(frame, fraction: 21 / 201)!;
        expect(s.mean.pixelCount, 441);
        expect(s.rgb.pixelCount, 225);
        // สีเด่น = สีวัตถุพอดี
        expect((s.rgb.r, s.rgb.g, s.rgb.b), object);
        // ค่าเฉลี่ยธรรมดาถูกพื้นหลังดึงไปเป็นชมพูอ่อน
        expect(s.mean.g, greaterThan(0x60));
        expect(s.mean.g - s.rgb.g, greaterThan(50));
        expect(s.consistency, closeTo(225 / 441, 1e-9));
      },
    );

    test('วัตถุน้อยกว่าครึ่งแต่พื้นหลังมีสองสี: ยังเลือกสีวัตถุ', () {
      // 40% เขียว, 30% ขาว, 30% ดำ
      final frame = bgraFrame(100, 100, (x, y) {
        if (x < 40) return (0x30, 0xB0, 0x40);
        if (x < 70) return (0xF5, 0xF5, 0xF5);
        return (0x10, 0x10, 0x10);
      });
      final s = LiveBoxSampler().sample(frame, fraction: 0.99)!;
      expect((s.rgb.r, s.rgb.g, s.rgb.b), (0x30, 0xB0, 0x40));
    });

    test('สีที่คร่อมขอบช่องฮิสโทแกรมไม่ถูกแยก และจุดสะท้อนแสงถูกตัดออก', () {
      // ค่า G แกว่ง 0x5E..0x62 (คร่อมขอบช่องที่ 0x60) + จุดขาวสะท้อนแสง 10%
      final frame = bgraFrame(50, 50, (x, y) {
        if ((x + y) % 10 == 0) return (255, 255, 255);
        return (0x40, x.isEven ? 0x5E : 0x62, 0xA0);
      });
      final s = LiveBoxSampler().sample(frame, fraction: 0.99)!;
      expect(s.rgb.r, 0x40);
      expect(s.rgb.g, closeTo(0x60, 2));
      expect(s.rgb.b, 0xA0);
      expect(s.consistency, closeTo(0.9, 0.02));
    });

    test('สีเดียวทั้งกรอบ: ความสม่ำเสมอ 1 ทุกรูปแบบเฟรม', () {
      final sampler = LiveBoxSampler();
      for (final frame in [
        yuvFrame(64, 48, solid(0x33, 0x66, 0xCC)),
        nv21Frame(64, 48, solid(0x33, 0x66, 0xCC)),
        bgraFrame(64, 48, solid(0x33, 0x66, 0xCC)),
      ]) {
        final s = sampler.sample(frame, fraction: 0.2)!;
        expect(s.consistency, 1);
        expect((s.rgb.r - 0x33).abs(), lessThanOrEqualTo(3));
        expect((s.rgb.g - 0x66).abs(), lessThanOrEqualTo(3));
        expect((s.rgb.b - 0xCC).abs(), lessThanOrEqualTo(3));
      }
    });

    test('กรอบใหญ่อ่านไม่เกินเพดานจำนวนจุด และใช้บัฟเฟอร์ซ้ำได้ผลเท่าเดิม', () {
      final frame = bgraFrame(640, 480, (x, y) => (x % 256, y % 256, 90));
      final sampler = LiveBoxSampler();
      final a = sampler.sample(frame, fraction: 0.9)!;
      expect(a.mean.pixelCount, lessThanOrEqualTo(liveMaxBoxPoints));
      final small = sampler.sample(frame, fraction: 0.02)!;
      expect(small.mean.pixelCount, lessThan(a.mean.pixelCount));
      final b = sampler.sample(frame, fraction: 0.9)!;
      expect((b.rgb.r, b.rgb.g, b.rgb.b), (a.rgb.r, a.rgb.g, a.rgb.b));
      expect(b.consistency, a.consistency);
    });

    test('เฟรมเสียคืน null', () {
      final bad = LiveFrame(
        width: 64,
        height: 48,
        format: LiveFrameFormat.bgra8888,
        planes: const [],
      );
      expect(LiveBoxSampler().sample(bad), isNull);
    });
  });

  test('ตัวตรวจสีปน: ต้องต่ำต่อเนื่องจึงเตือน และต้องสูงพอจึงหาย', () {
    final m = LiveConsistencyMonitor(lowFrames: 3);
    expect(m.add(0.3), isFalse);
    expect(m.add(0.3), isFalse);
    expect(m.add(0.9), isFalse); // ขาดช่วง เริ่มนับใหม่
    expect(m.add(0.3), isFalse);
    expect(m.add(0.3), isFalse);
    expect(m.add(0.3), isTrue);
    expect(m.mixed, isTrue);
    expect(m.add(0.6), isFalse); // ระหว่างเกณฑ์: ยังเตือนอยู่
    expect(m.mixed, isTrue);
    expect(m.add(0.8), isTrue);
    expect(m.mixed, isFalse);
  });

  test('เก็บขนาดกรอบในการตั้งค่า ค่าผิดใช้ค่าเริ่มต้น', () async {
    final store = await makeSettingsStore(
      initial: {'settings.liveSampleSize': 'large'},
    );
    expect(store.load().liveSampleSize, LiveSampleSize.large);
    final bad = await makeSettingsStore(
      initial: {'settings.liveSampleSize': 'huge'},
    );
    expect(bad.load().liveSampleSize, LiveSampleSize.medium);
  });
}
