import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// ความสูงของแถบหัวข้อด้านล่างของหน้าหลัก (สูงขึ้นตามขนาดตัวอักษร)
///
/// CS Orb ใช้ค่านี้เพื่อลอยเหนือแถบ
double homeBarHeight(BuildContext context) {
  // NavigationBar จำกัดการขยายตัวอักษรของระบบไว้ที่ 1.3 เท่า
  final label = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: 1.3)
      .scale(
        NavigationBarTheme.of(context).labelTextStyle?.resolve({})?.fontSize ??
            13,
      );
  return math.max(72, 48 + label * 1.9);
}
