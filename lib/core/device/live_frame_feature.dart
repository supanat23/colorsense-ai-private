import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:material_ui/material_ui.dart';

import 'camera_service.dart';

/// หน้ากล้องให้ฟีเจอร์ขอซูมกล้องได้ (หน้ากล้องเป็นเจ้าของกล้องและแถบซูม)
abstract interface class LiveZoomHost {
  /// ระดับซูมที่กล้องใช้อยู่จริงตอนนี้ (ระหว่างเลื่อนซูมจะเป็นค่ากลางทาง)
  double get zoom;
  double get minZoom;
  double get maxZoom;

  /// เลื่อนซูมไปที่ [level] อย่างนุ่มนวล (ทันทีเมื่อผู้ใช้ลดการเคลื่อนไหว)
  /// ถูกจำกัดให้อยู่ในช่วงที่กล้องรองรับ คำสั่งใหม่แทนที่คำสั่งเดิมที่ยังไม่จบ
  void animateZoomTo(double level);

  /// เพิ่มขึ้นทุกครั้งที่ผู้ใช้ซูมเอง (บีบนิ้ว/สไลเดอร์) ฟีเจอร์ใช้ดูว่า
  /// ผู้ใช้เข้ามาคุมซูมเองแล้วหรือยัง (ถ้าใช่ ไม่ซูมคืนให้)
  int get manualZoomCount;
}

/// งานที่วิเคราะห์เฟรมภาพสดของหน้ากล้องให้ฟีเจอร์หนึ่ง (เช่น ล็อกไฟจราจร)
///
/// กล้องส่งเฟรมได้ทีละผู้รับ หน้ากล้องจึงเป็นผู้เริ่ม/หยุดให้เสมอ
/// (หยุดก่อนถ่ายภาพ ก่อนปิดกล้อง และเมื่อผู้ใช้ปิดฟีเจอร์)
abstract interface class LiveFrameFeature {
  /// เริ่มรับเฟรมจาก [camera] ถ้ามี [zoom] ฟีเจอร์ขอซูมกล้องผ่านหน้ากล้องได้
  Future<void> start(CameraService camera, {LiveZoomHost? zoom});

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
