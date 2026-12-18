import 'dart:convert';
import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ข้อมูลอุปกรณ์แบบหยาบ (ใช้เทียบเวลาประมวลผลระหว่างเครื่อง)
///
/// ไม่มีข้อมูลระบุตัวตน: ไม่มีชื่อเครื่อง serial หรือ id ใด ๆ
class DeviceProfile {
  const DeviceProfile({
    required this.os,
    required this.osVersion,
    required this.model,
    this.ramGb,
  });

  factory DeviceProfile.fromJson(Map<String, dynamic> j) => DeviceProfile(
    os: j['os'] as String,
    osVersion: j['os_version'] as String,
    model: j['model'] as String,
    ramGb: j['ram_gb'] as int?,
  );

  /// android / ios
  final String os;
  final String osVersion;

  /// รุ่นเครื่อง เช่น `samsung SM-A325F` หรือ `iPhone14,5`
  final String model;

  /// RAM โดยประมาณ ปัดเป็น GB (null = หาไม่ได้)
  final int? ramGb;

  Map<String, dynamic> toJson() => {
    'os': os,
    'os_version': osVersion,
    'model': model,
    'ram_gb': ramGb,
  };

  String encode() => jsonEncode(toJson());

  static DeviceProfile? decode(String? json) {
    if (json == null) return null;
    try {
      return DeviceProfile.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// ปัด RAM (MB) เป็น GB ที่ใกล้ที่สุด เพื่อไม่ให้ค่าละเอียดเกินไป
  static int? roundRam(int? megabytes) =>
      megabytes == null || megabytes <= 0 ? null : (megabytes / 1024).round();
}

/// แหล่งข้อมูลอุปกรณ์ (แทนที่ได้ในเทสต์)
abstract class DeviceProfileSource {
  Future<DeviceProfile?> read();
}

class PlatformDeviceProfileSource implements DeviceProfileSource {
  final _plugin = DeviceInfoPlugin();

  @override
  Future<DeviceProfile?> read() async {
    try {
      if (Platform.isAndroid) {
        final a = await _plugin.androidInfo;
        return DeviceProfile(
          os: 'android',
          osVersion: a.version.release,
          model: '${a.manufacturer} ${a.model}',
          ramGb: DeviceProfile.roundRam(a.physicalRamSize),
        );
      }
      if (Platform.isIOS) {
        final i = await _plugin.iosInfo;
        return DeviceProfile(
          os: 'ios',
          osVersion: i.systemVersion,
          model: i.utsname.machine,
          ramGb: DeviceProfile.roundRam(i.physicalRamSize),
        );
      }
    } catch (_) {
      // หาไม่ได้ก็ไม่เก็บ
    }
    return null;
  }
}

final deviceProfileSourceProvider = Provider<DeviceProfileSource>(
  (ref) => PlatformDeviceProfileSource(),
);
