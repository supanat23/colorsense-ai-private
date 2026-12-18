import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ที่เก็บข้อมูลลับของเครื่อง (Keychain / Keystore)
///
/// เก็บ token ของ AI proxy และ id เครื่องแบบสุ่มของโหมดออนไลน์
/// "ลบข้อมูลทั้งหมด" ล้างที่นี่ด้วยเสมอ
abstract class SecureStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> deleteAll();
}

class DeviceSecureStore implements SecureStore {
  const DeviceSecureStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

final secureStoreProvider = Provider<SecureStore>(
  (ref) => const DeviceSecureStore(),
);
