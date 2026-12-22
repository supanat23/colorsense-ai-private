import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/features/chat/application/chat_engine.dart';
import 'package:colorsense_ai/features/chat/presentation/chat_replies.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:colorsense_ai/features/history/presentation/history_page.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_helpers.dart';
import 'helpers.dart';

void main() {
  group('ChatEngine', () {
    ChatEngine engine() => ChatEngine(FeatureRegistry(featureModules));

    test('จับเรื่องได้ทั้งไทยและอังกฤษ', () {
      const cases = {
        'สวัสดี': ChatTopic.greeting,
        'hi': ChatTopic.greeting,
        'ทำอะไรได้บ้าง': ChatTopic.capabilities,
        'What can you do?': ChatTopic.capabilities,
        'เล่ามุกหน่อย': ChatTopic.joke,
        'ขอบคุณนะ': ChatTopic.thanks,
        'เธอเป็น AI ไหม': ChatTopic.areYouAi,
        'asdfgh': ChatTopic.fallback,
      };
      cases.forEach((text, topic) {
        expect(engine().reply(text).topic, topic, reason: text);
      });
    });

    test('ถามถึงฟีเจอร์: แนะนำฟีเจอร์นั้นพร้อมปุ่มเปิด', () {
      const cases = {
        'อยากดูประวัติ': '/history',
        'กล้วยสุกหรือยัง': '/food',
        'ไฟจราจร': '/traffic',
      };
      cases.forEach((text, location) {
        final a = engine().reply(text);
        expect(a.topic, ChatTopic.feature, reason: text);
        expect(a.module!.location, location, reason: text);
      });
    });

    test('ข้อความเสี่ยงอันตรายมาก่อนเรื่องอื่นเสมอ', () {
      expect(engine().reply('สวัสดี เบื่อมาก อยากตาย').topic, ChatTopic.crisis);
    });

    test('ทุกเรื่องมีคำตอบทั้งสองภาษา', () {
      final registry = FeatureRegistry(featureModules);
      for (final lang in ['th', 'en']) {
        final l10n = lookupAppLocalizations(Locale(lang));
        for (final topic in ChatTopic.values) {
          for (var turn = 0; turn < 4; turn++) {
            final text = chatReplyText(
              l10n,
              ChatAnswer(
                topic,
                turn: turn,
                module: topic == ChatTopic.feature
                    ? registry.dashboardModules.first
                    : null,
              ),
            );
            expect(text.trim(), isNotEmpty, reason: '$lang $topic');
          }
        }
      }
    });
  });

  group('หน้าแชท', () {
    setUpAll(loadAppFonts);

    Future<dynamic> open(
      WidgetTester tester, {
      double fontScale = 1.0,
      String lang = 'th',
      FakeTts? tts,
    }) async {
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await makeContainer(
        prefs: {'settings.language': lang, 'settings.fontScale': fontScale},
        tts: tts,
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/chat');
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('พิมพ์คุยแล้วได้คำตอบ และกดปุ่มเปิดฟีเจอร์ได้', (tester) async {
      final tts = FakeTts();
      await open(tester, tts: tts);
      expect(find.byKey(const Key('chatNote')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('chatInput')),
        'อยากดูประวัติ',
      );
      await tester.tap(find.byKey(const Key('chatSendButton')));
      await tester.pumpAndSettle();
      expect(find.text('อยากดูประวัติ'), findsOneWidget);
      expect(tts.spoken, isEmpty, reason: 'พิมพ์คุย ไม่อ่านออกเสียงเอง');
      final openButton = find.byKey(const Key('chatOpen_history'));
      await tester.ensureVisible(openButton);
      await tester.pumpAndSettle();
      await tester.tap(openButton);
      await tester.pumpAndSettle();
      expect(find.byType(HistoryPage), findsOneWidget);
    });

    for (final lang in ['th', 'en']) {
      testWidgets('ไม่ล้นที่ตัวอักษร 1.6 ($lang)', (tester) async {
        await open(tester, fontScale: 1.6, lang: lang);
        await tester.tap(find.byKey(const Key('chatChip_0')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
