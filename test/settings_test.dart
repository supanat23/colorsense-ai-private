import 'dart:io';

import 'package:colorsense_ai/core/accessibility/tts_service.dart';
import 'package:colorsense_ai/core/ai/ai_mode.dart';
import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/database_seeder.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:colorsense_ai/features/screening/application/plate_generator.dart';
import 'package:colorsense_ai/features/screening/application/screening_scorer.dart';
import 'package:colorsense_ai/features/screening/data/screening_repository.dart';
import 'package:colorsense_ai/features/settings/privacy_page.dart';
import 'package:colorsense_ai/features/settings/settings_page.dart';
import 'package:colorsense_ai/features/welcome/welcome_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

class SettingsHarness {
  SettingsHarness(this.c, this.db, this.images, this.secure, this.tts);

  final ProviderContainer c;
  final AppDatabase db;
  final HistoryImageStore images;
  final FakeSecureStore secure;
  final FakeTts tts;

  AnalysisHistoryRepository get history =>
      AnalysisHistoryRepository(db, images);
}

Future<SettingsHarness> openSettings(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  bool resetPrefs = true,
  FakeTts? tts,
}) async {
  usePhoneView(tester);
  late AppDatabase db;
  late HistoryImageStore images;
  await tester.runAsync(() async {
    db = await makeTestDatabase();
    images = makeTestImageStore();
  });
  final secure = FakeSecureStore();
  tts ??= FakeTts();
  final c = await makeContainer(
    prefs: {'settings.language': 'th', ...prefs},
    resetPrefs: resetPrefs,
    database: db,
    images: images,
    secure: secure,
    tts: tts,
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).push('/settings');
  await tester.pumpAndSettle();
  return SettingsHarness(c, db, images, secure, tts);
}

/// Scrollable ของหน้าที่อยู่บนสุด (หน้าตั้งค่า หรือหน้านโยบายข้อมูล)
Finder pageScrollable() {
  for (final key in ['privacyList', 'settingsList']) {
    final list = find.byKey(Key(key));
    if (list.evaluate().isNotEmpty) {
      return find.descendant(of: list, matching: find.byType(Scrollable)).first;
    }
  }
  return find.byType(Scrollable).last;
}

/// ListView สร้างลูกแบบ lazy: กลับไปบนสุดแล้วเลื่อนลงจนเจอ
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  tester.state<ScrollableState>(pageScrollable()).position.jumpTo(0);
  await tester.pump();
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.drag(pageScrollable(), const Offset(0, -200));
    await tester.pump();
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await scrollTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// แตะแล้วรอให้งานฐานข้อมูล/ไฟล์ที่เกิดจากการแตะเสร็จจริง
Future<void> tapAndWait(WidgetTester tester, String key) async {
  await tapKey(tester, key);
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

AnalysisResult red() {
  final image = img.Image(width: 10, height: 10)
    ..clear(img.ColorRgb8(255, 0, 0));
  return AnalysisPipeline(loadTestClassifier()).analyze(image, 0.5, 0.5);
}

void main() {
  testWidgets(
    'ทุกหมวดครบ: ภาษา การแสดงผล เสียง AI ความเป็นส่วนตัว เกี่ยวกับแอป',
    (tester) async {
      await openSettings(tester);
      expect(find.byType(SettingsPage), findsOneWidget);
      for (final title in [
        'ภาษา',
        'การแสดงผล',
        'เสียง',
        'การวิเคราะห์ด้วย AI',
        'ความเป็นส่วนตัว',
        'เกี่ยวกับแอป',
      ]) {
        final f = find.text(title);
        await scrollTo(tester, f);
        expect(f, findsWidgets, reason: title);
      }
    },
  );

  testWidgets('เปลี่ยนตัวเลือกแล้วมีผลทันที และยังอยู่หลังเปิดแอปใหม่', (
    tester,
  ) async {
    final h = await openSettings(tester);
    await tapKey(tester, 'language_en');
    expect(find.text('Settings'), findsWidgets, reason: 'ภาษาเปลี่ยนทันที');
    await tapKey(tester, 'themeMode_dark');
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.dark,
    );
    await tapKey(tester, 'accent_teal');
    double bodySize() =>
        Theme.of(tester.element(find.byType(SettingsPage)))
            .textTheme
            .bodyLarge!
            .fontSize!;
    final before = bodySize();
    await tapKey(tester, 'fontScale_1.3');
    expect(
      bodySize() / before,
      closeTo(1.3, 0.01),
      reason: 'ขนาดตัวอักษรเปลี่ยนทันที',
    );
    await tapKey(tester, 'autoSpeakSwitch');
    await tapKey(tester, 'metricsSwitch');
    // เลือกชุดสีในหน้าของมันเอง (หน้าตั้งค่ามีแค่ทางเข้า)
    await tapKey(tester, 'profileDetailsButton');
    final tritanopia = find.byKey(const Key('profileCard_tritanopia'));
    await tester.ensureVisible(tritanopia);
    await tester.pumpAndSettle();
    await tester.tap(tritanopia);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('accentNormalOnly')));
    expect(find.byKey(const Key('accentNormalOnly')), findsOneWidget);
    expect(find.byKey(const Key('accent_teal')), findsNothing);

    final s = h.c.read(settingsProvider);
    expect(s.language, 'en');
    expect(s.themeMode, AppThemeMode.dark);
    expect(s.accent, NormalAccent.teal);
    expect(s.fontScale, 1.3);
    expect(s.autoSpeak, isFalse);
    expect(s.metricsEnabled, isTrue);
    expect(s.visionProfile, VisionProfile.tritanopia);

    // เปิดแอปใหม่ (อ่านจาก key-value ที่บันทึกไว้)
    final reopened = (await makeSettingsStore(reset: false)).load();
    expect(reopened, s);
  });

  testWidgets('ความเร็วเสียงและปุ่มทดลองฟังใช้ค่าล่าสุด', (tester) async {
    final h = await openSettings(tester);
    final slider = find.byKey(const Key('speechRateSlider'));
    await tester.scrollUntilVisible(slider, 200, scrollable: pageScrollable());
    // ป้าย เปิด/ปิด ข้างสวิตช์ทำให้แถวสูงขึ้น เลื่อนให้สไลเดอร์อยู่กลางจอก่อนลาก
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    await tester.drag(slider, const Offset(400, 0));
    await tester.pumpAndSettle();
    final rate = h.c.read(settingsProvider).speechRate;
    expect(rate, greaterThan(0.5));
    await tapKey(tester, 'testSpeechButton');
    expect(h.tts.spoken.single.text, contains('น้องหมึก'));
    expect(h.tts.spoken.single.lang, 'th');
    expect(h.tts.spoken.single.rate, rate);
  });

  testWidgets('เลือกเสียงพูดและโทนเสียง: ได้ฟังตัวอย่างทันทีและจำไว้', (
    tester,
  ) async {
    final h = await openSettings(
      tester,
      tts: FakeTts(
        available: const [
          TtsVoice(name: 'th-a', locale: 'th-TH', quality: 4),
          TtsVoice(name: 'th-b', locale: 'th-TH', needsNetwork: true),
        ],
      ),
    );
    await scrollTo(tester, find.byKey(const Key('voice_auto')));
    expect(find.text('เสียงที่ 1'), findsOneWidget);
    // เสียงที่ใช้เน็ตต้องบอกว่าข้อความถูกส่งออกไป
    expect(find.byKey(const Key('voiceOnlineNote')), findsOneWidget);
    await tapKey(tester, 'voice_th-b');
    expect(h.c.read(settingsProvider).voiceTh, 'th-b');
    expect(h.c.read(settingsProvider).voiceEn, isNull);
    expect(h.tts.spoken, hasLength(1));

    final pitch = find.byKey(const Key('speechPitchSlider'));
    await tester.ensureVisible(pitch);
    await tester.pumpAndSettle();
    await tester.drag(pitch, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(h.c.read(settingsProvider).speechPitch, maxSpeechPitch);

    final saved = (await makeSettingsStore(reset: false)).load();
    expect(saved.voiceTh, 'th-b');
    expect(saved.speechPitch, maxSpeechPitch);

    await tapKey(tester, 'voice_auto');
    expect(h.c.read(settingsProvider).voiceTh, isNull);
    expect((await makeSettingsStore(reset: false)).load().voiceTh, isNull);
  });

  testWidgets('เครื่องมีเสียงเดียวหรือไม่บอก: ไม่แสดงตัวเลือกเสียง', (
    tester,
  ) async {
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const Key('speechPitchSlider')));
    expect(find.byKey(const Key('voice_auto')), findsNothing);
  });

  for (final (failure, title) in [
    (SpeakOutcome.noEngine, 'เครื่องนี้ไม่มีโปรแกรมอ่านออกเสียง'),
    (SpeakOutcome.failed, 'สั่งอ่านแล้วแต่ไม่มีเสียงออก'),
    (SpeakOutcome.missingVoice, 'เครื่องนี้ยังไม่มีเสียงอ่านภาษาไทย'),
  ]) {
    testWidgets(
      'ทดลองฟังแล้วไม่มีเสียง (${failure.name}): บอกสาเหตุและวิธีแก้',
      (tester) async {
        await openSettings(tester, tts: FakeTts(failure: failure));
        await tapKey(tester, 'testSpeechButton');
        expect(find.text(title), findsOneWidget);
        expect(find.byKey(const Key('thaiVoiceSteps')), findsOneWidget);
        await tapKey(tester, 'thaiVoiceDismiss');
        expect(find.byKey(const Key('voiceHelpTitle')), findsNothing);
      },
    );
  }

  testWidgets('เลือกโหมด AI ได้ทันที ความยินยอมส่งภาพถามตอนส่งภาพครั้งแรก', (
    tester,
  ) async {
    final h = await openSettings(tester);
    await tapKey(tester, 'aiMode_online');
    expect(find.byType(AlertDialog), findsNothing);
    expect(h.c.read(settingsProvider).aiMode, AiMode.online);
    expect(h.c.read(settingsProvider).onlineImageConsent, isFalse);
    await tapKey(tester, 'aiMode_auto');
    expect(h.c.read(settingsProvider).aiMode, AiMode.auto);
    await tapKey(tester, 'aiMode_offline');
    expect(h.c.read(settingsProvider).aiMode, AiMode.offline);
  });

  testWidgets('ลบประวัติทั้งหมด: ลบรายการและภาพ แต่การตั้งค่ายังอยู่', (
    tester,
  ) async {
    final h = await openSettings(tester, prefs: {'settings.fontScale': 1.3});
    late String photo;
    await tester.runAsync(() async {
      await h.history.saveColorAnalysis(
        red(),
        saveImage: true,
        imageBytes: img.encodePng(img.Image(width: 2, height: 2)),
      );
      photo = (await h.history.search()).single.imagePath!;
    });
    await tapKey(tester, 'deleteHistoryTile');
    await tapAndWait(tester, 'confirmDeleteHistoryButton');
    expect(await tester.runAsync(() => h.history.search()), isEmpty);
    expect(File(photo).existsSync(), isFalse);
    expect(h.c.read(settingsProvider).fontScale, 1.3);
    expect(h.c.read(settingsProvider).onboardingDone, isTrue);
  });

  testWidgets(
    'ลบข้อมูลทั้งหมด: ยืนยัน 2 ขั้น ลบทุกที่ แล้วกลับไป Screen 01 เหมือนติดตั้งใหม่',
    (tester) async {
      final h = await openSettings(
        tester,
        prefs: {
          'settings.fontScale': 1.6,
          'settings.themeMode': 'dark',
          'settings.visionProfile': 'protanopia',
          'settings.metricsEnabled': true,
        },
      );
      late String photo;
      late String oldUser;
      await tester.runAsync(() async {
        oldUser = await localUserId(h.db);
        await h.history.saveColorAnalysis(
          red(),
          saveImage: true,
          imageBytes: img.encodePng(img.Image(width: 2, height: 2)),
        );
        await h.history.saveColorAnalysis(red(), saveImage: false);
        photo = (await h.history.search())
            .firstWhere((e) => e.imagePath != null)
            .imagePath!;
        await ScreeningRepository(h.db).save(
          scoreScreening([
            for (final p in screeningPlates) PlateAnswer(p, p.digit),
          ]),
        );
      });

      // ขั้นที่ 1 ยกเลิก: ไม่มีอะไรถูกลบ
      await tapKey(tester, 'wipeAllTile');
      await tapKey(tester, 'settingsCancelButton');
      // ขั้นที่ 2 ยกเลิก: ไม่มีอะไรถูกลบ
      await tapKey(tester, 'wipeAllTile');
      await tapKey(tester, 'wipeStep1Continue');
      expect(find.text('ยืนยันครั้งสุดท้าย'), findsOneWidget);
      await tapKey(tester, 'settingsCancelButton');
      expect(await tester.runAsync(() => h.history.search()), hasLength(2));
      expect(File(photo).existsSync(), isTrue);
      expect(h.secure.deleteAllCalls, 0);
      expect(find.byType(SettingsPage), findsOneWidget);

      // ยืนยันครบ 2 ขั้น
      await tapKey(tester, 'wipeAllTile');
      await tapKey(tester, 'wipeStep1Continue');
      await tapAndWait(tester, 'wipeStep2Confirm');

      expect(
        find.byType(WelcomePage),
        findsOneWidget,
        reason: 'กลับไป Screen 01',
      );
      expect(find.byType(SettingsPage), findsNothing);

      // ไฟล์ภาพ
      expect(File(photo).existsSync(), isFalse);
      // secure storage
      expect(h.secure.deleteAllCalls, 1);
      // key-value: ไม่เหลือค่าใดเลย และการตั้งค่ากลับเป็นค่าเริ่มต้น
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), isEmpty);
      expect(h.c.read(settingsProvider), const AppSettings());
      // SQLite: ไม่เหลือข้อมูลของผู้ใช้ แต่ข้อมูลตั้งต้นกลับมาครบ และผู้ใช้ใหม่
      await tester.runAsync(() async {
        expect(await h.history.search(), isEmpty);
        expect(await h.db.select(h.db.colorAnalysis).get(), isEmpty);
        expect(await h.db.select(h.db.aiProcessingLogs).get(), isEmpty);
        expect(await h.db.select(h.db.visionScreeningResults).get(), isEmpty);
        final users = await h.db.select(h.db.users).get();
        expect(users, hasLength(1));
        expect(users.single.id, isNot(oldUser));
        expect(
          await h.db.select(h.db.visionProfileThemes).get(),
          hasLength(10),
        );
        expect(
          await h.db.select(h.db.colorReferences).get(),
          hasLength(loadTestClassifier().references.length),
        );
      });

      // เปิดแอปใหม่ต้องเริ่มที่หน้าต้อนรับ
      expect(
        (await makeSettingsStore(reset: false)).load().onboardingDone,
        isFalse,
      );
    },
  );

  for (final lang in ['th', 'en']) {
    testWidgets(
      'นโยบายข้อมูล ($lang): เก็บอะไร ที่ไหน ส่งออกเมื่อไร ลบอย่างไร',
      (tester) async {
        await openSettings(tester, prefs: {'settings.language': lang});
        await tapKey(tester, 'privacyPolicyTile');
        expect(find.byType(PrivacyPage), findsOneWidget);
        for (final k in [
          'privacyWhat',
          'privacyWhere',
          'privacySend',
          'privacyDelete',
        ]) {
          final f = find.byKey(Key(k));
          if (f.evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              f,
              200,
              scrollable: pageScrollable(),
            );
          }
          expect(f, findsOneWidget, reason: k);
        }
      },
    );

    testWidgets('ไม่ overflow ที่ fontScale 1.6 ($lang)', (tester) async {
      await openSettings(
        tester,
        prefs: {'settings.language': lang, 'settings.fontScale': 1.6},
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byKey(const Key('aboutTile')),
        300,
        scrollable: pageScrollable(),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
