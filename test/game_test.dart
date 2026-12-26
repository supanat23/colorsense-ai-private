import 'dart:convert';
import 'dart:io';

import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/orb/voice_command_router.dart';
import 'package:colorsense_ai/core/storage/data_wipe_service.dart';
import 'package:colorsense_ai/features/game/data/game_engine.dart';
import 'package:colorsense_ai/features/game/data/game_save_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_helpers.dart';
import 'helpers.dart';

class FakeGameEngine implements GameEngine {
  bool started = false;
  bool disposed = false;
  bool paused = false;
  late VoidCallback fail;

  @override
  void start({required VoidCallback onFailed}) {
    started = true;
    fail = onFailed;
  }

  @override
  Widget view() => const SizedBox.expand(key: Key('fakeGame'));

  @override
  Future<void> setPaused(bool value) async => paused = value;

  @override
  void dispose() => disposed = true;
}

void main() {
  setUpAll(loadAppFonts);

  final enterDialog = find.byKey(const Key('gameEnterDialog'));
  final exitDialog = find.byKey(const Key('gameExitDialog'));
  final exitButton = find.byKey(const Key('gameExitButton'));
  final game = find.byKey(const Key('fakeGame'));
  final home = find.byKey(const Key('dashboardList')).hitTestable();
  final yes = find.byKey(const Key('gameConfirmYes'));
  final no = find.byKey(const Key('gameConfirmNo'));

  Future<(ProviderContainer, FakeGameEngine)> open(
    WidgetTester tester, {
    String mode = 'light',
    double scale = 1.0,
    String lang = 'th',
  }) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final engine = FakeGameEngine();
    final c = await makeContainer(
      prefs: {
        'settings.language': lang,
        'settings.themeMode': mode,
        'settings.fontScale': scale,
      },
      overrides: [gameEngineFactoryProvider.overrideWithValue(() => engine)],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    return (c, engine);
  }

  Future<void> tapCard(WidgetTester tester) async {
    await openHomeTab(tester, 'learn');
    final card = find.byKey(const Key('dashboardCard_game'));
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('กดจากหน้าหลักแล้วถามก่อน ปฏิเสธแล้วอยู่หน้าหลักต่อ', (
    tester,
  ) async {
    final (_, engine) = await open(tester);
    await tapCard(tester);
    expect(enterDialog, findsOneWidget);
    expect(engine.started, isFalse);
    await tap(tester, no);
    expect(enterDialog, findsNothing);
    expect(home, findsOneWidget);
    // เปิดถามอีกครั้งแล้วกดปุ่มย้อนของมือถือ = ไม่เข้า
    await tapCard(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(enterDialog, findsNothing);
    expect(home, findsOneWidget);
    expect(engine.started, isFalse);
  });

  testWidgets('ยืนยันแล้วเข้าเกมเต็มจอ ออกต้องยืนยันแล้วกลับหน้าหลัก', (
    tester,
  ) async {
    final (_, engine) = await open(tester);
    await tapCard(tester);
    await tap(tester, yes);
    expect(game, findsOneWidget);
    expect(engine.started, isTrue);
    expect(find.byKey(const Key('csOrb')).hitTestable(), findsNothing);

    await tap(tester, exitButton);
    expect(exitDialog, findsOneWidget);
    expect(engine.paused, isTrue, reason: 'เวลาในเกมหยุดระหว่างถาม');
    await tap(tester, no);
    expect(game, findsOneWidget);
    expect(engine.paused, isFalse);

    await tap(tester, exitButton);
    await tap(tester, yes);
    expect(game, findsNothing);
    expect(engine.disposed, isTrue);
    expect(home, findsOneWidget);
  });

  testWidgets('ปุ่มย้อนของมือถือในเกมถามยืนยันเหมือนปุ่มออก', (tester) async {
    await open(tester);
    await tapCard(tester);
    await tap(tester, yes);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exitDialog, findsOneWidget);
    // ย้อนอีกครั้ง = ปิดคำถาม เล่นต่อ
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exitDialog, findsNothing);
    expect(game, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, yes);
    expect(home, findsOneWidget);
  });

  testWidgets('เข้าหน้าเกมตรง ๆ ก็ยังถามก่อน และปฏิเสธแล้วไปหน้าหลัก', (
    tester,
  ) async {
    final (c, engine) = await open(tester);
    c.read(appRouterProvider).go('/game/play');
    await tester.pumpAndSettle();
    expect(enterDialog, findsOneWidget);
    expect(engine.started, isFalse);
    await tap(tester, no);
    expect(home, findsOneWidget);
  });

  testWidgets('สลับไปแอปอื่นแล้วเกมหยุด กลับมาเล่นต่อ', (tester) async {
    final (_, engine) = await open(tester);
    await tapCard(tester);
    await tap(tester, yes);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(engine.paused, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(engine.paused, isFalse);
  });

  testWidgets('เปิดเกมไม่สำเร็จ: บอกผู้ใช้ และยังออกได้', (tester) async {
    final (_, engine) = await open(tester);
    await tapCard(tester);
    await tap(tester, yes);
    engine.fail();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gameFailed')), findsOneWidget);
    expect(exitButton, findsOneWidget);
  });

  for (final (mode, scale, lang) in [
    ('light', 1.0, 'th'),
    ('dark', 1.6, 'th'),
    ('dark', 1.6, 'en'),
  ]) {
    testWidgets('ไม่ล้นและแตะได้: $mode x$scale $lang', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, mode: mode, scale: scale, lang: lang);
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }

      await tapCard(tester);
      await check();
      await tap(tester, yes);
      await check();
      await tap(tester, exitButton);
      await check();
      handle.dispose();
    });
  }

  testWidgets('คำสั่งเสียงเปิดโหมดเกม', (tester) async {
    final (c, _) = await open(tester);
    final matcher = c.read(voiceCommandRouterProvider).matcher;
    expect(matcher.match('อยากเล่นเกม')?.command.location, '/game');
    expect(matcher.match('open game mode')?.command.location, '/game');
  });

  testWidgets('เหรียญอยู่ในเครื่อง และหายเมื่อลบข้อมูลทั้งหมด', (tester) async {
    final (c, _) = await open(tester);
    // ปิดหน้าหลักก่อน: การ์ดสีล่าสุดเฝ้าฐานข้อมูลด้วยเวลาจำลองของเทสต์
    // ซึ่งไม่เดินระหว่าง runAsync (ลบขณะเฝ้าอยู่จริง ดู home_page_test)
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final store = c.read(gameSaveStoreProvider);
      expect(await store.load(), isNull);
      await store.save({
        'rewards': {'points': 120},
      });
      expect(await store.load(), '{"rewards":{"points":120}}');
      await c.read(dataWipeServiceProvider).wipeEverything();
      expect(await store.load(), isNull);
    });
  });

  test('ไฟล์เกมไม่เรียกอินเทอร์เน็ต ไม่มีการเข้าสู่ระบบ และมีครบ 3 เกม', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(html, isNot(matches(RegExp('https?://|fetch\\(|XMLHttpRequest'))));
    expect(html, contains("default-src 'none'"));
    for (final gone in ['login', 'Google', 'LEDGame', 'LaundryGame']) {
      expect(html, isNot(contains(gone)));
    }
    for (final kept in ['MarketGame', 'TransitGame', 'TrafficGame']) {
      expect(html, contains('const $kept = {'));
    }
    final dir = File(WebViewGameEngine.assetPath).parent.path;
    for (final m in RegExp('href="([^"]+)"').allMatches(html)) {
      final css = File('$dir/${m[1]}').readAsStringSync();
      expect(
        css,
        isNot(matches(RegExp('url\\(["\']?http|@import'))),
        reason: m[1],
      );
    }
  });

  test('น้องหมึกมีวิธีเล่นครบทุกเกม และจำได้ว่าแนะนำไปแล้ว', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(html, contains("['tour', ...this.GAMES]"));
    expect(html, contains('if (!Player.data.seen.tour) Helper.tour();'));
    final guides = html.substring(html.indexOf('      guides: {'));
    for (final game in ['market', 'transit', 'traffic']) {
      expect(guides, contains('        $game: {\n          title: '));
    }
  });

  test('เกมไฟจราจร: ไฟเหลืองต้องชะลอเสมอ และนับตั้งแต่นิ้วแตะ', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(html, contains("if (light === 'amber') return { ok: 'slow'"));
    expect(html, isNot(contains("light: 'amber', carBrake: true")));
    for (final choice in ['go', 'slow', 'brake']) {
      expect(
        html,
        contains(
          'data-trf="$choice" onpointerdown="TrafficGame.press(event)" '
          'onclick="TrafficGame.click(event)"',
        ),
      );
    }
  });

  test('เกมขึ้นรถ: แตะรถคันไหนนับคันนั้น และปุ่มนับตั้งแต่นิ้วแตะ', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(
      html,
      contains('this.canvas.onpointerdown = (e) => this.tapVehicle(e);'),
    );
    expect(
      html,
      contains(
        'onpointerdown="TransitGame.press(event)" '
        'onclick="TransitGame.click(event)"',
      ),
    );
  });

  test('เกมคัดผลไม้: เวลาหยุดเมื่อหัวใจหมด และแตะลูกที่ผิดซ้ำไม่นับ', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(html, contains('get playing() { return this.hearts > 0'));
    expect(html, contains('if (!this.playing || !this.shownAt'));
    expect(html, contains('!it.collected && !it.wrongMark'));
  });

  test('โจทย์ของเกมคัดผลไม้และเกมขึ้นรถเป็นตัวใหญ่', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(html, contains('id="mkt-fruit-title" class="ask-main'));
    expect(html, contains('id="trn-ticket-name" class="ask-main'));
    expect(html, contains('.ask-main { font-size: 28px'));
  });

  testWidgets('โหมดเกมล็อกแนวตั้ง และคืนการหมุนจอเมื่อออก', (tester) async {
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          calls.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester);
    await tapCard(tester);
    await tester.tap(yes);
    await tester.pumpAndSettle();
    expect(game, findsOneWidget);
    expect(calls, [
      ['DeviceOrientation.portraitUp'],
    ]);
    await tester.tap(exitButton);
    await tester.pumpAndSettle();
    await tester.tap(yes);
    await tester.pumpAndSettle();
    expect(home, findsOneWidget);
    expect(calls.last, isEmpty);
  });

  test('ถามก่อนทิ้งรอบที่เล่นค้าง และก่อนใช้เหรียญ', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    expect(html, contains('id="btn-global-hub" onclick="App.leaveGame()"'));
    expect(html, isNot(contains('onclick="MarketGame.setDifficulty')));
    expect(html, contains('redeemOrEquip(itemId, confirmed = false)'));
    expect(html, contains('levelUp(confirmed = false)'));
  });

  test('สัญลักษณ์ ColorSym ในเกมตรงกับของแอป', () {
    final html = File(WebViewGameEngine.assetPath).readAsStringSync();
    for (final MapEntry(key: code, value: path) in colorSymSymbols.entries) {
      final svg = File(path).readAsStringSync();
      final box = RegExp(r'viewBox="0 0 ([\d.]+) ').firstMatch(svg)![1];
      final d = RegExp(r'\sd="([^"]+)"').firstMatch(svg)![1];
      expect(html, contains("$code: [$box, '$d']"), reason: code);
    }
    expect(html, contains('zoom: $colorSymArtScale,'));

    // ชื่อสีเดียวกันต้องได้สัญลักษณ์เดียวกันทั้งในเกมและในแอป
    final codes = {
      for (final m in RegExp(
        r"([\u0E00-\u0E7F]+): '([A-Z])'",
      ).allMatches(RegExp('codes: {[^}]+}').firstMatch(html)![0]!))
        m[1]!: m[2]!,
    };
    expect(codes, hasLength(12));
    final refs = jsonDecode(
      File('assets/data/color_references.json').readAsStringSync(),
    );
    final list = (refs is List ? refs : (refs as Map)['colors']) as List;
    final app = {
      for (final r in list.cast<Map>()) r['name_th']: r['colorsym_code'],
    };
    codes.forEach((name, code) => expect(code, app[name], reason: name));
  });
}
