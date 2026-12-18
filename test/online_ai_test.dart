import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/ai/ai_mode_selector.dart';
import 'package:colorsense_ai/core/api/online_ai_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'helpers.dart';

OnlineAiError? errorOf(void Function() f) {
  try {
    f();
  } on OnlineAiException catch (e) {
    return e.error;
  }
  return null;
}

void main() {
  final good = jsonEncode({
    'labels': ['mango'],
    'colors': [
      {'name_th': 'เหลือง', 'name_en': 'Yellow', 'hex': '#f4c430'},
    ],
    'object_type': 'mango',
    'confidence': 0.7,
    'explanation': 'A ripe mango.',
  });

  group('คำตอบจาก proxy', () {
    test('200 + JSON ถูกรูปแบบ', () {
      final r = parseOnlineResponse(200, good);
      expect(r.objectType, 'mango');
      expect(r.colors.single.hex, '#F4C430');
      expect(r.confidence, 0.7);
    });

    test('JSON ผิดรูปแบบ = invalidJson', () {
      expect(
        errorOf(() => parseOnlineResponse(200, '<html>')),
        OnlineAiError.invalidJson,
      );
      expect(
        errorOf(() => parseOnlineResponse(200, '{"labels": []}')),
        OnlineAiError.invalidJson,
      );
      final badConfidence = good.replaceFirst('0.7', '1.7');
      expect(
        errorOf(() => parseOnlineResponse(200, badConfidence)),
        OnlineAiError.invalidJson,
      );
      final badHex = good.replaceFirst('#f4c430', 'yellow');
      expect(
        errorOf(() => parseOnlineResponse(200, badHex)),
        OnlineAiError.invalidJson,
      );
    });

    test('รหัสสถานะ HTTP', () {
      expect(
        errorOf(() => parseOnlineResponse(500, '')),
        OnlineAiError.serverError,
      );
      expect(
        errorOf(() => parseOnlineResponse(502, '{"error":"upstream_error"}')),
        OnlineAiError.serverError,
      );
      expect(
        errorOf(() => parseOnlineResponse(504, '')),
        OnlineAiError.timeout,
      );
      expect(
        errorOf(() => parseOnlineResponse(429, '')),
        OnlineAiError.rateLimited,
      );
      expect(
        errorOf(() => parseOnlineResponse(401, '')),
        OnlineAiError.unauthorized,
      );
      expect(
        errorOf(() => parseOnlineResponse(413, '')),
        OnlineAiError.rejected,
      );
    });

    test('ยังไม่ตั้งค่า endpoint = notConfigured (ไม่ส่งอะไรออกไป)', () async {
      final client = HttpOnlineAiClient(
        const OnlineAiConfig(endpoint: ''),
        OnlineAiCredentials(
          FakeSecureStore(),
          const OnlineAiConfig(endpoint: ''),
        ),
      );
      await expectLater(
        client.analyze(
          jpeg: prepareOnlineJpeg(img.Image(width: 4, height: 4)),
          feature: 'color',
          language: 'th',
        ),
        throwsA(
          isA<OnlineAiException>().having(
            (e) => e.error,
            'error',
            OnlineAiError.notConfigured,
          ),
        ),
      );
      expect(
        const OnlineAiConfig(endpoint: 'http://insecure.test').isConfigured,
        isFalse,
      );
    });
  });

  group('ภาพที่ส่ง', () {
    test('ย่อสำเนาให้ด้านยาวไม่เกิน 768 ไม่แก้ต้นฉบับ', () {
      final tall = img.Image(width: 900, height: 1600);
      tall.setPixelRgb(0, 0, 10, 20, 30);
      final out = img.decodeJpg(prepareOnlineJpeg(tall))!;
      expect((out.width, out.height), (432, 768));
      expect((tall.width, tall.height), (900, 1600));
      expect(tall.getPixel(0, 0).r, 10);

      final small = img.decodeJpg(
        prepareOnlineJpeg(img.Image(width: 300, height: 200)),
      )!;
      expect((small.width, small.height), (300, 200));
    });
  });

  group('token และ id เครื่องใน secure storage', () {
    test(
      'ครั้งแรกเก็บ token จากค่า build ลง secure storage และ id เครื่องคงที่',
      () async {
        final store = FakeSecureStore();
        final creds = OnlineAiCredentials(store, testOnlineConfig);
        expect(await creds.token(), 'test-token');
        expect(store.values[OnlineAiCredentials.tokenKey], 'test-token');
        final id = await creds.deviceId();
        expect(id, matches(RegExp(r'^[0-9a-f-]{36}$')));
        expect(await creds.deviceId(), id);
        // token ที่เก็บไว้แล้วชนะค่า build
        store.values[OnlineAiCredentials.tokenKey] = 'rotated';
        expect(await creds.token(), 'rotated');
      },
    );
  });

  group('AiModeSelector', () {
    Future<AiModeDecision> decide({
      required String mode,
      bool consent = true,
      bool online = true,
      OnlineAiConfig config = testOnlineConfig,
    }) async {
      final c = await makeContainer(
        prefs: {
          'settings.aiMode': mode,
          'settings.onlineImageConsent': consent,
        },
        network: FakeNetworkStatus(online: online),
        overrides: [onlineAiConfigProvider.overrideWithValue(config)],
      );
      addTearDown(c.dispose);
      return c.read(aiModeSelectorProvider).decide();
    }

    test('ออฟไลน์ = ไม่ส่งภาพเสมอ', () async {
      final d = await decide(mode: 'offline');
      expect(
        d,
        isA<UseOffline>().having(
          (d) => d.reason,
          'reason',
          OfflineReason.userChoice,
        ),
      );
    });

    test('ออนไลน์/อัตโนมัติ + มีเน็ต + ยินยอม = ออนไลน์', () async {
      expect(await decide(mode: 'online'), isA<UseOnline>());
      expect(await decide(mode: 'auto'), isA<UseOnline>());
    });

    test('ยังไม่ยินยอม = ต้องถามก่อน', () async {
      expect(await decide(mode: 'auto', consent: false), isA<NeedsConsent>());
    });

    test(
      'ไม่มีเน็ต = ออฟไลน์ (โหมดออนไลน์เตือน โหมดอัตโนมัติไม่เตือน)',
      () async {
        final online =
            await decide(mode: 'online', online: false) as UseOffline;
        expect(
          (online.reason, online.requestedOnline),
          (OfflineReason.noNetwork, true),
        );
        final auto = await decide(mode: 'auto', online: false) as UseOffline;
        expect(
          (auto.reason, auto.requestedOnline),
          (OfflineReason.noNetwork, false),
        );
      },
    );

    test('ยังไม่ตั้งค่า proxy = ออฟไลน์', () async {
      final d = await decide(
        mode: 'online',
        config: const OnlineAiConfig(endpoint: ''),
      );
      expect(
        d,
        isA<UseOffline>().having(
          (d) => d.reason,
          'reason',
          OfflineReason.notConfigured,
        ),
      );
    });

    test('ชื่อฟีเจอร์ที่ส่งให้ proxy', () {
      expect(onlineFeatureFor('smart_analysis'), 'color');
      expect(onlineFeatureFor('fashion'), 'fashion');
      expect(onlineFeatureFor('food'), 'food');
      expect(onlineFeatureFor('traffic'), 'traffic');
    });
  });

  test('ไม่มี API key ของผู้ให้บริการ AI ในโค้ดแอป', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in files) {
      final text = f.readAsStringSync();
      expect(text, isNot(contains('sk-ant-')), reason: f.path);
      expect(text, isNot(contains('ANTHROPIC_API_KEY')), reason: f.path);
      expect(text, isNot(contains('x-api-key')), reason: f.path);
    }
  });
}
