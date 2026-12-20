import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart'
    show Offset, Rect, Size, immutable;

import 'live_frame.dart';
import 'pixel_sampler.dart';

/// ขนาดกรอบวัดสีสดที่ผู้ใช้เลือก
enum LiveSampleSize {
  /// เล็ก: เหมาะกับวัตถุไกลหรือเล็ก
  small,

  /// กลาง (ค่าเริ่มต้น)
  medium,

  /// ใหญ่: พื้นผิวใหญ่ที่สีไม่สม่ำเสมอ เช่น ผ้าลาย
  large,
}

extension LiveSampleSizeFraction on LiveSampleSize {
  /// ด้านของกรอบเป็นสัดส่วนของด้านสั้นของภาพ ที่ซูม 1x
  double get baseFraction => switch (this) {
    LiveSampleSize.small => 0.012,
    LiveSampleSize.medium => 0.025,
    LiveSampleSize.large => 0.05,
  };
}

/// สัดส่วนเล็กสุดของกรอบหลังย่อตามซูม (กันกรอบเหลือไม่กี่พิกเซลที่มีแต่ noise)
const double liveMinSampleFraction = 0.006;

/// ด้านของกรอบวัดสี (สัดส่วนของด้านสั้นของเฟรม) หลังคิดซูม
///
/// ผู้ใช้ซูมเข้าเพราะกำลังเล็งของที่เล็ก/ไกล กรอบจึงย่อตามซูม
/// (หารด้วยรากที่สองของระดับซูม: ซูม 4x กรอบเหลือครึ่งหนึ่ง)
/// ให้กรอบเกาะเฉพาะตัววัตถุ ไม่เลยไปถึงพื้นหลัง และยังไม่เล็กจนเหลือแต่ noise
double effectiveSampleFraction(LiveSampleSize size, double zoom) {
  final z = zoom.isFinite && zoom > 1 ? zoom : 1.0;
  return math.max(liveMinSampleFraction, size.baseFraction / math.sqrt(z));
}

/// ภาพสดแสดงแบบ [BoxFit.cover]: ขนาดของภาพที่ถูกขยาย (หน่วยเดียวกับ [viewport])
/// [aspect] คือ กว้าง/สูง ของภาพสดแบบตั้งตรง
Size _coverSize(Size viewport, double aspect) {
  final scale = math.max(viewport.width / aspect, viewport.height);
  return Size(aspect * scale, scale);
}

/// แปลงจุดที่แตะบนภาพสด ([tap] ในพิกัดของ [viewport]) เป็นจุดบนภาพตั้งตรง
/// (สัดส่วน 0..1 ของภาพเต็มที่กล้องส่งมา) โดยคิดส่วนที่ถูกตัดออกจาก [BoxFit.cover]
///
/// ระดับซูมไม่ต้องคิดที่นี่: ปลั๊กอินกล้องซูมด้วยการตัดภาพที่เซนเซอร์
/// (crop region ของ Android, videoZoomFactor ของ iOS) ซึ่งใช้กับภาพสดบนจอ
/// และเฟรมที่ส่งมาวิเคราะห์เหมือนกัน จุดบนจอจึงตรงกับจุดเดียวกันบนเฟรมทุกระดับซูม
/// (ถ้าเฟรมไม่ได้ถูกซูมด้วย ให้แปลงต่อด้วย [zoomedToFullFrame])
(double, double) previewToUpright(Offset tap, Size viewport, double aspect) {
  if (viewport.isEmpty || aspect <= 0) return (0.5, 0.5);
  final shown = _coverSize(viewport, aspect);
  final dx = (shown.width - viewport.width) / 2;
  final dy = (shown.height - viewport.height) / 2;
  return (
    ((tap.dx + dx) / shown.width).clamp(0.0, 1.0),
    ((tap.dy + dy) / shown.height).clamp(0.0, 1.0),
  );
}

/// ตรงข้ามกับ [previewToUpright]: จุดบนภาพตั้งตรง → ตำแหน่งบนจอ
Offset uprightToPreview(double fx, double fy, Size viewport, double aspect) {
  final shown = _coverSize(viewport, aspect);
  return Offset(
    fx * shown.width - (shown.width - viewport.width) / 2,
    fy * shown.height - (shown.height - viewport.height) / 2,
  );
}

/// ช่วงของภาพตั้งตรง (สัดส่วน) ที่มองเห็นบนจอหลังตัดแบบ cover
Rect visibleUprightRect(Size viewport, double aspect) {
  final (l, t) = previewToUpright(Offset.zero, viewport, aspect);
  final (r, b) = previewToUpright(
    Offset(viewport.width, viewport.height),
    viewport,
    aspect,
  );
  return Rect.fromLTRB(l, t, r, b);
}

/// ด้านของกรอบวัดสีบนจอ (หน่วยเดียวกับ [viewport]) สำหรับวาดกรอบให้ตรงกับที่วัดจริง
double sampleBoxOnScreen(double fraction, Size viewport, double aspect) {
  final shown = _coverSize(viewport, aspect);
  return fraction * math.min(shown.width, shown.height);
}

/// สำหรับเฟรมที่ไม่ได้ถูกซูม (เต็มเซนเซอร์) ขณะภาพสดซูมอยู่ [zoom] เท่า:
/// จุดบนภาพที่ซูมแล้ว → จุดบนเฟรมเต็ม (ซูมคือการตัดกลางภาพ)
(double, double) zoomedToFullFrame(double fx, double fy, double zoom) {
  if (!zoom.isFinite || zoom <= 1) return (fx, fy);
  return (0.5 + (fx - 0.5) / zoom, 0.5 + (fy - 0.5) / zoom);
}

/// ตำแหน่งคร่าว ๆ ของจุดบนจอ (ตาราง 3x3) ใช้บอกผู้ใช้โปรแกรมอ่านหน้าจอ
enum LivePointRegion {
  topLeft,
  top,
  topRight,
  left,
  center,
  right,
  bottomLeft,
  bottom,
  bottomRight,
}

/// ตำแหน่งของ ([fx], [fy]) (สัดส่วนบนจอ 0..1) ในตาราง 3x3
LivePointRegion regionOf(double fx, double fy) {
  int band(double v) => v < 1 / 3 ? 0 : (v > 2 / 3 ? 2 : 1);
  return LivePointRegion.values[band(fy) * 3 + band(fx)];
}

/// ผลวัดสีของกรอบ
@immutable
class LiveBoxSample {
  const LiveBoxSample(this.rgb, this.consistency, this.mean);

  /// สีเด่นของกรอบ (ใช้จำแนกชื่อสี)
  final RgbSample rgb;

  /// สัดส่วนพิกเซลที่สีใกล้สีเด่น (0..1) ต่ำ = กรอบมีหลายสีปนกัน
  final double consistency;

  /// ค่าเฉลี่ยธรรมดาของทั้งกรอบ (ใช้เปรียบเทียบในเทสต์และวัดผล)
  final RgbSample mean;
}

/// จำนวนจุดสูงสุดที่อ่านต่อเฟรม (กรอบใหญ่ข้ามพิกเซลแบบเว้นระยะ)
const int liveMaxBoxPoints = 4096;

/// จำนวนช่องต่อสีในฮิสโทแกรม (3 บิต = 8 ช่อง → 512 ช่องรวม)
const int _binBits = 3;
const int _bins = 1 << _binBits;
const int _shift = 8 - _binBits;

/// วัดสีเด่นในกรอบสี่เหลี่ยมรอบจุดที่ผู้ใช้เลือกบนเฟรมภาพสด
///
/// - อ่านเฉพาะพิกเซลในกรอบ (ไม่เกิน [liveMaxBoxPoints] จุด) บนเฟรมเดิม ไม่แปลงทั้งเฟรม
/// - บัฟเฟอร์ทุกตัวจองครั้งเดียวแล้วใช้ซ้ำ (ขยายเฉพาะเมื่อกรอบใหญ่ขึ้น)
/// - สีเด่น = ช่องฮิสโทแกรม RGB แบบหยาบที่มีพิกเซลมากที่สุด รวมช่องติดกัน
///   แล้วเฉลี่ยเฉพาะพิกเซลในกลุ่มนั้น พื้นหลังที่ล้นเข้ามาตามขอบกรอบ
///   หรือจุดสะท้อนแสงจึงไม่ถูกนำมาเฉลี่ยรวม (ต่างจากค่าเฉลี่ยธรรมดา)
/// - อ่านเฟรมอย่างเดียว ไม่แก้ไขพิกเซลของเฟรม
class LiveBoxSampler {
  Int32List _xs = Int32List(0);
  Int32List _ys = Int32List(0);
  Uint8List _rgb = Uint8List(0);
  Uint16List _binOf = Uint16List(0);
  final Int32List _hist = Int32List(_bins * _bins * _bins);

  void _ensure(int n) {
    if (_xs.length >= n) return;
    _xs = Int32List(n);
    _ys = Int32List(n);
    _rgb = Uint8List(n * 3);
    _binOf = Uint16List(n);
  }

  /// วัดกรอบที่จุด ([fx], [fy]) บนภาพตั้งตรง (สัดส่วน) ด้าน [fraction] ของด้านสั้น
  /// คืน null ถ้าเฟรมไม่ครบหรืออ่านไม่ได้
  LiveBoxSample? sample(
    LiveFrame frame, {
    double fx = 0.5,
    double fy = 0.5,
    double fraction = liveSampleFraction,
  }) {
    final w = frame.width;
    final h = frame.height;
    if (w <= 0 || h <= 0 || frame.planes.isEmpty) return null;
    final (sx, sy) = uprightToSensor(
      fx.clamp(0.0, 1.0),
      fy.clamp(0.0, 1.0),
      frame.rotation,
    );
    final cx = (sx * (w - 1)).round();
    final cy = (sy * (h - 1)).round();
    final half = liveSampleSide(w, h, fraction: fraction) ~/ 2;
    final x0 = math.max(0, cx - half);
    final x1 = math.min(w - 1, cx + half);
    final y0 = math.max(0, cy - half);
    final y1 = math.min(h - 1, cy + half);
    if (x1 < x0 || y1 < y0) return null;
    final spanX = x1 - x0 + 1;
    final spanY = y1 - y0 + 1;
    // กรอบใหญ่: อ่านแบบเว้นระยะเท่ากันทั้งสองแกน ให้จำนวนจุดไม่เกินเพดาน
    var step = 1;
    while (((spanX + step - 1) ~/ step) * ((spanY + step - 1) ~/ step) >
        liveMaxBoxPoints) {
      step++;
    }
    final nx = (spanX + step - 1) ~/ step;
    final ny = (spanY + step - 1) ~/ step;
    final n = nx * ny;
    _ensure(n);
    final xs = _xs, ys = _ys, rgb = _rgb;
    var i = 0;
    for (var y = y0; y <= y1; y += step) {
      for (var x = x0; x <= x1; x += step, i++) {
        xs[i] = x;
        ys[i] = y;
      }
    }
    if (!readLivePixels(frame, xs, ys, n, rgb)) return null;
    return _dominant(n);
  }

  LiveBoxSample _dominant(int n) {
    final rgb = _rgb, binOf = _binOf, hist = _hist;
    hist.fillRange(0, hist.length, 0);
    var mr = 0, mg = 0, mb = 0;
    for (var k = 0, o = 0; k < n; k++, o += 3) {
      final r = rgb[o], g = rgb[o + 1], b = rgb[o + 2];
      mr += r;
      mg += g;
      mb += b;
      final bin =
          ((r >> _shift) << (2 * _binBits)) |
          ((g >> _shift) << _binBits) |
          (b >> _shift);
      binOf[k] = bin;
      hist[bin]++;
    }
    // ช่องที่ (รวมช่องติดกัน 3x3x3) มีพิกเซลมากที่สุด: สีที่แบ่งคร่อมขอบช่องไม่ถูกแยกกลุ่ม
    var best = 0, bestCount = -1;
    for (var bin = 0; bin < hist.length; bin++) {
      if (hist[bin] == 0) continue;
      final c = _neighbourhood(bin);
      if (c > bestCount || (c == bestCount && hist[bin] > hist[best])) {
        best = bin;
        bestCount = c;
      }
    }
    final br = best >> (2 * _binBits);
    final bg = (best >> _binBits) & (_bins - 1);
    final bb = best & (_bins - 1);
    var sr = 0, sg = 0, sb = 0, kept = 0;
    for (var k = 0, o = 0; k < n; k++, o += 3) {
      final bin = binOf[k];
      if (((bin >> (2 * _binBits)) - br).abs() > 1 ||
          (((bin >> _binBits) & (_bins - 1)) - bg).abs() > 1 ||
          ((bin & (_bins - 1)) - bb).abs() > 1) {
        continue;
      }
      sr += rgb[o];
      sg += rgb[o + 1];
      sb += rgb[o + 2];
      kept++;
    }
    return LiveBoxSample(
      RgbSample(
        (sr / kept).round(),
        (sg / kept).round(),
        (sb / kept).round(),
        pixelCount: kept,
      ),
      kept / n,
      RgbSample(
        (mr / n).round(),
        (mg / n).round(),
        (mb / n).round(),
        pixelCount: n,
      ),
    );
  }

  int _neighbourhood(int bin) {
    final r = bin >> (2 * _binBits);
    final g = (bin >> _binBits) & (_bins - 1);
    final b = bin & (_bins - 1);
    var sum = 0;
    for (var dr = -1; dr <= 1; dr++) {
      final rr = r + dr;
      if (rr < 0 || rr >= _bins) continue;
      for (var dg = -1; dg <= 1; dg++) {
        final gg = g + dg;
        if (gg < 0 || gg >= _bins) continue;
        final base = (rr << (2 * _binBits)) | (gg << _binBits);
        for (var db = -1; db <= 1; db++) {
          final bb = b + db;
          if (bb < 0 || bb >= _bins) continue;
          sum += _hist[base | bb];
        }
      }
    }
    return sum;
  }
}

/// ตัดสินว่ากรอบปนหลายสีจนควรแนะนำผู้ใช้ (ซูมเข้า หรือแตะให้ตรงวัตถุ)
///
/// ต้องต่ำต่อเนื่อง [lowFrames] เฟรมจึงขึ้นคำแนะนำ และต้องสูงกว่า [clearAbove]
/// จึงซ่อน (hysteresis กันคำแนะนำกะพริบ)
class LiveConsistencyMonitor {
  LiveConsistencyMonitor({
    this.lowBelow = 0.55,
    this.clearAbove = 0.7,
    this.lowFrames = 6,
  });

  final double lowBelow;
  final double clearAbove;
  final int lowFrames;

  int _lowStreak = 0;
  bool _mixed = false;

  bool get mixed => _mixed;

  /// ใส่ค่าความสม่ำเสมอของเฟรมหนึ่ง คืน true เมื่อสถานะ [mixed] เปลี่ยน
  bool add(double consistency) {
    final before = _mixed;
    if (consistency < lowBelow) {
      _lowStreak++;
      if (_lowStreak >= lowFrames) _mixed = true;
    } else {
      _lowStreak = 0;
      if (consistency >= clearAbove) _mixed = false;
    }
    return before != _mixed;
  }

  void reset() {
    _lowStreak = 0;
    _mixed = false;
  }
}
