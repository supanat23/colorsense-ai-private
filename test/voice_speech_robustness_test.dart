import 'dart:async';

import 'package:colorsense_ai/core/device/speech_input.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/orb/voice_command_router.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// รู้จำเสียงที่ไม่ตอบกลับเลย (จำลองบริการค้าง)
class _HangingSpeechInput extends FakeSpeechInput {
  _HangingSpeechInput() : super(const []);

  @override
  Future<SpeechCapture> listenOnce({
    required String languageCode,
    SpeechPartialCallback? onPartial,
  }) => Completer<SpeechCapture>().future;
}

void main() {
  group('เลือกภาษาของการรู้จำเสียง', () {
    test('มีภาษาไทย: จับคู่ได้ทั้งขีด ขีดล่าง และตัวพิมพ์ต่างกัน', () {
      for (final id in ['th_TH', 'th-TH', 'TH-th', 'th_th']) {
        final c = pickSpeechLocale('th', ['en-US', id, 'ja-JP']);
        expect(c.localeId, id, reason: id);
        expect(c.matched, isTrue);
        expect(c.fellBack, isFalse);
      }
    });

    test('มีแค่ภาษาไทยแบบอื่น (เช่น th หรือ th-TH-u-nu-thai) ก็ใช้ได้', () {
      expect(pickSpeechLocale('th', ['en-US', 'th']).localeId, 'th');
      expect(
        pickSpeechLocale('th', ['th-TH-u-nu-thai', 'en-US']).localeId,
        'th-TH-u-nu-thai',
      );
    });

    test('ภาษาแอปอังกฤษเลือก en_US', () {
      final c = pickSpeechLocale('en', ['th-TH', 'en-GB', 'en-US']);
      expect(c.localeId, 'en-US');
      expect(c.matched, isTrue);
      expect(pickSpeechLocale('en', ['th-TH', 'en-GB']).localeId, 'en-GB');
    });

    test('ไม่มีภาษาไทย: ใช้ภาษาของระบบ แล้วอังกฤษ และแจ้งว่าใช้ภาษาสำรอง', () {
      final system = pickSpeechLocale('th', [
        'en-US',
        'ja-JP',
      ], systemLocaleId: 'ja_JP');
      expect(system.localeId, 'ja-JP');
      expect(system.fellBack, isTrue);

      final english = pickSpeechLocale('th', ['ja-JP', 'en-US', 'de-DE']);
      expect(english.localeId, 'en-US');
      expect(english.fellBack, isTrue);

      final anyEnglish = pickSpeechLocale('th', ['ja-JP', 'en-AU']);
      expect(anyEnglish.localeId, 'en-AU');

      final first = pickSpeechLocale('th', ['ja-JP', 'de-DE']);
      expect(first.localeId, 'ja-JP');
      expect(first.fellBack, isTrue);
    });

    test('ภาษาระบบเป็นไทยแต่บริการไม่มีไทย ไม่เลือกไทยซ้ำ', () {
      final c = pickSpeechLocale('th', ['en-US'], systemLocaleId: 'th_TH');
      expect(c.localeId, 'en-US');
      expect(c.fellBack, isTrue);
    });

    test('เครื่องไม่บอกรายการภาษา: ลองภาษาที่ต้องการไปก่อน', () {
      final c = pickSpeechLocale('th', const []);
      expect(c.localeId, 'th_TH');
      expect(c.matched, isTrue);
      expect(pickSpeechLocale('en', const ['  ']).localeId, 'en_US');
    });

    test('ภาษาสำรองไม่ซ้ำภาษาที่เพิ่งล้มเหลว', () {
      expect(
        fallbackSpeechLocale(['th-TH', 'en-US'], exclude: 'th_TH'),
        'en-US',
      );
      expect(fallbackSpeechLocale(['th-TH'], exclude: 'th-TH'), isNull);
      expect(fallbackSpeechLocale(const [], exclude: 'th_TH'), 'en_US');
      expect(fallbackSpeechLocale(const [], exclude: 'en_US'), isNull);
    });

    test('รหัสข้อผิดพลาดของบริการแปลงเป็นสาเหตุที่บอกผู้ใช้ได้', () {
      const cases = {
        'error_permission': SpeechCaptureStatus.permissionDenied,
        'error_insufficient_permissions': SpeechCaptureStatus.permissionDenied,
        'error_language_not_supported': SpeechCaptureStatus.languageUnsupported,
        'error_language_unavailable': SpeechCaptureStatus.languageUnsupported,
        'error_network': SpeechCaptureStatus.network,
        'error_network_timeout': SpeechCaptureStatus.network,
        'error_server_disconnected': SpeechCaptureStatus.network,
        'error_no_match': SpeechCaptureStatus.noSpeech,
        'error_speech_timeout': SpeechCaptureStatus.noSpeech,
      };
      cases.forEach((msg, status) {
        expect(speechErrorStatus(msg), status, reason: msg);
      });
      expect(isRetryableSpeechError('error_busy'), isTrue);
      expect(isRetryableSpeechError('error_client'), isTrue);
      expect(isRetryableSpeechError('error_no_match'), isFalse);
    });
  });

  group('ตัวแยกคำสั่ง', () {
    final matcher = VoiceCommandMatcher(
      FeatureRegistry(featureModules).orbCommands,
    );
    String? idOf(String text) => matcher.match(text)?.command.id;

    test('ตัดคำสุภาพและส่วนเกิน', () {
      expect(stripCommandFillers('ช่วยวิเคราะห์สีหน่อยครับ'), 'วิเคราะห์สี');
      expect(stripCommandFillers('กรุณา เปิด ประวัติ ค่ะ'), 'ประวัติ');
      expect(stripCommandFillers('ขอดูไฟจราจรด้วยนะคะ'), 'ดูไฟจราจร');
      expect(stripCommandFillers('please open history'), 'history');
      expect(stripCommandFillers('can you show me the settings'), 'settings');
      // ไม่ตัดคำที่เป็นเนื้อคำสั่ง
      expect(stripCommandFillers('ตั้งค่า'), 'ตั้งค่า');
      expect(stripCommandFillers('ของกิน'), 'ของกิน');
      expect(stripCommandFillers('ครับ ค่ะ หน่อย'), '');
    });

    const cases = {
      // คำสุภาพ / ช่องว่าง
      'ช่วยวิเคราะห์สีหน่อยครับ': 'analyze_color',
      'วิ เค ราะห์ สี ค่ะ': 'analyze_color',
      'กรุณาเปิดหน้าตั้งค่าให้ทีจ้า': 'open_settings',
      // คำพ้อง
      'ถ่ายรูป': 'analyze_color',
      'สแกนสีให้หน่อย': 'analyze_color',
      'สีอะไรเนี่ย': 'analyze_color',
      'ไฟแดง': 'traffic_light',
      'ดูไฟเขียวหน่อย': 'traffic_light',
      'สัญญาณไฟจราจร': 'traffic_light',
      'มะม่วงสุกหรือยัง': 'food_ripeness',
      'ดูอาหาร': 'food_ripeness',
      'เสื้อผ้าเข้ากันไหม': 'match_outfit',
      'เซ็ตติ้ง': 'open_settings',
      'ทดสอบตาบอดสี': 'open_screening',
      'ผลย้อนหลัง': 'open_history',
      // สะกดเพี้ยนเล็กน้อยจากการรู้จำเสียง
      'วิเคราะสี': 'analyze_color',
      'ไฟจาราจร': 'traffic_light',
      'histry': 'open_history',
      // อังกฤษ
      'Is this mango ripe?': 'food_ripeness',
      'take a picture': 'analyze_color',
      'what colour is this': 'analyze_color',
      'traffic lights please': 'traffic_light',
      'What to wear today': 'match_outfit',
      'eye test': 'open_screening',
    };
    cases.forEach((text, id) {
      test('"$text" → $id', () => expect(idOf(text), id));
    });

    test('ไม่ตรงคำสั่งใดคืน null', () {
      for (final text in [
        'ครับ',
        'ช่วยหน่อยค่ะ',
        'สวัสดีตอนเช้า',
        'ร้องเพลงให้ฟัง',
        'บลาบลา',
        'please',
        'good morning',
        'play some music',
      ]) {
        expect(matcher.match(text), isNull, reason: text);
      }
    });

    test('ลองทุกตัวเลือก เลือกตัวที่ตรงที่สุด และบอกว่าตัวไหนตรง', () {
      final m = matcher.matchAny(['สวัสดี', 'ไฟจาราจร', 'ไฟจราจร']);
      expect(m?.command.id, 'traffic_light');
      expect(m?.transcript, 'ไฟจราจร', reason: 'ตรงตัวชนะสะกดเพี้ยน');
      expect(matcher.matchAny(['สวัสดี', 'hello']), isNull);
    });
  });

  group('VoiceCommandRouter ไม่ค้าง และส่งสาเหตุต่อ', () {
    final matcher = VoiceCommandMatcher(
      FeatureRegistry(featureModules).orbCommands,
    );

    test('บริการไม่ตอบกลับ: หมดเวลาแล้วยกเลิกการฟัง', () async {
      final input = _HangingSpeechInput();
      final router = VoiceCommandRouter(
        input: input,
        matcher: matcher,
        timeout: const Duration(milliseconds: 50),
      );
      final r = await router.listen(languageCode: 'th');
      expect(r.outcome, VoiceOutcome.noSpeech);
      expect(input.cancels, 1);
    });

    test('แปลงสถานะการฟังเป็นผลลัพธ์ พร้อมภาษาที่ใช้', () async {
      final input = FakeSpeechInput([
        const SpeechCapture(SpeechCaptureStatus.permissionDenied),
        const SpeechCapture(SpeechCaptureStatus.network),
        const SpeechCapture(SpeechCaptureStatus.languageUnsupported),
        const SpeechCapture(
          SpeechCaptureStatus.ok,
          ['hello', 'traffic light'],
          'en-US',
          true,
        ),
      ]);
      final router = VoiceCommandRouter(input: input, matcher: matcher);
      Future<VoiceOutcome> next() async =>
          (await router.listen(languageCode: 'th')).outcome;
      expect(await next(), VoiceOutcome.permissionDenied);
      expect(await next(), VoiceOutcome.network);
      expect(await next(), VoiceOutcome.languageUnsupported);
      final r = await router.listen(languageCode: 'th');
      expect(r.outcome, VoiceOutcome.matched);
      expect(r.transcript, 'traffic light');
      expect(r.localeId, 'en-US');
      expect(r.localeFallback, isTrue);
    });

    test('ข้อความว่างทั้งหมด = ไม่ได้ยิน', () {
      final router = VoiceCommandRouter(
        input: FakeSpeechInput(const []),
        matcher: matcher,
      );
      expect(router.resolve(['  ', '']).outcome, VoiceOutcome.noSpeech);
    });
  });

  group('CS Orb แสดงคำที่ได้ยินและสาเหตุ', () {
    Future<FakeSpeechInput> open(
      WidgetTester tester, {
      List<SpeechCapture> captures = const [],
      List<String> partials = const [],
      bool hold = false,
      String lang = 'th',
    }) async {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final input = FakeSpeechInput(
        [...captures],
        hold: hold,
        partials: partials,
      );
      final c = await makeContainer(
        prefs: {'settings.language': lang},
        speech: input,
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      return input;
    }

    testWidgets(
      'ระหว่างฟัง: แสดงคำที่ได้ยินใน live region แตะ Orb ซ้ำเพื่อหยุดแล้วทำตามคำสั่ง',
      (tester) async {
        final input = await open(
          tester,
          hold: true,
          captures: [
            const SpeechCapture(SpeechCaptureStatus.ok, [
              'ช่วยเปิดตั้งค่าหน่อย',
            ]),
          ],
        );
        final handle = tester.ensureSemantics();
        await tester.longPress(find.byKey(const Key('csOrb')));
        await tester.pump();
        expect(find.textContaining('แตะ Orb เพื่อหยุด'), findsOneWidget);

        input.hear('ช่วยเปิดตั้ง');
        await tester.pump();
        expect(find.text('ได้ยินว่า “ช่วยเปิดตั้ง”'), findsOneWidget);
        expect(find.byKey(const Key('orbIcon_listening')), findsOneWidget);
        expect(
          tester.getSemantics(find.text('ได้ยินว่า “ช่วยเปิดตั้ง”')),
          isSemantics(isLiveRegion: true),
        );

        await tester.tap(find.byKey(const Key('csOrb')));
        await tester.pumpAndSettle();
        expect(input.stops, 1);
        expect(find.widgetWithText(AppBar, 'ตั้งค่า'), findsOneWidget);
        handle.dispose();
      },
    );

    final errors = {
      SpeechCaptureStatus.permissionDenied: 'ยังไม่ได้รับสิทธิ์ใช้ไมโครโฟน',
      SpeechCaptureStatus.unavailable: 'ไม่มีบริการรู้จำเสียง',
      SpeechCaptureStatus.network: 'ต้องใช้อินเทอร์เน็ต',
      SpeechCaptureStatus.languageUnsupported: 'ยังไม่รองรับภาษาไทย',
    };
    errors.forEach((status, text) {
      testWidgets(
        '${status.name}: บอกสาเหตุพร้อมไอคอนมีปัญหา แล้วกลับเป็นปกติ',
        (tester) async {
          await open(tester, captures: [SpeechCapture(status)]);
          await tester.longPress(find.byKey(const Key('csOrb')));
          await tester.pumpAndSettle();
          expect(find.textContaining(text), findsOneWidget);
          expect(find.byKey(const Key('orbIcon_error')), findsOneWidget);
          await tester.pump(const Duration(seconds: 11));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('orbIcon_idle')), findsOneWidget);
        },
      );
    });

    testWidgets('ไม่ได้ยินเสียง: บอกวิธีพูดให้จับได้ ไม่ใช่สถานะมีปัญหา', (
      tester,
    ) async {
      await open(tester);
      await tester.longPress(find.byKey(const Key('csOrb')));
      await tester.pumpAndSettle();
      expect(find.textContaining('พูดใกล้ไมโครโฟน'), findsOneWidget);
      expect(find.byKey(const Key('orbIcon_error')), findsNothing);
    });

    testWidgets('เครื่องไม่มีภาษาไทย: ฟังภาษาสำรอง และบอกวิธีเพิ่มภาษาไทย', (
      tester,
    ) async {
      await open(
        tester,
        captures: [
          const SpeechCapture(
            SpeechCaptureStatus.ok,
            ['sing a song'],
            'en-US',
            true,
          ),
        ],
      );
      await tester.longPress(find.byKey(const Key('csOrb')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('ได้ยินว่า “sing a song” แต่ไม่ตรงกับคำสั่งใด'),
        findsOneWidget,
      );
      expect(
        find.textContaining('ไม่มีการรู้จำเสียงภาษาไทย จึงฟังเป็นภาษา en-US'),
        findsOneWidget,
      );
    });

    testWidgets('ภาษาอังกฤษ: ข้อความสาเหตุเป็นภาษาอังกฤษ', (tester) async {
      await open(
        tester,
        lang: 'en',
        captures: [const SpeechCapture(SpeechCaptureStatus.permissionDenied)],
      );
      await tester.longPress(find.byKey(const Key('csOrb')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('microphone permission was not granted'),
        findsOneWidget,
      );
    });
  });
}
