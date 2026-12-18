// สร้างไอคอนแอปและภาพตัวอย่างสำหรับ integration test
//
// รัน: dart run tools/make_assets.dart
// - ไอคอน Android (mipmap-*/ic_launcher.png) และ iOS (AppIcon.appiconset)
// - assets/samples/red_paper.png: "กระดาษสีแดง" มีพื้นผิวเล็กน้อย ใช้ทดสอบ flow วิเคราะห์สี
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// สีของวงล้อบนไอคอน (ภาพกราฟิก ไม่ใช่ UI ของแอป)
const _wheel = [
  (0xE5, 0x39, 0x35), // แดง
  (0xFB, 0x8C, 0x00), // ส้ม
  (0xFD, 0xD8, 0x35), // เหลือง
  (0x43, 0xA0, 0x47), // เขียว
  (0x1E, 0x88, 0xE5), // น้ำเงิน
  (0x8E, 0x24, 0xAA), // ม่วง
];

img.Image drawIcon(int size) {
  // วาดที่ 4 เท่าแล้วย่อ เพื่อให้ขอบเรียบ
  final s = size * 4;
  final image = img.Image(width: s, height: s, numChannels: 3);
  final c = s / 2;
  final outer = s * 0.40;
  final inner = s * 0.24;
  final lens = s * 0.205;
  final pupil = s * 0.085;
  final gap = s * 0.012;
  for (var y = 0; y < s; y++) {
    for (var x = 0; x < s; x++) {
      final dx = x + 0.5 - c;
      final dy = y + 0.5 - c;
      final r = math.sqrt(dx * dx + dy * dy);
      var rgb = (0x14, 0x21, 0x3D); // พื้นกรมท่า
      if (r <= outer && r >= inner) {
        final angle = (math.atan2(dy, dx) + math.pi / 2) % (2 * math.pi);
        final sector = 2 * math.pi / _wheel.length;
        final i = (angle / sector).floor() % _wheel.length;
        // เส้นแบ่งสีขาวระหว่างช่อง ให้แยกช่องได้โดยไม่ต้องดูสี
        final edge = (angle - i * sector) * r;
        final edge2 = ((i + 1) * sector - angle) * r;
        rgb = (edge < gap || edge2 < gap) ? (0xFF, 0xFF, 0xFF) : _wheel[i];
      } else if (r <= lens) {
        rgb = r <= pupil ? (0x14, 0x21, 0x3D) : (0xFF, 0xFF, 0xFF);
      }
      image.setPixelRgb(x, y, rgb.$1, rgb.$2, rgb.$3);
    }
  }
  return img.copyResize(
    image,
    width: size,
    height: size,
    interpolation: img.Interpolation.average,
  );
}

img.Image redPaper() {
  final rnd = math.Random(17);
  final image = img.Image(width: 400, height: 300, numChannels: 3);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      int n() => rnd.nextInt(9) - 4;
      image.setPixelRgb(x, y, 0xD0 + n(), 0x1E + n(), 0x24 + n());
    }
  }
  return image;
}

void write(String path, img.Image image) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(image));
  stdout.writeln('wrote $path (${image.width}x${image.height})');
}

void main() {
  const android = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };
  for (final e in android.entries) {
    write(
      'android/app/src/main/res/mipmap-${e.key}/ic_launcher.png',
      drawIcon(e.value),
    );
  }

  const iosDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  final contents =
      jsonDecode(File('$iosDir/Contents.json').readAsStringSync())
          as Map<String, dynamic>;
  final done = <String>{};
  for (final entry in (contents['images'] as List).cast<Map>()) {
    final name = entry['filename'] as String?;
    if (name == null || !done.add(name)) continue;
    final points = double.parse((entry['size'] as String).split('x').first);
    final scale = int.parse((entry['scale'] as String).replaceAll('x', ''));
    write('$iosDir/$name', drawIcon((points * scale).round()));
  }

  write('assets/samples/red_paper.png', redPaper());
}
