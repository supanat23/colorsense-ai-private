// ตัวล็อกไฟจราจรแบบสด (state machine ล้วน ไม่มี UI)
import 'package:colorsense_ai/features/traffic/application/traffic_light_model.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_lock_tracker.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_signal_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

const red = TrafficSignal.red;
const green = TrafficSignal.green;
const yellow = TrafficSignal.yellow;

/// เฟรมที่โมเดลเห็น [signal] ด้วยความมั่นใจ [p] และตัววิเคราะห์สีเห็น [check]
/// (ค่าเริ่มต้น: เห็นตรงกัน)
TrafficLockObservation see(
  TrafficSignal? signal, {
  double p = 0.95,
  TrafficSignal? check,
}) => TrafficLockObservation(
  signal: signal,
  confidence: p,
  colorCheck: check ?? signal ?? TrafficSignal.unknown,
);

/// ขับตัวล็อกด้วยนาฬิกาปลอม แต่ละเฟรมห่างกัน [step]
class Driver {
  Driver([TrafficLockConfig config = const TrafficLockConfig()])
    : tracker = TrafficLockTracker(config);

  final TrafficLockTracker tracker;
  Duration now = Duration.zero;
  Duration step = const Duration(milliseconds: 300);
  final List<TrafficSignal> spoken = [];
  int locks = 0;

  TrafficLockUpdate feed(TrafficLockObservation o, [int n = 1]) {
    late TrafficLockUpdate u;
    for (var i = 0; i < n; i++) {
      u = tracker.update(o, now);
      now += step;
      if (u.announce case final s?) spoken.add(s);
      if (u.newLock) locks++;
    }
    return u;
  }

  TrafficLockState get state => tracker.state;
}

void main() {
  test('เกณฑ์ล็อกเข้มกว่าหน้าถ่ายภาพ', () {
    const c = TrafficLockConfig();
    expect(c.lockThreshold, greaterThan(TrafficLightModelRunner.minConfidence));
    expect(c.lockThreshold, closeTo(0.85, 1e-9));
    expect(c.lockFrames, 3);
    // ไม่เกิน ~7 ครั้งต่อวินาที (โมเดลรันบน worker isolate และทิ้งเฟรมระหว่างประมวลผล)
    expect(1000 / c.minFrameInterval.inMilliseconds, lessThanOrEqualTo(7));
  });

  test('ล็อกเมื่อสีเดียวกันชนะครบ N เฟรมติดกัน (ก่อนนั้นยังค้นหา)', () {
    final d = Driver();
    d.feed(see(red), 2);
    expect(d.state.isLocked, isFalse);
    expect(d.spoken, isEmpty);
    final u = d.feed(see(red));
    expect(u.newLock, isTrue);
    expect(u.announce, red);
    expect(d.state, const TrafficLockState(signal: red, confirmed: true));
  });

  test('ความมั่นใจต่ำกว่าเกณฑ์ (แม้ผ่านเกณฑ์หน้าถ่ายภาพ 0.8) ไม่ล็อก', () {
    final d = Driver();
    d.feed(see(red, p: 0.82), 10);
    expect(d.state.isLocked, isFalse);
    expect(d.spoken, isEmpty);
  });

  test('"ไม่พบไฟจราจร" ไม่ล็อกแม้มั่นใจสูง', () {
    final d = Driver();
    d.feed(see(null, p: 0.99), 10);
    expect(d.state.isLocked, isFalse);
  });

  test('เฟรมไม่มั่นใจคั่นกลาง = นับใหม่', () {
    final d = Driver();
    d.feed(see(red), 2);
    d.feed(see(red, p: 0.5));
    d.feed(see(red), 2);
    expect(d.state.isLocked, isFalse);
    d.feed(see(red));
    expect(d.state.signal, red);
  });

  test('ปลดล็อกหลังไม่พบไฟติดกันครบ releaseFrames (hysteresis)', () {
    final d = Driver();
    d.feed(see(red), 3);
    d.feed(see(null), 3);
    expect(d.state.signal, red, reason: 'หลุด 3 เฟรมยังไม่ปลด');
    d.feed(see(red));
    d.feed(see(null), 3);
    expect(d.state.signal, red, reason: 'เฟรมยืนยันเป้าเดิมนับใหม่');
    d.feed(see(null));
    expect(d.state.isLocked, isFalse);
  });

  test('ผลสลับไปมาไม่หยุด: ปลดล็อก ไม่สลับเป้า และไม่พูดถี่', () {
    final d = Driver();
    d.feed(see(red), 3);
    expect(d.spoken, [red]);
    for (var i = 0; i < 20; i++) {
      d.feed(see(i.isEven ? green : yellow));
    }
    expect(d.state.isLocked, isFalse);
    expect(d.locks, 1);
    expect(d.spoken, [red]);
  });

  test('เฟรมกะพริบสั้น ๆ ไม่ทำให้เป้าหลุดหรือพูดซ้ำ', () {
    final d = Driver();
    d.feed(see(red), 3);
    for (var i = 0; i < 30; i++) {
      d.feed(see(i % 3 == 0 ? null : red));
    }
    expect(d.state.signal, red);
    expect(d.spoken, [red]);
    expect(d.locks, 1);
  });

  test('เปลี่ยนสีได้เมื่อสีใหม่นิ่งครบ N เฟรม แล้วประกาศสีใหม่', () {
    final d = Driver();
    d.feed(see(red), 3);
    d.now += const Duration(seconds: 5);
    d.feed(see(green), 2);
    expect(d.state.signal, red);
    final u = d.feed(see(green));
    expect(u.newLock, isTrue);
    expect(d.state.signal, green);
    expect(d.spoken, [red, green]);
  });

  test('ตัววิเคราะห์สีไม่ตรงกับโมเดล: ล็อกแบบไม่แน่ใจ และไม่พูดเลย', () {
    final d = Driver();
    d.feed(see(red, check: TrafficSignal.unknown), 3);
    expect(d.state, const TrafficLockState(signal: red, confirmed: false));
    d.feed(see(red, check: green), 10);
    expect(d.state.confirmed, isFalse);
    expect(d.spoken, isEmpty);
    // ตัววิเคราะห์สีเห็นตรงกันแล้ว: แน่ใจ และพูดครั้งเดียว
    d.feed(see(red));
    expect(d.state.confirmed, isTrue);
    expect(d.spoken, [red]);
    d.feed(see(red), 5);
    expect(d.spoken, [red]);
  });

  test('cooldown: สีใหม่ที่มาเร็วเกินไปรอจนครบเวลาแล้วค่อยพูด (ไม่ทิ้ง)', () {
    final d = Driver(
      const TrafficLockConfig(minAnnounceGap: Duration(seconds: 2)),
    );
    d.feed(see(red), 3); // พูด "แดง" ที่ 0.6 วินาที
    d.feed(see(green), 3); // ล็อกเขียวที่ ~1.5 วินาที ยังไม่ครบ 2 วินาที
    expect(d.state.signal, green);
    expect(d.spoken, [red]);
    d.feed(see(green), 3);
    expect(d.spoken, [red], reason: 'ยังไม่ครบ 2 วินาทีจากครั้งก่อน');
    d.feed(see(green));
    expect(d.spoken, [red, green]);
  });

  test('หลุดแล้วกลับมาล็อกสีเดิมเร็ว ๆ ไม่พูดซ้ำ (รอครบ repeatAfter)', () {
    final d = Driver(
      const TrafficLockConfig(repeatAfter: Duration(seconds: 8)),
    );
    d.feed(see(red), 3);
    d.feed(see(null), 4);
    expect(d.state.isLocked, isFalse);
    d.feed(see(red), 3);
    expect(d.state.signal, red);
    expect(d.spoken, [red]);
    d.now += const Duration(seconds: 8);
    d.feed(see(red));
    expect(d.spoken, [red, red]);
  });

  test('reset ล้างทุกอย่าง ล็อกครั้งต่อไปพูดได้ทันที', () {
    final d = Driver();
    d.feed(see(red), 3);
    d.tracker.reset();
    expect(d.state, TrafficLockState.searching);
    d.feed(see(red), 3);
    expect(d.spoken, [red, red]);
  });

  test('fromModel: ใช้คลาสสูงสุดของโมเดล ไม่ใช้เกณฑ์ของหน้าถ่ายภาพ', () {
    final r = TrafficLightModelRunner.interpret([0.05, 0.75, 0.1, 0.1]);
    expect(r.verdict, TrafficModelVerdict.unsure);
    final o = TrafficLockObservation.fromModel(r, red);
    expect(o.signal, red);
    expect(o.confidence, 0.75);
    final none = TrafficLockObservation.fromModel(
      TrafficLightModelRunner.interpret([0.01, 0.01, 0.01, 0.97]),
      TrafficSignal.unknown,
    );
    expect(none.signal, isNull);
  });
}
