import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

img.Image solid(int w, int h, int r, int g, int b) =>
    img.Image(width: w, height: h)..clear(img.ColorRgb8(r, g, b));

void main() {
  test('ภาพสีเดียว 100x100 #3366CC ได้ค่าตรงเป๊ะ', () {
    final image = solid(100, 100, 0x33, 0x66, 0xCC);
    for (final (x, y) in [(50, 50), (0, 0), (99, 99), (3, 97)]) {
      final s = samplePatch(image, x, y);
      expect(s, const RgbSample(0x33, 0x66, 0xCC), reason: '($x, $y)');
      expect(s.hex, '#3366CC');
    }
    expect(samplePatchAt(image, 0.5, 0.5), const RgbSample(0x33, 0x66, 0xCC));
  });

  test('ไม่แก้ไขภาพต้นฉบับ', () {
    final image = solid(20, 20, 10, 20, 30);
    final before = image.getBytes().toList();
    samplePatch(image, 10, 10);
    expect(image.getBytes().toList(), before);
  });

  test('ตัดแสงสะท้อนและเงาสุดขั้ว 10% ออกก่อนเฉลี่ย', () {
    final image = solid(31, 31, 100, 100, 100);
    // จุดขาว (แสงสะท้อน) 5 จุด และจุดดำ (เงา) 5 จุด ในรัศมี
    for (var i = 0; i < 5; i++) {
      image.setPixelRgb(13 + i, 15, 255, 255, 255);
      image.setPixelRgb(13 + i, 16, 0, 0, 0);
    }
    final s = samplePatch(image, 15, 15);
    expect(s, const RgbSample(100, 100, 100));
    // ถ้าไม่ตัด ค่าเฉลี่ยจะเพี้ยน
    final raw = samplePatch(image, 15, 15, trimFraction: 0);
    expect(raw == const RgbSample(100, 100, 100), isFalse);
  });

  test('ใช้เฉพาะพิกเซลในวงกลมรัศมี 7', () {
    final s = samplePatch(solid(100, 100, 1, 2, 3), 50, 50, trimFraction: 0);
    expect(s.pixelCount, 149); // จำนวนจุดกริดในวงกลมรัศมี 7
  });

  test('EXIF orientation 6 (หมุน 90°) พิกัดตรงกับภาพที่เห็น', () {
    // ภาพตามเซนเซอร์ 4x2: ซ้ายแดง ขวาน้ำเงิน
    final raw = img.Image(width: 40, height: 20);
    for (var y = 0; y < 20; y++) {
      for (var x = 0; x < 40; x++) {
        if (x < 20) {
          raw.setPixelRgb(x, y, 255, 0, 0);
        } else {
          raw.setPixelRgb(x, y, 0, 0, 255);
        }
      }
    }
    raw.exif.imageIfd.orientation = 6;
    final shown = applyExifOrientation(raw);
    // หมุนตามเข็ม 90°: ภาพที่เห็นเป็นแนวตั้ง ด้านบนคือแดง ด้านล่างคือน้ำเงิน
    expect(shown.width, 20);
    expect(shown.height, 40);
    expect(samplePatchAt(shown, 0.5, 0.1), const RgbSample(255, 0, 0));
    expect(samplePatchAt(shown, 0.5, 0.9), const RgbSample(0, 0, 255));
  });

  test('decodeOriented อ่าน PNG ได้และค่าสีไม่เพี้ยน', () {
    final bytes = img.encodePng(solid(30, 30, 0x33, 0x66, 0xCC));
    final decoded = decodeOriented(bytes)!;
    expect(samplePatch(decoded, 15, 15), const RgbSample(0x33, 0x66, 0xCC));
    expect(decodeOriented(bytes.sublist(0, 10)), isNull);
  });
}
