import 'dart:convert';

import 'package:colorsense_ai/core/device/speech_input.dart';
import 'package:colorsense_ai/core/metrics/csv_sharer.dart';
import 'package:colorsense_ai/core/metrics/device_profile.dart';
import 'package:colorsense_ai/core/metrics/metrics_service.dart';
import 'package:colorsense_ai/core/metrics/metrics_stats.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

class FakeDeviceSource implements DeviceProfileSource {
  int calls = 0;

  @override
  Future<DeviceProfile?> read() async {
    calls++;
    return const DeviceProfile(
      os: 'android',
      osVersion: '14',
      model: 'TestMaker T1',
      ramGb: 6,
    );
  }
}

class FakeSharer implements CsvSharer {
  final shared = <(String, List<int>)>[];

  @override
  Future<void> share(
    String fileName,
    List<int> bytes, {
    String? subject,
  }) async {
    shared.add((fileName, bytes));
  }
}

AiProcessingLog log(String feature, int ms, {bool ok = true, int at = 0}) =>
    AiProcessingLog(
      id: 0,
      feature: feature,
      mode: 'offline',
      durationMs: ms,
      success: ok ? 1 : 0,
      createdAt: at,
    );

UsageEvent event(String name, {String? feature, int? value}) => UsageEvent(
  id: 0,
  event: name,
  feature: feature,
  value: value,
  createdAt: 0,
);

void main() {
  late AppDatabase db;
  late FakeDeviceSource device;

  Future<ProviderContainer> container({bool enabled = true}) async {
    db = await makeTestDatabase();
    device = FakeDeviceSource();
    final c = await makeContainer(
      database: db,
      prefs: {'settings.metricsEnabled': enabled},
      overrides: [deviceProfileSourceProvider.overrideWithValue(device)],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    return c;
  }

  Future<int> rowCount() async =>
      (await db.select(db.aiProcessingLogs).get()).length +
      (await db.select(db.usageEvents).get()).length;

  Future<void> logEverything(MetricsService m) async {
    await m.logAnalysis(
      feature: 'smart_analysis',
      mode: 'offline',
      durationMs: 12,
      success: true,
    );
    m.measure('fashion', 'offline', () => 1);
    expect(
      () => m.measure<int>('food', 'offline', () => throw StateError('x')),
      throwsStateError,
    );
    for (final e in [
      MetricsEvent.appOpen,
      MetricsEvent.featureOpen,
      MetricsEvent.orbTap,
      MetricsEvent.orbVoice,
      MetricsEvent.voiceCommand,
      MetricsEvent.profileChange,
    ]) {
      await m.logEvent(e, feature: 'history', value: 1);
    }
    await m.recordDeviceOnce();
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  group('MetricsService', () {
    test('ปิด metrics: ไม่มีแถวใหม่ และไม่เก็บข้อมูลอุปกรณ์', () async {
      final c = await container(enabled: false);
      await logEverything(c.read(metricsServiceProvider));
      await c
          .read(settingsProvider.notifier)
          .setVisionProfile(VisionProfile.protanopia);
      expect(await rowCount(), 0);
      expect(device.calls, 0);
      expect(c.read(settingsStoreProvider).metricsDevice, isNull);
    });

    test('เปิด metrics: บันทึกเวลา (สำเร็จ/ไม่สำเร็จ) และเหตุการณ์', () async {
      final c = await container();
      await logEverything(c.read(metricsServiceProvider));
      final logs = await db.select(db.aiProcessingLogs).get();
      expect(logs.map((l) => (l.feature, l.success, l.errorCode)), [
        ('smart_analysis', 1, null),
        ('fashion', 1, null),
        ('food', 0, 'StateError'),
      ]);
      final events = await db.select(db.usageEvents).get();
      expect(events, hasLength(6));
    });

    test('ปิดหลังจากเปิด: ไม่มีแถวเพิ่ม', () async {
      final c = await container();
      final m = c.read(metricsServiceProvider);
      await m.logEvent(MetricsEvent.appOpen);
      final before = await rowCount();
      await c.read(settingsProvider.notifier).setMetricsEnabled(false);
      await logEverything(m);
      expect(await rowCount(), before);
    });

    test('เปลี่ยนโปรไฟล์บันทึกเหตุการณ์ (เฉพาะเมื่อเปลี่ยนจริง)', () async {
      final c = await container();
      final s = c.read(settingsProvider.notifier);
      await s.setVisionProfile(VisionProfile.deuteranopia);
      await s.setVisionProfile(VisionProfile.deuteranopia);
      final events = await db.select(db.usageEvents).get();
      expect(events.map((e) => e.event), [MetricsEvent.profileChange]);
    });

    test('ข้อมูลอุปกรณ์เก็บครั้งเดียว แบบหยาบ', () async {
      final c = await container();
      final m = c.read(metricsServiceProvider);
      await m.recordDeviceOnce();
      await m.recordDeviceOnce();
      expect(device.calls, 1);
      expect(m.device!.model, 'TestMaker T1');
      expect(m.device!.ramGb, 6);
      expect(DeviceProfile.roundRam(5734), 6);
      expect(DeviceProfile.roundRam(null), isNull);
      expect(
        jsonDecode(c.read(settingsStoreProvider).metricsDevice!).keys,
        unorderedEquals(['os', 'os_version', 'model', 'ram_gb']),
      );
    });
  });

  group('สรุปสถิติ', () {
    test('เฉลี่ย มัธยฐาน สูงสุด แยกตามฟีเจอร์และโหมด', () {
      final s = MetricsSummary.from([
        log('smart_analysis', 10),
        log('smart_analysis', 30),
        log('smart_analysis', 20, ok: false),
        log('smart_analysis', 100),
        log('traffic', 5),
      ], const []);
      final a = s.timings.first;
      expect(
        (a.feature, a.mode, a.count, a.successCount),
        ('smart_analysis', 'offline', 4, 3),
      );
      expect(a.meanMs, 40);
      expect(a.medianMs, 25);
      expect(a.maxMs, 100);
      expect(s.timings.last.medianMs, 5);
    });

    test('จำนวนครั้งต่อฟีเจอร์ และอัตราคำสั่งเสียงสำเร็จ', () {
      final s = MetricsSummary.from(const [], [
        event(MetricsEvent.featureOpen, feature: 'history'),
        event(MetricsEvent.featureOpen, feature: 'history'),
        event(MetricsEvent.featureOpen, feature: 'fashion'),
        event(MetricsEvent.voiceCommand, value: 1),
        event(MetricsEvent.voiceCommand, value: 0),
        event(MetricsEvent.voiceCommand, value: 1),
        event(MetricsEvent.orbTap),
        event(MetricsEvent.appOpen),
      ]);
      expect(s.featureOpens, {'history': 2, 'fashion': 1});
      expect(s.voiceSuccessRate, closeTo(2 / 3, 1e-9));
      expect(s.orbUses, 1);
      expect(s.appOpens, 1);
      expect(MetricsSummary.from(const [], const []).isEmpty, isTrue);
      expect(MetricsSummary.from(const [], const []).voiceSuccessRate, isNull);
    });

    test('featureIdForPath: หาฟีเจอร์จากเส้นทาง', () {
      final r = FeatureRegistry(featureModules);
      expect(featureIdForPath(r, '/history'), 'history');
      expect(featureIdForPath(r, '/food/banana'), 'food');
      expect(featureIdForPath(r, '/settings/stats'), 'settings');
      expect(featureIdForPath(r, '/nowhere'), isNull);
    });
  });

  group('CSV', () {
    test('หัวตาราง แถวละบันทึก คอลัมน์อุปกรณ์ และ escape ตาม RFC 4180', () {
      final csv = metricsCsv(
        [log('smart_analysis', 12, at: 0)],
        [event('feature_open', feature: 'a,"b"')],
        const DeviceProfile(os: 'ios', osVersion: '18.1', model: 'iPhone14,5'),
      );
      final lines = csv.trimRight().split('\r\n');
      expect(lines, hasLength(3));
      expect(lines.first.split(',').first, 'record');
      expect(lines.first.split(','), hasLength(13));
      expect(
        lines[1],
        'analysis,1970-01-01T00:00:00.000Z,smart_analysis,offline,12,1,,,,ios,18.1,"iPhone14,5",',
      );
      expect(lines[2], startsWith('event,1970-01-01T00:00:00.000Z,"a,""b""",'));
      expect(csvBytes('x').take(3), [0xEF, 0xBB, 0xBF]);
    });

    test('ไม่มีคอลัมน์ข้อความที่พูดหรือข้อมูลระบุตัวตน', () {
      final header = metricsCsv(const [], const [], null).split('\r\n').first;
      for (final banned in ['transcript', 'user', 'name', 'image', 'path']) {
        expect(header, isNot(contains(banned)));
      }
    });
  });

  group('หน้าจอ', () {
    testWidgets('ถามความยินยอมครั้งแรก: ไม่อนุญาต = ปิด และไม่ถามซ้ำ', (
      tester,
    ) async {
      late AppDatabase database;
      await tester.runAsync(() async => database = await makeTestDatabase());
      final c = await makeContainer(
        database: database,
        prefs: {
          'settings.metricsConsentAsked': false,
          'settings.language': 'th',
        },
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('metricsConsentDialog')), findsOneWidget);
      expect(find.textContaining('ไม่เก็บภาพ ข้อความที่พูด'), findsOneWidget);
      await tester.tap(find.byKey(const Key('metricsConsentDeny')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('metricsConsentDialog')), findsNothing);
      final s = c.read(settingsProvider);
      expect((s.metricsEnabled, s.metricsConsentAsked), (false, true));

      c.read(appRouterProvider).push('/settings');
      await tester.pumpAndSettle();
      c.read(appRouterProvider).pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('metricsConsentDialog')), findsNothing);
    });

    testWidgets('อนุญาต = เปิดเก็บสถิติ บันทึกเปิดแอปและข้อมูลอุปกรณ์', (
      tester,
    ) async {
      late AppDatabase database;
      await tester.runAsync(() async => database = await makeTestDatabase());
      final source = FakeDeviceSource();
      final c = await makeContainer(
        database: database,
        prefs: {'settings.metricsConsentAsked': false},
        overrides: [deviceProfileSourceProvider.overrideWithValue(source)],
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('metricsConsentAllow')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(c.read(settingsProvider).metricsEnabled, isTrue);
      final events = await tester.runAsync(
        () => database.select(database.usageEvents).get(),
      );
      expect(events!.map((e) => e.event), contains(MetricsEvent.appOpen));
      expect(source.calls, 1);
    });

    testWidgets(
      'คำสั่งเสียงผ่าน Orb: บันทึกผลและ id คำสั่ง ไม่เก็บข้อความที่พูด',
      (tester) async {
        late AppDatabase database;
        await tester.runAsync(() async => database = await makeTestDatabase());
        final c = await makeContainer(
          database: database,
          prefs: {'settings.metricsEnabled': true},
          speech: FakeSpeechInput([
            const SpeechCapture(SpeechCaptureStatus.ok, [
              'ช่วยเปิดประวัติหน่อย',
            ]),
            const SpeechCapture(SpeechCaptureStatus.ok, ['บลาบลา']),
          ]),
        );
        addTearDown(c.dispose);
        tester.view.physicalSize = const Size(1080, 2220);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(buildApp(c));
        await tester.pumpAndSettle();
        for (var i = 0; i < 2; i++) {
          await tester.longPress(find.byKey(const Key('csOrb')));
          for (var k = 0; k < 10; k++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pump(const Duration(seconds: 1));
          }
        }
        final events = (await tester.runAsync(
          () => database.select(database.usageEvents).get(),
        ))!;
        final voice = events.where((e) => e.event == MetricsEvent.voiceCommand);
        expect(voice.map((e) => (e.feature, e.value)), [
          ('open_history', 1),
          (null, 0),
        ]);
        expect(
          events
              .where((e) => e.event == MetricsEvent.featureOpen)
              .map((e) => e.feature),
          contains('history'),
        );
        expect(
          events.where((e) => e.event == MetricsEvent.orbVoice),
          hasLength(2),
        );
        for (final e in events) {
          expect('${e.event} ${e.feature}', isNot(contains('ประวัติหน่อย')));
          expect('${e.event} ${e.feature}', isNot(contains('บลา')));
        }
      },
    );

    testWidgets('หน้าสถิติ: แสดงเวลาเฉลี่ย ส่งออก CSV และล้างสถิติ', (
      tester,
    ) async {
      late AppDatabase database;
      await tester.runAsync(() async {
        database = await makeTestDatabase();
        for (final ms in [10, 20, 30, 100]) {
          await database
              .into(database.aiProcessingLogs)
              .insert(
                AiProcessingLogsCompanion.insert(
                  feature: 'smart_analysis',
                  mode: 'offline',
                  durationMs: ms,
                  success: 1,
                  createdAt: 0,
                ),
              );
        }
        await database
            .into(database.usageEvents)
            .insert(
              UsageEventsCompanion.insert(
                event: MetricsEvent.voiceCommand,
                value: const Value(1),
                createdAt: 0,
              ),
            );
      });
      final sharer = FakeSharer();
      final c = await makeContainer(
        database: database,
        prefs: {'settings.metricsEnabled': true, 'settings.language': 'en'},
        overrides: [csvSharerProvider.overrideWithValue(sharer)],
      );
      addTearDown(c.dispose);
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/settings/stats');
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.text('Analyze color · Offline'), findsOneWidget);
      expect(
        find.textContaining('4 times · mean 40 ms · median 25 ms · max 100 ms'),
        findsOneWidget,
      );
      expect(find.text('1 of 1 succeeded (100%)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('exportCsvButton')),
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('usageStatsList')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('exportCsvButton')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(sharer.shared, hasLength(1));
      expect(sharer.shared.single.$1, endsWith('.csv'));
      final csv = utf8.decode(sharer.shared.single.$2.skip(3).toList());
      // หัว + เวลา 4 แถว + คำสั่งเสียง 1 + เปิดฟีเจอร์ 2 (หน้าหลัก และหน้านี้ใน settings)
      expect(csv.split('\r\n').where((l) => l.isNotEmpty), hasLength(8));
      expect(csv, contains(',settings,'));

      await tester.scrollUntilVisible(
        find.byKey(const Key('clearStatsButton')),
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('usageStatsList')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.byKey(const Key('clearStatsButton')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('confirmClearStatsButton')));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(
        await tester.runAsync(
          () => database.select(database.aiProcessingLogs).get(),
        ),
        isEmpty,
      );
      expect(find.byKey(const Key('statsEmpty')), findsOneWidget);
    });
  });
}
