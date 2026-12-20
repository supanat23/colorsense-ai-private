import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:material_ui/material_ui.dart';

import 'camera_service.dart';

/// งานที่วิเคราะห์เฟรมภาพสดของหน้ากล้องให้ฟีเจอร์หนึ่ง (เช่น ล็อกไฟจราจร)
///
/// กล้องส่งเฟรมได้ทีละผู้รับ หน้ากล้องจึงเป็นผู้เริ่ม/หยุดให้เสมอ
/// (หยุดก่อนถ่ายภาพ ก่อนปิดกล้อง และเมื่อผู้ใช้ปิดฟีเจอร์)
abstract interface class LiveFrameFeature {
  Future<void> start(CameraService camera);

  /// หยุดสตรีมและล้างผล (เรียกซ้ำได้)
  Future<void> stop();

  void dispose();
}

/// ข้อมูลที่หน้ากล้องต้องใช้ในการเปิดงานวิเคราะห์เฟรมภาพสดของฟีเจอร์
@immutable
class LiveFeatureSpec {
  const LiveFeatureSpec({
    required this.enabled,
    required this.create,
    required this.overlay,
  });

  /// เปิดอยู่หรือไม่ (มักมาจากการตั้งค่า) หน้ากล้องเริ่ม/หยุดตามค่านี้ทันที
  final ProviderListenable<bool> enabled;

  /// สร้างงานครั้งเดียวต่อหน้ากล้องหนึ่งหน้า
  final LiveFrameFeature Function(WidgetRef ref) create;

  /// สิ่งที่วาดทับภาพสด (เต็มพื้นที่ภาพสด) แสดงเฉพาะตอนเปิดอยู่
  final Widget Function(BuildContext context, LiveFrameFeature feature) overlay;
}
