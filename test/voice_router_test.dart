import 'package:colorsense_ai/core/device/speech_input.dart';
import 'package:colorsense_ai/core/navigation/feature_module.dart';
import 'package:colorsense_ai/core/orb/voice_command_router.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/features/dashboard/dashboard_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// รู้จำเสียงปลอม คืนผลตามลำดับที่กำหนด
class FakeSpeechInput implements SpeechInput {
  FakeSpeechInput(this.captures);

  final List<SpeechCapture> captures;
  final List<String> languages = [];
  int cancels = 0;

  @override
  Future<SpeechCapture> listenOnce({required String languageCode}) async {
    languages.add(languageCode);
    return captures.removeAt(0);
  }

  @override
  Future<void> cancel() async => cancels++;
}

void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  final matcher = VoiceCommandMatcher(
    FeatureRegistry(featureModules).orbCommands,
  );
  String? idOf(String text) => matcher.match(text)?.command.id;

  group('จับคู่คำสั่งเสียง', () {
    const cases = {
      'วิเคราะห์สี': 'analyze_color',
      'ช่วยวิเคราะห์สีหน่อย': 'analyze_color',
      'วิเคราะห์ สี ให้หน่อยครับ': 'analyze_color',
      'อ่านสี': 'analyze_color',
      'ช่วยอ่านสีให้ฟังหน่อย': 'analyze_color',
      'analyze color': 'analyze_color',
      'Analyze Color!': 'analyze_color',
      'please analyze this color': 'analyze_color',
      'can you read color for me': 'analyze_color',
      'ประวัติ': 'open_history',
      'เปิดประวัติ': 'open_history',
      'ขอดูประวัติหน่อย': 'open_history',
      'history': 'open_history',
      'open my history please': 'open_history',
      'ตั้งค่า': 'open_settings',
      'ไปหน้าตั้งค่า': 'open_settings',
      'settings': 'open_settings',
      'Open settings.': 'open_settings',
      'go to setting': 'open_settings',
      'เกี่ยวกับแอป': 'open_about',
    };
    cases.forEach((text, id) {
      test('"$text" → $id', () => expect(idOf(text), id));
    });

    test('ไม่ตรงคำสั่งใดคืน null', () {
      for (final text in [
        '',
        '   ',
        'สวัสดี',
        'อ่าน',
        'สี',
        'hello there',
        'color',
        'what time is it',
      ]) {
        expect(matcher.match(text), isNull, reason: text);
      }
    });

    test(
      'normalizeSpeech ตัดเครื่องหมายและช่องว่างเกิน แต่คงสระและวรรณยุกต์ไทย',
      () {
        expect(normalizeSpeech('  Analyze,   COLOR!! '), 'analyze color');
        expect(normalizeSpeech('“วิเคราะห์สี” ครับ'), 'วิเคราะห์สี ครับ');
      },
    );

    test('ลองตัวเลือกจากการรู้จำเสียงทีละตัว', () {
      expect(
        matcher.matchAny(['สวัสดี', 'เปิดประวัติ'])?.command.id,
        'open_history',
      );
      expect(matcher.matchAny(['สวัสดี', 'hello']), isNull);
    });

    test('รายการคำสั่งที่ใช้ได้ตามภาษา', () {
      expect(
        matcher.examples('th'),
        containsAll(['วิเคราะห์สี', 'อ่านสี', 'ประวัติ', 'ตั้งค่า']),
      );
      expect(
        matcher.examples('en'),
        containsAll(['analyze color', 'read color', 'history', 'settings']),
      );
    });

    test('คำที่ยาวกว่า (เจาะจงกว่า) ชนะ', () {
      final m = VoiceCommandMatcher(const [
        OrbCommand(id: 'short', location: '/a', keywordsTh: ['สี']),
        OrbCommand(id: 'long', location: '/b', keywordsTh: ['วิเคราะห์สี']),
      ]);
      expect(m.match('ช่วยวิเคราะห์สี')?.command.id, 'long');
      expect(m.match('สีอะไร')?.command.id, 'short');
    });
  });

  group('VoiceCommandRouter', () {
    test('แปลงผลการฟังเป็นผลลัพธ์', () async {
      final input = FakeSpeechInput([
        const SpeechCapture(SpeechCaptureStatus.ok, ['ช่วยวิเคราะห์สีหน่อย']),
        const SpeechCapture(SpeechCaptureStatus.ok, ['ร้องเพลงให้ฟัง']),
        const SpeechCapture(SpeechCaptureStatus.noSpeech),
        const SpeechCapture(SpeechCaptureStatus.unavailable),
      ]);
      final router = VoiceCommandRouter(input: input, matcher: matcher);

      final ok = await router.listen(languageCode: 'th');
      expect(ok.outcome, VoiceOutcome.matched);
      expect(ok.match!.command.location, '/analyze');
      expect(
        (await router.listen(languageCode: 'th')).outcome,
        VoiceOutcome.notUnderstood,
      );
      expect(
        (await router.listen(languageCode: 'en')).outcome,
        VoiceOutcome.noSpeech,
      );
      expect(
        (await router.listen(languageCode: 'en')).outcome,
        VoiceOutcome.unavailable,
      );
      expect(input.languages, ['th', 'th', 'en', 'en']);
    });

    test('speechLocaleFor', () {
      expect(speechLocaleFor('th'), 'th_TH');
      expect(speechLocaleFor('en'), 'en_US');
    });
  });

  group('แผ่นคำสั่งเสียงบน Dashboard', () {
    Future<(FakeSpeechInput, FakeTts)> open(
      WidgetTester tester,
      List<SpeechCapture> captures, {
      String lang = 'th',
    }) async {
      usePhoneView(tester);
      final input = FakeSpeechInput(captures);
      final tts = FakeTts();
      final c = await makeContainer(
        prefs: {'settings.language': lang},
        overrides: [speechInputProvider.overrideWithValue(input)],
        tts: tts,
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voiceCommandButton')));
      await tester.pumpAndSettle();
      return (input, tts);
    }

    testWidgets('พูด "ช่วยเปิดประวัติหน่อย" แล้วไปหน้าประวัติ', (tester) async {
      await open(tester, [
        const SpeechCapture(SpeechCaptureStatus.ok, ['ช่วยเปิดประวัติหน่อย']),
      ]);
      expect(find.byKey(const Key('voiceSheet')), findsNothing);
      expect(find.byType(DashboardPage), findsNothing);
      expect(find.widgetWithText(AppBar, 'ประวัติ'), findsOneWidget);
    });

    testWidgets('ไม่เข้าใจ: พูดตอบ แสดงคำสั่งที่ใช้ได้ และลองใหม่ได้', (
      tester,
    ) async {
      final (input, tts) = await open(tester, [
        const SpeechCapture(SpeechCaptureStatus.ok, ['ร้องเพลงให้ฟังหน่อย']),
        const SpeechCapture(SpeechCaptureStatus.ok, ['ตั้งค่า']),
      ]);
      expect(find.text('ขอโทษ ไม่เข้าใจคำสั่งนี้'), findsOneWidget);
      expect(tts.spoken.single.text, 'ขอโทษ ไม่เข้าใจคำสั่งนี้');
      expect(tts.spoken.single.lang, 'th');
      expect(find.text('ได้ยินว่า “ร้องเพลงให้ฟังหน่อย”'), findsOneWidget);
      expect(find.text('“วิเคราะห์สี”'), findsOneWidget);
      expect(find.text('“ประวัติ”'), findsOneWidget);

      await tester.tap(find.byKey(const Key('voiceTryAgainButton')));
      await tester.pumpAndSettle();
      expect(input.languages, ['th', 'th']);
      expect(find.widgetWithText(AppBar, 'ตั้งค่า'), findsOneWidget);
    });

    testWidgets('ใช้ไมโครโฟนไม่ได้: แจ้งเหตุผล (en)', (tester) async {
      await open(tester, [
        const SpeechCapture(SpeechCaptureStatus.unavailable),
      ], lang: 'en');
      expect(
        find.textContaining('Voice commands are not available'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('voiceTryAgainButton')), findsOneWidget);
    });
  });
}
