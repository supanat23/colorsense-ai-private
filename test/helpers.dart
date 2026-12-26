import 'package:colorsense_ai/core/api/online_ai_client.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:colorsense_ai/core/accessibility/tts_service.dart';
import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/core/storage/database_seeder.dart';
import 'package:colorsense_ai/core/storage/secure_store.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:colorsense_ai/app.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/theme_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:colorsense_ai/core/device/network_status.dart';
import 'package:colorsense_ai/core/device/speech_input.dart';

import 'dart:async';

import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_frame_worker.dart';
import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/features/food/application/mango_ripeness_model.dart';
import 'package:colorsense_ai/features/food/application/banana_ripeness_model.dart';
import 'package:colorsense_ai/features/food/application/meat_freshness_model.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_light_model.dart';

/// โหลดชุดสีจากไฟล์ asset โดยตรง (ใช้ใน test ที่ไม่มี asset bundle)
/// ตัวจำแนกสีจากไฟล์สีอ้างอิงจริงของแอป
ColorClassifier loadTestClassifier() => ColorClassifier.fromJsonString(
  File(ColorClassifier.assetPath).readAsStringSync(),
);

RipenessRules loadTestRipeness() => RipenessRules.fromJsonString(
  File(RipenessRules.assetPath).readAsStringSync(),
);

ThemeRepository loadTestThemes() => ThemeRepository.fromJsonString(
  File(ThemeRepository.assetPath).readAsStringSync(),
);

/// SettingsStore บน shared_preferences จำลอง
///
/// [reset] = false ใช้ค่าที่บันทึกไว้แล้ว (จำลองการปิดแล้วเปิดแอปใหม่)
Future<SettingsStore> makeSettingsStore({
  Map<String, Object> initial = const {},
  bool reset = true,
}) async {
  if (reset) SharedPreferences.setMockInitialValues(initial);
  return SettingsStore(await SharedPreferences.getInstance());
}

/// ProviderContainer พร้อมชุดสีและการตั้งค่าจำลอง
///
/// ค่าเริ่มต้นถือว่าผ่าน onboarding แล้ว ([onboarded]) เพื่อให้เปิดที่ Dashboard
Future<ProviderContainer> makeContainer({
  Map<String, Object> prefs = const {},
  bool resetPrefs = true,
  bool onboarded = true,
  List overrides = const [],
  TtsService? tts,
  AppDatabase? database,
  HistoryImageStore? images,
  SecureStore? secure,
  SpeechInput? speech,
  NetworkStatus? network,
  TrafficLightModel? trafficModel,
  TmClassifier? mangoModel,
  TmClassifier? bananaModel,
  TmClassifier? beefModel,
  TmClassifier? chickenPorkModel,
}) async {
  final store = await makeSettingsStore(
    initial: {
      'settings.onboardingDone': onboarded,
      'settings.metricsConsentAsked': true,
      'settings.cameraHintSeen': true,
      ...prefs,
    },
    reset: resetPrefs,
  );
  return ProviderContainer(
    overrides: [
      themeRepositoryProvider.overrideWithValue(loadTestThemes()),
      settingsStoreProvider.overrideWithValue(store),
      colorClassifierProvider.overrideWithValue(loadTestClassifier()),
      ripenessRulesProvider.overrideWithValue(loadTestRipeness()),
      ttsServiceProvider.overrideWithValue(tts ?? FakeTts()),
      appDatabaseProvider.overrideWithValue(
        database ?? await makeTestDatabase(),
      ),
      historyImageStoreProvider.overrideWithValue(
        images ?? makeTestImageStore(),
      ),
      secureStoreProvider.overrideWithValue(secure ?? FakeSecureStore()),
      speechInputProvider.overrideWithValue(speech ?? FakeSpeechInput([])),
      networkStatusProvider.overrideWithValue(network ?? FakeNetworkStatus()),
      trafficLightModelProvider.overrideWith((ref) async => trafficModel),
      mangoRipenessModelProvider.overrideWith((ref) async => mangoModel),
      // โมเดลกล้วย: ค่าเริ่มต้นไม่มี (หน้าผลกล้วยใช้กฎสีแทน)
      bananaRipenessModelProvider.overrideWith((ref) async => bananaModel),
      // โมเดลเนื้อสัตว์: ค่าเริ่มต้นไม่มี (การ์ดบอกว่าใช้ไม่ได้)
      beefFreshnessModelProvider.overrideWith((ref) async => beefModel),
      chickenPorkFreshnessModelProvider.overrideWith(
        (ref) async => chickenPorkModel,
      ),
      trafficFrameAnalyzerFactoryProvider.overrideWithValue(
        () async => trafficModel == null
            ? null
            : InlineTrafficFrameAnalyzer(trafficModel),
      ),
      ...overrides,
    ],
  );
}

Widget buildApp(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: const ColorSenseApp(),
);

/// เสียงอ่านปลอม บันทึกข้อความที่สั่งอ่าน
class FakeTts implements TtsService {
  FakeTts({
    this.missingLanguages = const {},
    this.failure,
    this.available = const [],
  });

  /// เสียงที่จำลองว่าเครื่องมี
  final List<TtsVoice> available;

  /// ภาษาที่จำลองว่าเครื่องไม่มีเสียง
  final Set<String> missingLanguages;

  /// จำลองว่าพูดไม่ได้ทุกภาษาด้วยสาเหตุนี้ (เช่น ไม่มี TTS engine)
  final SpeakOutcome? failure;
  final List<({String text, String lang, double rate})> spoken = [];
  int stops = 0;

  @override
  Future<SpeakOutcome> speak(
    String text, {
    required String languageCode,
    required double rate,
  }) async {
    if (failure case final failure?) return failure;
    if (missingLanguages.contains(languageCode)) {
      return SpeakOutcome.missingVoice;
    }
    spoken.add((text: text, lang: languageCode, rate: rate));
    return SpeakOutcome.spoken;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<List<TtsVoice>> voices(String languageCode) async => available;
}

/// ฐานข้อมูลในหน่วยความจำที่ seed แล้ว (ปิดเองเมื่อจบเทสต์)
Future<AppDatabase> makeTestDatabase({bool seed = true}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  if (seed) {
    await seedDatabase(
      db,
      themes: loadTestThemes(),
      classifier: loadTestClassifier(),
    );
  }
  return db;
}

/// ที่เก็บภาพในโฟลเดอร์ชั่วคราว (ลบเองเมื่อจบเทสต์)
HistoryImageStore makeTestImageStore() {
  final dir = Directory.systemTemp.createTempSync('colorsense_test_');
  addTearDown(() {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows อาจยังล็อกไฟล์ภาพที่ Image.file เปิดอยู่ ปล่อยให้ระบบลบโฟลเดอร์ชั่วคราวเอง
    }
  });
  return HistoryImageStore(() async => Directory('${dir.path}/history_images'));
}

/// secure storage ปลอม นับจำนวนครั้งที่ถูกล้าง
class FakeSecureStore implements SecureStore {
  int deleteAllCalls = 0;
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> deleteAll() async {
    deleteAllCalls++;
    values.clear();
  }
}

/// รู้จำเสียงปลอม คืนผลตามลำดับที่กำหนด ([hold] = ค้างสถานะกำลังฟังจนกว่าจะ [release])
class FakeSpeechInput implements SpeechInput {
  FakeSpeechInput(this.captures, {this.hold = false, this.partials = const []});

  final List<SpeechCapture> captures;
  final bool hold;

  /// คำที่ "ได้ยินระหว่างพูด" ส่งให้ onPartial ก่อนรอ [release]
  final List<String> partials;
  final List<String> languages = [];
  int cancels = 0;
  int stops = 0;
  final StreamController<double> levels = StreamController.broadcast();
  Completer<void>? _gate;
  SpeechPartialCallback? _onPartial;

  @override
  Stream<double> get soundLevels => levels.stream;

  @override
  Future<SpeechCapture> listenOnce({
    required String languageCode,
    SpeechPartialCallback? onPartial,
  }) async {
    languages.add(languageCode);
    _onPartial = onPartial;
    for (final p in partials) {
      onPartial?.call(p);
    }
    if (hold) {
      _gate = Completer<void>();
      await _gate!.future;
    }
    _onPartial = null;
    return captures.isEmpty
        ? const SpeechCapture(SpeechCaptureStatus.noSpeech)
        : captures.removeAt(0);
  }

  /// จำลองคำที่ได้ยินระหว่างพูด (ใช้กับ hold)
  void hear(String text) => _onPartial?.call(text);

  void release() {
    final gate = _gate;
    if (gate != null && !gate.isCompleted) gate.complete();
  }

  @override
  Future<void> stop() async {
    stops++;
    release();
  }

  @override
  Future<void> cancel() async => cancels++;
}

/// เครือข่ายปลอม เปลี่ยนสถานะได้ด้วย [setOnline]
class FakeNetworkStatus implements NetworkStatus {
  FakeNetworkStatus({this.online = true});

  bool online;
  final StreamController<bool> _changes = StreamController.broadcast();

  void setOnline(bool value) {
    online = value;
    _changes.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get changes => _changes.stream;
}

/// Online AI ปลอม: ตอบสำเร็จ / โยนข้อผิดพลาด / ค้างไม่ตอบ (จำลอง timeout)
class FakeOnlineAiClient implements OnlineAiClient {
  FakeOnlineAiClient.succeed(OnlineAiResult this.result)
    : error = null,
      hang = false;

  FakeOnlineAiClient.fail(OnlineAiError this.error)
    : result = null,
      hang = false;

  FakeOnlineAiClient.hang() : result = null, error = null, hang = true;

  final OnlineAiResult? result;
  final OnlineAiError? error;
  final bool hang;
  final calls = <({int bytes, String feature, String language})>[];

  @override
  Future<OnlineAiResult> analyze({
    required Uint8List jpeg,
    required String feature,
    required String language,
  }) {
    calls.add((bytes: jpeg.length, feature: feature, language: language));
    if (hang) return Completer<OnlineAiResult>().future;
    if (error != null) return Future.error(OnlineAiException(error!));
    return Future.value(result);
  }
}

const sampleOnlineResult = OnlineAiResult(
  labels: ['shirt', 'cotton'],
  colors: [OnlineAiColor(nameTh: 'แดง', nameEn: 'Red', hex: '#FF0000')],
  objectType: 'T-shirt',
  confidence: 0.82,
  explanation: 'A plain T-shirt.',
);

/// ตั้งค่า proxy ปลอมให้ถือว่าตั้งค่าแล้ว (ไม่มีการเชื่อมต่อจริง)
const testOnlineConfig = OnlineAiConfig(
  endpoint: 'https://proxy.example.test',
  seedToken: 'test-token',
);

/// เปิดหัวข้อที่แถบล่างของหน้าหลัก (home, helpers, learn, mine)
Future<void> openHomeTab(WidgetTester tester, String tab) async {
  await tester.tap(find.byKey(Key('homeTab_$tab')));
  await tester.pumpAndSettle();
}

/// เปิดกลุ่ม "ฟีเจอร์ทดลอง" ที่พับไว้ในหน้าตั้งค่า
Future<void> openExperimental(WidgetTester tester) async {
  final header = find.byKey(const Key('collapsibleMenuHeader'));
  await tester.scrollUntilVisible(
    header,
    200,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('settingsList')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(header);
  await tester.pumpAndSettle();
  await tester.tap(header);
  await tester.pumpAndSettle();
}
