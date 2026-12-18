import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_database.dart';
import '../storage/settings_store.dart';
import 'device_profile.dart';

/// ชื่อเหตุการณ์ใน usage_events
abstract final class MetricsEvent {
  static const appOpen = 'app_open';
  static const featureOpen = 'feature_open';
  static const orbTap = 'orb_tap';
  static const orbShortcut = 'orb_shortcut';
  static const orbVoice = 'orb_voice';

  /// value: 1 = สำเร็จ, 0 = ไม่สำเร็จ feature: id ของคำสั่งที่ตรง (ถ้ามี)
  static const voiceCommand = 'voice_command';
  static const profileChange = 'profile_change';
}

/// บันทึกตัวชี้วัดการใช้งานในเครื่อง เฉพาะเมื่อผู้ใช้เปิด `metricsEnabled`
///
/// เก็บเฉพาะชื่อเหตุการณ์ ชื่อฟีเจอร์ ตัวเลข และเวลา
/// ห้ามเก็บภาพ ข้อความที่พูด หรือข้อมูลระบุตัวตน
/// การบันทึกล้มเหลวต้องไม่ทำให้แอปล้ม
class MetricsService {
  MetricsService(this._ref, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Ref _ref;
  final DateTime Function() _clock;

  bool get enabled => _ref.read(settingsProvider).metricsEnabled;

  int get _now => _clock().millisecondsSinceEpoch;

  /// เวลาประมวลผลของการวิเคราะห์หนึ่งครั้ง
  Future<void> logAnalysis({
    required String feature,
    required String mode,
    required int durationMs,
    required bool success,
    String? errorCode,
  }) async {
    if (!enabled) return;
    try {
      await _ref
          .read(appDatabaseProvider)
          .into(_ref.read(appDatabaseProvider).aiProcessingLogs)
          .insert(
            AiProcessingLogsCompanion.insert(
              feature: feature,
              mode: mode,
              durationMs: durationMs,
              success: success ? 1 : 0,
              errorCode: Value(errorCode),
              createdAt: _now,
            ),
          );
    } catch (_) {}
  }

  /// จับเวลางานวิเคราะห์ [work] แล้วบันทึกผล (สำเร็จหรือไม่สำเร็จ)
  T measure<T>(String feature, String mode, T Function() work) {
    final sw = Stopwatch()..start();
    try {
      final result = work();
      unawaited(
        logAnalysis(
          feature: feature,
          mode: mode,
          durationMs: sw.elapsedMilliseconds,
          success: true,
        ),
      );
      return result;
    } catch (e) {
      unawaited(
        logAnalysis(
          feature: feature,
          mode: mode,
          durationMs: sw.elapsedMilliseconds,
          success: false,
          errorCode: e.runtimeType.toString(),
        ),
      );
      rethrow;
    }
  }

  /// เหตุการณ์การใช้งานหนึ่งครั้ง
  Future<void> logEvent(String event, {String? feature, int? value}) async {
    if (!enabled) return;
    try {
      final db = _ref.read(appDatabaseProvider);
      await db
          .into(db.usageEvents)
          .insert(
            UsageEventsCompanion.insert(
              event: event,
              feature: Value(feature),
              value: Value(value),
              createdAt: _now,
            ),
          );
    } catch (_) {}
  }

  /// เก็บข้อมูลอุปกรณ์แบบหยาบครั้งเดียว (เมื่อเปิดสถิติแล้วเท่านั้น)
  Future<void> recordDeviceOnce() async {
    if (!enabled) return;
    final store = _ref.read(settingsStoreProvider);
    if (store.metricsDevice != null) return;
    final profile = await _ref.read(deviceProfileSourceProvider).read();
    if (profile != null) await store.setMetricsDevice(profile.encode());
  }

  DeviceProfile? get device =>
      DeviceProfile.decode(_ref.read(settingsStoreProvider).metricsDevice);
}

final metricsServiceProvider = Provider<MetricsService>(MetricsService.new);
