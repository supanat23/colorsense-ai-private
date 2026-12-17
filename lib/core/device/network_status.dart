import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// สถานะการเชื่อมต่อเครือข่าย (ใช้แสดงสถานะ offline ของ CS Orb)
///
/// หมายเหตุ: บอกได้ว่ามีการเชื่อมต่อ Wi-Fi/มือถือหรือไม่ แต่ไม่ได้ยืนยันว่า
/// ออกอินเทอร์เน็ตได้จริง (เช่น Wi-Fi ที่ต้องล็อกอินก่อน)
abstract class NetworkStatus {
  Future<bool> isOnline();

  Stream<bool> get changes;
}

bool _hasNetwork(List<ConnectivityResult> results) =>
    results.any((r) => r != ConnectivityResult.none);

class DeviceNetworkStatus implements NetworkStatus {
  final Connectivity _connectivity = Connectivity();

  @override
  Future<bool> isOnline() async {
    try {
      return _hasNetwork(await _connectivity.checkConnectivity());
    } catch (_) {
      return true; // ตรวจไม่ได้ ถือว่าออนไลน์ เพื่อไม่ให้เตือนผิด
    }
  }

  @override
  Stream<bool> get changes =>
      _connectivity.onConnectivityChanged.map(_hasNetwork);
}

final networkStatusProvider = Provider<NetworkStatus>(
  (ref) => DeviceNetworkStatus(),
);

/// true = มีการเชื่อมต่อเครือข่าย
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final status = ref.watch(networkStatusProvider);
  yield await status.isOnline();
  yield* status.changes;
});
