import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// ควบคุมกล้อง แยกจาก UI เพื่อให้ทดสอบได้
///
/// ภาพที่ได้เป็นไฟล์ต้นฉบับจากกล้อง ไม่มีการปรับแต่งสี
abstract class CameraService {
  /// เปิดกล้องหลัง คืน false ถ้าเครื่องไม่มีกล้อง
  Future<bool> initialize();

  bool get isReady;

  /// widget แสดงภาพสดจากกล้อง (เรียกหลัง [initialize] สำเร็จ)
  Widget buildPreview();

  /// อัตราส่วนกว้าง/สูงของภาพสดในแนวตั้ง
  double get previewAspectRatio;

  bool get torchOn;

  /// เปิด/ปิดไฟฉาย คืนสถานะใหม่
  Future<bool> setTorch(bool on);

  /// ถ่ายภาพ คืนไบต์ของไฟล์ภาพ (JPEG)
  Future<Uint8List> takePicture();

  Future<void> dispose();
}

class DeviceCameraService implements CameraService {
  CameraController? _controller;
  bool _torch = false;

  @override
  Future<bool> initialize() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return false;
    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      back,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    await controller.setFlashMode(FlashMode.off);
    _controller = controller;
    _torch = false;
    return true;
  }

  @override
  bool get isReady => _controller?.value.isInitialized ?? false;

  @override
  Widget buildPreview() => CameraPreview(_controller!);

  @override
  double get previewAspectRatio {
    final ratio = _controller?.value.aspectRatio ?? 3 / 4;
    // ค่าจาก camera เป็นแนวนอน (กว้าง/สูง) จึงกลับเป็นแนวตั้ง
    return ratio > 1 ? 1 / ratio : ratio;
  }

  @override
  bool get torchOn => _torch;

  @override
  Future<bool> setTorch(bool on) async {
    final c = _controller;
    if (c == null) return false;
    await c.setFlashMode(on ? FlashMode.torch : FlashMode.off);
    _torch = on;
    return _torch;
  }

  @override
  Future<Uint8List> takePicture() async {
    final file = await _controller!.takePicture();
    return file.readAsBytes();
  }

  @override
  Future<void> dispose() async {
    final c = _controller;
    _controller = null;
    _torch = false;
    await c?.dispose();
  }
}

/// เลือกภาพจากแกลเลอรี (ใช้ได้แม้ไม่ได้สิทธิ์กล้อง)
abstract class GalleryPicker {
  /// คืน null ถ้าผู้ใช้ยกเลิก
  Future<Uint8List?> pickImage();
}

class DeviceGalleryPicker implements GalleryPicker {
  const DeviceGalleryPicker();

  @override
  Future<Uint8List?> pickImage() async {
    // ไม่ย่อขนาดหรือบีบอัดซ้ำ เพื่อให้ค่าสีตรงกับไฟล์ต้นฉบับ
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: true,
    );
    return file?.readAsBytes();
  }
}

/// สร้างใหม่ทุกครั้งที่เปิดหน้ากล้อง หน้าจอเป็นผู้ dispose
final cameraServiceFactoryProvider =
    Provider<CameraService Function()>((ref) => DeviceCameraService.new);

final galleryPickerProvider =
    Provider<GalleryPicker>((ref) => const DeviceGalleryPicker());
