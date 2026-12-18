import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drift/drift.dart' show OrderingTerm;

import '../storage/app_database.dart';
import 'device_profile.dart';
import 'metrics_service.dart';

/// สถิติเวลาวิเคราะห์ของฟีเจอร์หนึ่งในโหมดหนึ่ง
class AnalysisTiming {
  const AnalysisTiming({
    required this.feature,
    required this.mode,
    required this.count,
    required this.successCount,
    required this.meanMs,
    required this.medianMs,
    required this.maxMs,
  });

  final String feature;
  final String mode;
  final int count;
  final int successCount;
  final double meanMs;
  final double medianMs;
  final int maxMs;
}

/// สรุปสถิติทั้งหมดสำหรับหน้า "สถิติการใช้งาน"
class MetricsSummary {
  const MetricsSummary({
    required this.timings,
    required this.featureOpens,
    required this.voiceTotal,
    required this.voiceSuccess,
    required this.orbUses,
    required this.appOpens,
    required this.profileChanges,
  });

  factory MetricsSummary.from(
    List<AiProcessingLog> logs,
    List<UsageEvent> events,
  ) {
    final groups = <(String, String), List<AiProcessingLog>>{};
    for (final l in logs) {
      groups.putIfAbsent((l.feature, l.mode), () => []).add(l);
    }
    final timings = [
      for (final e in groups.entries)
        AnalysisTiming(
          feature: e.key.$1,
          mode: e.key.$2,
          count: e.value.length,
          successCount: e.value.where((l) => l.success == 1).length,
          meanMs:
              e.value.fold<int>(0, (s, l) => s + l.durationMs) / e.value.length,
          medianMs: median(e.value.map((l) => l.durationMs).toList()),
          maxMs: e.value
              .map((l) => l.durationMs)
              .reduce((a, b) => a > b ? a : b),
        ),
    ]..sort((a, b) => b.count.compareTo(a.count));

    final opens = <String, int>{};
    var voiceTotal = 0, voiceSuccess = 0, orb = 0, app = 0, profile = 0;
    for (final e in events) {
      switch (e.event) {
        case MetricsEvent.featureOpen when e.feature != null:
          opens[e.feature!] = (opens[e.feature!] ?? 0) + 1;
        case MetricsEvent.voiceCommand:
          voiceTotal++;
          if (e.value == 1) voiceSuccess++;
        case MetricsEvent.orbTap || MetricsEvent.orbVoice:
          orb++;
        case MetricsEvent.appOpen:
          app++;
        case MetricsEvent.profileChange:
          profile++;
      }
    }
    return MetricsSummary(
      timings: timings,
      featureOpens: Map.fromEntries(
        opens.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
      ),
      voiceTotal: voiceTotal,
      voiceSuccess: voiceSuccess,
      orbUses: orb,
      appOpens: app,
      profileChanges: profile,
    );
  }

  final List<AnalysisTiming> timings;

  /// จำนวนครั้งที่เปิดแต่ละฟีเจอร์ เรียงจากมากไปน้อย
  final Map<String, int> featureOpens;
  final int voiceTotal;
  final int voiceSuccess;
  final int orbUses;
  final int appOpens;
  final int profileChanges;

  /// อัตราคำสั่งเสียงสำเร็จ 0..1 (null = ยังไม่เคยใช้)
  double? get voiceSuccessRate =>
      voiceTotal == 0 ? null : voiceSuccess / voiceTotal;

  bool get isEmpty =>
      timings.isEmpty &&
      featureOpens.isEmpty &&
      voiceTotal == 0 &&
      orbUses == 0 &&
      appOpens == 0 &&
      profileChanges == 0;

  static double median(List<int> values) {
    final v = [...values]..sort();
    final mid = v.length ~/ 2;
    return v.length.isOdd ? v[mid].toDouble() : (v[mid - 1] + v[mid]) / 2;
  }
}

/// CSV ของสถิติทั้งหมด (เปิดใน Google Sheets / Excel ได้)
///
/// หนึ่งแถวต่อหนึ่งบันทึก คอลัมน์อุปกรณ์ซ้ำทุกแถวเพื่อรวมไฟล์จากหลายเครื่องได้
String metricsCsv(
  List<AiProcessingLog> logs,
  List<UsageEvent> events,
  DeviceProfile? device,
) {
  const header = [
    'record',
    'created_at',
    'feature',
    'mode',
    'duration_ms',
    'success',
    'error_code',
    'event',
    'value',
    'device_os',
    'device_os_version',
    'device_model',
    'device_ram_gb',
  ];
  String iso(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms).toUtc().toIso8601String();
  final dev = [
    device?.os ?? '',
    device?.osVersion ?? '',
    device?.model ?? '',
    device?.ramGb?.toString() ?? '',
  ];
  final rows = <List<String>>[
    header,
    for (final l in logs)
      [
        'analysis',
        iso(l.createdAt),
        l.feature,
        l.mode,
        '${l.durationMs}',
        '${l.success}',
        l.errorCode ?? '',
        '',
        '',
        ...dev,
      ],
    for (final e in events)
      [
        'event',
        iso(e.createdAt),
        e.feature ?? '',
        '',
        '',
        '',
        '',
        e.event,
        e.value?.toString() ?? '',
        ...dev,
      ],
  ];
  return '${rows.map((r) => r.map(csvField).join(',')).join('\r\n')}\r\n';
}

/// ใส่เครื่องหมายคำพูดเมื่อจำเป็นตาม RFC 4180
String csvField(String v) =>
    v.contains(RegExp(r'[",\r\n]')) ? '"${v.replaceAll('"', '""')}"' : v;

/// อ่าน/ล้างข้อมูลสถิติในฐานข้อมูล
class MetricsRepository {
  MetricsRepository(this._db);

  final AppDatabase _db;

  Future<List<AiProcessingLog>> logs() => (_db.select(
    _db.aiProcessingLogs,
  )..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).get();

  Future<List<UsageEvent>> events() => (_db.select(
    _db.usageEvents,
  )..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).get();

  Future<MetricsSummary> summary() async =>
      MetricsSummary.from(await logs(), await events());

  Future<String> csv(DeviceProfile? device) async =>
      metricsCsv(await logs(), await events(), device);

  /// ล้างสถิติ (ไม่แตะประวัติการวิเคราะห์)
  Future<void> clear() => _db.transaction(() async {
    await _db.delete(_db.aiProcessingLogs).go();
    await _db.delete(_db.usageEvents).go();
  });
}

final metricsRepositoryProvider = Provider<MetricsRepository>(
  (ref) => MetricsRepository(ref.watch(appDatabaseProvider)),
);

/// สรุปสถิติปัจจุบัน (invalidate หลังล้าง)
final metricsSummaryProvider = FutureProvider.autoDispose<MetricsSummary>(
  (ref) => ref.watch(metricsRepositoryProvider).summary(),
);

/// UTF-8 พร้อม BOM ให้ Excel อ่านภาษาไทยถูก
List<int> csvBytes(String csv) => [0xEF, 0xBB, 0xBF, ...utf8.encode(csv)];
