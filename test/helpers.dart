import 'dart:io';

import 'package:colorsense_ai/core/theme/theme_repository.dart';

/// โหลดชุดสีจากไฟล์ asset โดยตรง (ใช้ใน test ที่ไม่มี asset bundle)
ThemeRepository loadTestThemes() => ThemeRepository.fromJsonString(
      File(ThemeRepository.assetPath).readAsStringSync(),
    );
