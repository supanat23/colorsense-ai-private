import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ที่เก็บข้อมูลลับของเครื่อง (Keychain / Keystore)
///
/// ตอนนี้ยังไม่มีข้อมูลลับที่ต้องเก็บ แต่ "ลบข้อมูลทั้งหมด" ล้างที่นี่ด้วยเสมอ
/// เพื่อให้ข้อมูลที่จะเพิ่มในอนาคต (เช่น key ของโหมด Online) ถูกลบไปด้วย
abstract class SecureStore {
  Future<void> deleteAll();
}

class DeviceSecureStore implements SecureStore {
  const DeviceSecureStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

final secureStoreProvider = Provider<SecureStore>(
  (ref) => const DeviceSecureStore(),
);
