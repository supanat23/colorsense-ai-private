import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// สถานะสิทธิ์กล้องที่ UI ต้องรู้
enum CameraPermission {
  granted,

  /// ปฏิเสธครั้งนี้ ยังขอใหม่ได้
  denied,

  /// ปฏิเสธถาวร ต้องให้ผู้ใช้ไปเปิดเองในหน้าตั้งค่าของระบบ
  permanentlyDenied,

  /// ถูกจำกัดโดยระบบ (เช่น parental control บน iOS)
  restricted,
}

/// ตรวจและขอสิทธิ์ แยกจาก UI เพื่อให้ทดสอบได้
abstract class PermissionService {
  Future<CameraPermission> cameraStatus();

  Future<CameraPermission> requestCamera();

  /// เปิดหน้าตั้งค่าของแอปในระบบ คืน false ถ้าเปิดไม่ได้
  Future<bool> openSystemSettings();
}

class DevicePermissionService implements PermissionService {
  const DevicePermissionService();

  static CameraPermission _map(PermissionStatus s) {
    if (s.isGranted || s.isLimited) return CameraPermission.granted;
    if (s.isPermanentlyDenied) return CameraPermission.permanentlyDenied;
    if (s.isRestricted) return CameraPermission.restricted;
    return CameraPermission.denied;
  }

  @override
  Future<CameraPermission> cameraStatus() async =>
      _map(await Permission.camera.status);

  @override
  Future<CameraPermission> requestCamera() async =>
      _map(await Permission.camera.request());

  @override
  Future<bool> openSystemSettings() => openAppSettings();
}

final permissionServiceProvider =
    Provider<PermissionService>((ref) => const DevicePermissionService());
