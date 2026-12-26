import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai/offline/light_correction.dart';

/// ชนิดแสงที่เลือกไว้ ใช้ร่วมกันระหว่างภาพสดกับภาพถ่าย
///
/// จำเฉพาะตอนเปิดแอปอยู่ ไม่บันทึกลงเครื่อง: เปิดแอปวันหลังแสงมักไม่ใช่แบบเดิม
class LightTypeNotifier extends Notifier<LightType> {
  @override
  LightType build() => LightType.normal;

  void set(LightType type) => state = type;
}

final lightTypeProvider = NotifierProvider<LightTypeNotifier, LightType>(
  LightTypeNotifier.new,
);
