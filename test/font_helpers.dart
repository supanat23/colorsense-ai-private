// โหลดฟอนต์จริงของแอปให้ widget test (ปกติ flutter test ใช้ฟอนต์สี่เหลี่ยม Ahem)
// เพื่อให้ตรวจ overflow ด้วยความกว้าง/สูงจริงของตัวอักษรไทยและละติน
import 'dart:io';

import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:flutter/services.dart';

Future<void> loadAppFonts() async {
  Future<ByteData> bytes(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final latin = FontLoader(appFontFamily)
    ..addFont(bytes('assets/fonts/NotoSans-Regular.ttf'))
    ..addFont(bytes('assets/fonts/NotoSans-Bold.ttf'));
  final thai = FontLoader(appFontFallback.first)
    ..addFont(bytes('assets/fonts/NotoSansThai-Regular.ttf'))
    ..addFont(bytes('assets/fonts/NotoSansThai-Bold.ttf'));
  await latin.load();
  await thai.load();
}
