import 'dart:async';

import 'package:colorsense_ai/core/accessibility/tts_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// เครื่องจำลองของ flutter_tts บน Android (ผ่าน method channel)
class FakeTtsPlatform {
  FakeTtsPlatform({
    this.engines = const ['com.google.android.tts'],
    this.defaultLanguages = const {'th-TH', 'en-US'},
    this.googleLanguages = const {'th-TH', 'en-US'},
    this.installed = const {'th-TH', 'en-US'},
    this.speakEvents = const ['speak.onStart', 'speak.onComplete'],
    this.hangOn = const {},
    this.voices = const [],
    this.brokenVoices = const {},
  });

  /// คำตอบของ getVoices
  final Object? voices;

  /// เสียงที่พูดไม่ออก (เช่น เสียงออนไลน์ตอนไม่มีเน็ต)
  final Set<String> brokenVoices;
  String? voice;

  List<String> engines;
  final Set<String> defaultLanguages;
  final Set<String> googleLanguages;
  final Set<String> installed;

  /// เหตุการณ์ที่ "เครื่อง" ส่งกลับหลังรับคำสั่ง speak
  List<String> speakEvents;

  /// คำสั่งที่จำลองว่าค้าง (ไม่ตอบกลับเลย)
  final Set<String> hangOn;

  final List<MethodCall> calls = [];
  String? engine;

  static const _channel = MethodChannel('flutter_tts');

  Set<String> get _languages =>
      engine == 'com.google.android.tts' ? googleLanguages : defaultLanguages;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, (call) {
      calls.add(call);
      if (hangOn.contains(call.method)) return Completer<Object?>().future;
      return Future.value(_answer(call));
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  }

  Object? _answer(MethodCall call) {
    switch (call.method) {
      case 'getEngines':
        return engines;
      case 'setEngine':
        engine = call.arguments as String;
        return 1;
      case 'isLanguageAvailable':
        return _languages.contains(call.arguments);
      case 'isLanguageInstalled':
        return installed.contains(call.arguments);
      case 'setLanguage':
        return _languages.contains(call.arguments) ? 1 : 0;
      case 'getVoices':
        return voices;
      case 'setVoice':
        voice = (call.arguments as Map)['name'] as String;
        return 1;
      case 'speak':
        final events = brokenVoices.contains(voice)
            ? const ['speak.onError']
            : speakEvents;
        for (final event in events) {
          scheduleMicrotask(() => _send(event));
        }
        return 1;
      default:
        return 1;
    }
  }

  void _send(String method) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          _channel.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, method == 'speak.onError' ? 'error' : null),
          ),
          (_) {},
        );
  }

  int count(String method) => calls.where((c) => c.method == method).length;
}

DeviceTtsService makeService() => DeviceTtsService(
  callTimeout: const Duration(milliseconds: 100),
  startTimeout: const Duration(milliseconds: 200),
);

Future<SpeakOutcome> say(DeviceTtsService tts, [String lang = 'th']) =>
    tts.speak('สวัสดี', languageCode: lang, rate: 0.5);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'เครื่องปกติ: พูดได้ ตั้งเสียงดังสุด และไม่ให้ plugin รอจนพูดจบเอง',
    () async {
      final platform = FakeTtsPlatform()..install();
      expect(await say(makeService()), SpeakOutcome.spoken);
      expect(
        platform.calls.firstWhere((c) => c.method == 'setVolume').arguments,
        1.0,
      );
      expect(
        platform.calls
            .firstWhere((c) => c.method == 'awaitSpeakCompletion')
            .arguments,
        false,
      );
    },
  );

  test(
    'ไม่มี TTS engine (เช่น BlueStacks): คืน noEngine ไม่เงียบเฉย',
    () async {
      FakeTtsPlatform(engines: []).install();
      expect(await say(makeService(), 'en'), SpeakOutcome.noEngine);
    },
  );

  test('engine ไม่ตอบกลับเลย: ไม่ค้าง คืน noEngine', () async {
    FakeTtsPlatform(hangOn: {'getEngines', 'stop'}).install();
    expect(await say(makeService()), SpeakOutcome.noEngine);
  });

  test('ไม่มี engine ตอนแรก แล้วติดตั้งภายหลัง: ตรวจใหม่และพูดได้', () async {
    final platform = FakeTtsPlatform(engines: [])..install();
    final tts = makeService();
    expect(await say(tts), SpeakOutcome.noEngine);
    platform.engines = ['com.google.android.tts'];
    expect(await say(tts), SpeakOutcome.spoken);
  });

  test(
    'engine เริ่มต้นไม่มีภาษาไทย แต่มี Google TTS: สลับไปใช้แล้วพูดได้',
    () async {
      final platform = FakeTtsPlatform(
        engines: ['com.bluestacks.tts', 'com.google.android.tts'],
        defaultLanguages: {'en-US'},
      )..install();
      expect(await say(makeService()), SpeakOutcome.spoken);
      expect(platform.engine, 'com.google.android.tts');
    },
  );

  test('ไม่มีภาษาไทยในทุก engine: คืน missingVoice', () async {
    FakeTtsPlatform(
      defaultLanguages: {'en-US'},
      googleLanguages: {'en-US'},
    ).install();
    expect(await say(makeService()), SpeakOutcome.missingVoice);
  });

  test('engine แจ้งข้อผิดพลาดระหว่างพูด: คืน failed ไม่ค้าง', () async {
    FakeTtsPlatform(speakEvents: ['speak.onError']).install();
    expect(await say(makeService()), SpeakOutcome.failed);
  });

  test('สั่งพูดแล้วเครื่องไม่เริ่มพูดเลย: คืน failed หลังหมดเวลา', () async {
    final platform = FakeTtsPlatform(speakEvents: [])..install();
    expect(await say(makeService()), SpeakOutcome.failed);
    // หยุดคำสั่งที่ค้าง ไม่ให้พูดขึ้นมาทีหลัง
    expect(platform.calls.last.method, 'stop');
  });

  test('คำสั่ง speak ค้างใน plugin: คืน failed ไม่ค้าง', () async {
    FakeTtsPlatform(hangOn: {'speak'}).install();
    expect(await say(makeService()), SpeakOutcome.failed);
  });

  test(
    'ภาษารองรับแต่ยังไม่ได้ดาวน์โหลดเสียง และพูดไม่ออก: คืน missingVoice',
    () async {
      FakeTtsPlatform(installed: {}, speakEvents: ['speak.onError']).install();
      expect(await say(makeService()), SpeakOutcome.missingVoice);
    },
  );

  test(
    'ภาษารองรับแต่ยังไม่ได้ดาวน์โหลดเสียง แต่พูดได้ (เสียงออนไลน์): พูดเลย',
    () async {
      FakeTtsPlatform(installed: {}).install();
      expect(await say(makeService()), SpeakOutcome.spoken);
    },
  );

  test('ตรวจเครื่องครั้งเดียวเมื่อพูดได้แล้ว', () async {
    final platform = FakeTtsPlatform()..install();
    final tts = makeService();
    await say(tts);
    await say(tts);
    expect(platform.count('getEngines'), 1);
    expect(platform.count('speak'), 2);
  });

  test('หยุดระหว่างพูด: speak จบทันทีโดยไม่ถือว่าผิดพลาด', () async {
    FakeTtsPlatform(speakEvents: ['speak.onStart']).install();
    final tts = DeviceTtsService(
      callTimeout: const Duration(milliseconds: 100),
      startTimeout: const Duration(seconds: 5),
    );
    final speaking = say(tts);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await tts.stop();
    expect(await speaking, SpeakOutcome.spoken);
  });

  test('สั่งพูดซ้อนระหว่างเตรียมเสียง: พูดแค่คำสั่งล่าสุด และไม่ค้างทั้งคู่', () async {
    final platform = FakeTtsPlatform()..install();
    final tts = makeService();
    final results = await Future.wait([
      say(tts, 'en'),
      say(tts),
      say(tts, 'en'),
      say(tts),
    ]).timeout(const Duration(seconds: 2));
    expect(results, everyElement(SpeakOutcome.spoken));
    expect(platform.count('speak'), 1);
    expect(
      platform.calls.lastWhere((c) => c.method == 'setLanguage').arguments,
      'th-TH',
    );
  });

  test('สั่งหยุดระหว่างเตรียมเสียง: ไม่พูดขึ้นมาทีหลัง', () async {
    final platform = FakeTtsPlatform()..install();
    final tts = makeService();
    final speaking = say(tts);
    await tts.stop();
    expect(await speaking, SpeakOutcome.spoken);
    expect(platform.count('speak'), 0);
  });

  group('เลือกเสียงให้เป็นธรรมชาติ', () {
    Map<String, String> v(
      String name,
      String quality, {
      bool net = false,
      String locale = 'th-TH',
      String features = '',
    }) => {
      'name': name,
      'locale': locale,
      'quality': quality,
      'network_required': net ? '1' : '0',
      'features': features,
    };
    final voices = [
      v('th-low', 'low'),
      v('th-high', 'high'),
      v('th-net', 'very high', net: true),
      v('th-missing', 'very high', features: 'a\tnotInstalled'),
      v('en-best', 'very high', locale: 'en-US'),
    ];

    test('อัตโนมัติ: เสียงดีที่สุดในเครื่อง ไม่เลือกเสียงออนไลน์เอง', () async {
      final platform = FakeTtsPlatform(voices: voices)..install();
      expect(await say(makeService()), SpeakOutcome.spoken);
      expect(platform.voice, 'th-high');
      expect(await say(makeService(), 'en'), SpeakOutcome.spoken);
      expect(platform.voice, 'en-best');
    });

    test('รายการเสียง: เฉพาะภาษานั้น ไม่มีเสียงที่ยังไม่ติดตั้ง', () async {
      FakeTtsPlatform(voices: voices).install();
      final list = await makeService().voices('th');
      expect(list.map((v) => v.name), ['th-high', 'th-low', 'th-net']);
      expect(list.last.needsNetwork, isTrue);
    });

    DeviceTtsService chosen(String? name) => DeviceTtsService(
      callTimeout: const Duration(milliseconds: 100),
      startTimeout: const Duration(milliseconds: 200),
      preferredVoice: (_) => name,
      pitch: () => 1.2,
    );

    test(
      'ใช้เสียงและโทนที่ผู้ใช้เลือก เสียงที่ถอนไปแล้วใช้อัตโนมัติ',
      () async {
        final platform = FakeTtsPlatform(voices: voices)..install();
        expect(await say(chosen('th-net')), SpeakOutcome.spoken);
        expect(platform.voice, 'th-net');
        expect(
          platform.calls.lastWhere((c) => c.method == 'setPitch').arguments,
          1.2,
        );
        expect(await say(chosen('gone')), SpeakOutcome.spoken);
        expect(platform.voice, 'th-high');
      },
    );

    test('เสียงออนไลน์พูดไม่ออก: เปลี่ยนไปใช้เสียงในเครื่องให้เอง', () async {
      final platform = FakeTtsPlatform(voices: voices, brokenVoices: {'th-net'})
        ..install();
      expect(await say(chosen('th-net')), SpeakOutcome.spoken);
      expect(platform.voice, 'th-high');
      expect(platform.count('speak'), 2);
    });

    test('เครื่องไม่บอกรายการเสียง: ใช้เสียงเริ่มต้นของภาษา', () async {
      final platform = FakeTtsPlatform(voices: null)..install();
      expect(await say(makeService()), SpeakOutcome.spoken);
      expect(platform.voice, isNull);
    });
  });
}
