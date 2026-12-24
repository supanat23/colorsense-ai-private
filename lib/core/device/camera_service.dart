import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../ai/offline/live_frame.dart';

/// ควบคุมกล้อง แยกจาก UI เพื่อให้ทดสอบได้
///
/// ภาพที่ได้เป็นไฟล์ต้นฉบับจากกล้อง ไม่มีการปรับแต่งสี
abstract class CameraService {
  /// เปิดกล้องหลัง คืน false ถ้าเครื่องไม่มีกล้อง
  Future<bool> initialize();

  bool get isReady;

  /// widget แสดงภาพสดจากกล้อง (เรียกหลัง [initialize] สำเร็จ)
  Widget buildPreview();

  /// อัตราส่วนกว้าง/สูงของภาพสดตามที่แสดงอยู่ (ถือแนวนอนจะมากกว่า 1)
  double get previewAspectRatio;

  /// แจ้งเมื่อภาพสดเปลี่ยน เช่น หมุนเครื่องแล้ว [previewAspectRatio] เปลี่ยน
  Listenable get previewChanges;

  bool get torchOn;

  /// เปิด/ปิดไฟฉาย คืนสถานะใหม่
  Future<bool> setTorch(bool on);

  /// ระดับซูมต่ำสุด/สูงสุดที่กล้องรองรับ (เท่ากันแปลว่าซูมไม่ได้)
  double get minZoom;
  double get maxZoom;

  /// ระดับซูมปัจจุบัน
  double get zoom;

  /// ตั้งระดับซูม (ถูกจำกัดให้อยู่ใน [minZoom]..[maxZoom]) คืนค่าที่ใช้จริง
  ///
  /// เป็นการซูมของกล้องเอง ไม่ได้แก้พิกเซลของภาพหลังถ่าย
  Future<double> setZoom(double level);

  /// ถ่ายภาพ คืนไบต์ของไฟล์ภาพ (JPEG)
  Future<Uint8List> takePicture();

  /// กล้องส่งเฟรมภาพสดให้วิเคราะห์ได้หรือไม่ (โหมดสีสด)
  bool get supportsLiveFrames;

  /// เริ่มส่งเฟรมภาพสดให้ [onFrame] (ภาพผ่านการซูมของกล้องแล้ว ตรงกับภาพสดบนจอ)
  ///
  /// เฟรมใช้ได้เฉพาะระหว่างที่ [onFrame] ทำงาน ห้ามเก็บไว้ใช้ภายหลัง
  /// โยน exception ถ้าเครื่องไม่รองรับ
  Future<void> startLiveFrames(void Function(LiveFrame frame) onFrame);

  /// หยุดส่งเฟรมภาพสด (เรียกซ้ำได้)
  Future<void> stopLiveFrames();

  Future<void> dispose();
}

class DeviceCameraService implements CameraService {
  CameraController? _controller;
  bool _torch = false;
  double _minZoom = 1;
  double _maxZoom = 1;
  double _zoom = 1;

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
      // รูปแบบเฟรมภาพสดสำหรับโหมดสีสด (ไม่มีผลกับไฟล์ภาพที่ถ่าย)
      imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );
    try {
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
    } on Object {
      // เปิดไม่สำเร็จ: คืนกล้องให้เครื่อง ไม่ค้างไว้
      await controller.dispose();
      rethrow;
    }
    try {
      _minZoom = await controller.getMinZoomLevel();
      _maxZoom = await controller.getMaxZoomLevel();
    } on Object {
      // บางเครื่องไม่รองรับการซูม
      _minZoom = 1;
      _maxZoom = 1;
    }
    if (_maxZoom < _minZoom) _maxZoom = _minZoom;
    _zoom = 1.0.clamp(_minZoom, _maxZoom);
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
    final value = _controller?.value;
    if (value == null) return 3 / 4;
    return previewAspectFor(value.aspectRatio, _orientationOf(value));
  }

  @override
  Listenable get previewChanges =>
      _controller ?? const AlwaysStoppedAnimation<double>(0);

  /// ทิศเดียวกับที่ [CameraPreview] ใช้วาดภาพสด
  static DeviceOrientation _orientationOf(CameraValue v) =>
      v.lockedCaptureOrientation ?? v.deviceOrientation;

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
  double get minZoom => _minZoom;

  @override
  double get maxZoom => _maxZoom;

  @override
  double get zoom => _zoom;

  @override
  Future<double> setZoom(double level) async {
    final c = _controller;
    if (c == null) return _zoom;
    final target = level.clamp(_minZoom, _maxZoom);
    if (target == _zoom) return _zoom;
    await c.setZoomLevel(target);
    _zoom = target;
    return _zoom;
  }

  @override
  Future<Uint8List> takePicture() async {
    final file = await _controller!.takePicture();
    return file.readAsBytes();
  }

  @override
  bool get supportsLiveFrames {
    final c = _controller;
    if (c == null) return false;
    try {
      return c.supportsImageStreaming();
    } on Object {
      return false;
    }
  }

  @override
  Future<void> startLiveFrames(void Function(LiveFrame frame) onFrame) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      throw StateError('กล้องยังไม่พร้อม');
    }
    if (c.value.isStreamingImages) await c.stopImageStream();
    final sensor = c.description.sensorOrientation;
    await c.startImageStream((image) {
      // คิดทุกเฟรม เพราะผู้ใช้หมุนเครื่องระหว่างสตรีมได้
      final rotation = liveFrameRotation(
        platform: defaultTargetPlatform,
        sensorOrientation: sensor,
        orientation: _orientationOf(c.value),
      );
      final frame = liveFrameFromCameraImage(image, rotation);
      if (frame != null) onFrame(frame);
    });
  }

  @override
  Future<void> stopLiveFrames() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || !c.value.isStreamingImages) {
      return;
    }
    await c.stopImageStream();
  }

  @override
  Future<void> dispose() async {
    final c = _controller;
    try {
      await stopLiveFrames();
    } on Object {
      // ปิดกล้องต่อแม้หยุดสตรีมไม่สำเร็จ
    }
    _controller = null;
    _torch = false;
    _zoom = 1;
    _minZoom = 1;
    _maxZoom = 1;
    await c?.dispose();
  }
}

bool _isLandscape(DeviceOrientation o) =>
    o == DeviceOrientation.landscapeLeft ||
    o == DeviceOrientation.landscapeRight;

/// กว้าง/สูงของภาพสดบนจอ จากสัดส่วนของกล้อง [cameraAspect] และทิศที่ถือเครื่อง
double previewAspectFor(double cameraAspect, DeviceOrientation orientation) {
  final wide = cameraAspect > 1 ? cameraAspect : 1 / cameraAspect;
  return _isLandscape(orientation) ? wide : 1 / wide;
}

/// องศาที่ต้องหมุนเฟรมตามเข็มนาฬิกาให้ตรงกับภาพสดบนจอ (กล้องหลัง)
///
/// iOS: ปลั๊กอินหมุนเฟรมให้ตรงกับทิศที่ถือเครื่องแล้ว จึงไม่ต้องหมุนอีก
/// Android: เฟรมอยู่ในทิศของเซนเซอร์เสมอ ต้องหักมุมที่จอหมุนไป
int liveFrameRotation({
  required TargetPlatform platform,
  required int sensorOrientation,
  required DeviceOrientation orientation,
}) {
  if (platform == TargetPlatform.iOS) return 0;
  // เซนเซอร์ 0/180 = เครื่องที่ท่าปกติเป็นแนวนอน (แท็บเล็ตบางรุ่น)
  final naturalLandscape = sensorOrientation % 180 == 0;
  final display = switch (orientation) {
    DeviceOrientation.portraitUp => naturalLandscape ? 90 : 0,
    DeviceOrientation.landscapeLeft => naturalLandscape ? 0 : 90,
    DeviceOrientation.portraitDown => naturalLandscape ? 270 : 180,
    DeviceOrientation.landscapeRight => naturalLandscape ? 180 : 270,
  };
  return (sensorOrientation - display + 360) % 360;
}

/// แปลง [CameraImage] ของแพ็กเกจกล้องเป็น [LiveFrame] (ไม่คัดลอกไบต์)
/// คืน null ถ้ารูปแบบภาพไม่รองรับ
LiveFrame? liveFrameFromCameraImage(CameraImage image, int rotation) {
  final format = switch (image.format.group) {
    ImageFormatGroup.yuv420 => LiveFrameFormat.yuv420,
    ImageFormatGroup.nv21 => LiveFrameFormat.nv21,
    ImageFormatGroup.bgra8888 => LiveFrameFormat.bgra8888,
    _ => null,
  };
  if (format == null || image.planes.isEmpty) return null;
  return LiveFrame(
    width: image.width,
    height: image.height,
    format: format,
    rotation: rotation,
    planes: [
      for (final p in image.planes)
        LivePlane(
          bytes: p.bytes,
          bytesPerRow: p.bytesPerRow,
          bytesPerPixel: p.bytesPerPixel,
        ),
    ],
  );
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
final cameraServiceFactoryProvider = Provider<CameraService Function()>(
  (ref) => DeviceCameraService.new,
);

final galleryPickerProvider = Provider<GalleryPicker>(
  (ref) => const DeviceGalleryPicker(),
);
