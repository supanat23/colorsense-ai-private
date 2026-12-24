import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/features/library/application/colorsym_lessons.dart';
import 'package:colorsense_ai/features/library/presentation/book_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_helpers.dart';
import 'helpers.dart';

Future<ProviderContainer> openAt(
  WidgetTester tester,
  String path, {
  String mode = 'light',
  double scale = 1.0,
  String lang = 'th',
  FakeTts? tts,
}) async {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final c = await makeContainer(
    tts: tts,
    prefs: {
      'settings.language': lang,
      'settings.themeMode': mode,
      'settings.fontScale': scale,
    },
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).push(path);
  await tester.pumpAndSettle();
  return c;
}

void main() {
  setUpAll(loadAppFonts);

  test('ทุกสัญลักษณ์มีสีอ้างอิงที่ใช้ code ตรงกัน และสีแม่มีจริง', () {
    final refs = {for (final r in loadTestClassifier().references) r.id: r};
    expect(symReferenceIds.keys.toSet(), colorSymSymbols.keys.toSet());
    symReferenceIds.forEach((code, id) {
      expect(refs[id]!.colorSymCode, code, reason: id);
    });
    expect({
      ...primarySymCodes,
      ...neutralSymCodes,
      ...symMixes.keys,
    }, colorSymSymbols.keys.toSet());
    for (final parts in symMixes.values) {
      expect([...primarySymCodes, ...neutralSymCodes], containsAll(parts));
    }
  });

  testWidgets('เปิดห้องสมุดจากหน้าหลัก และน้องหมึกลอยอยู่', (tester) async {
    await openAt(tester, '/');
    await openHomeTab(tester, 'learn');
    final card = find.byKey(const Key('dashboardCard_library'));
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('libraryList')), findsOneWidget);
    expect(find.byKey(const Key('csOrb')).hitTestable(), findsOneWidget);
    await tester.tap(find.byKey(const Key('libraryBook_basics')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('symbolCard_R')), findsOneWidget);
    expect(find.byKey(const Key('csOrb')).hitTestable(), findsOneWidget);
  });

  testWidgets('ชื่อหนังสือที่ไม่มีจริงกลับไปชั้นหนังสือ', (tester) async {
    await openAt(tester, '/library/nope');
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('libraryList')), findsOneWidget);
  });

  testWidgets('กดอ่านให้ฟังแล้วพูดเนื้อหาของเล่ม', (tester) async {
    final tts = FakeTts();
    await openAt(tester, '/library/mixing', tts: tts);
    await tester.tap(find.byKey(const Key('bookReadButton')));
    await tester.pumpAndSettle();
    expect(tts.spoken.single.toString(), contains('แดง + เหลือง ได้ ส้ม'));
  });

  testWidgets('เกม: ตอบผิดลองใหม่ได้ ตอบครบทุกข้อแล้วสรุปคะแนน', (
    tester,
  ) async {
    await openAt(tester, '/library/quiz');
    for (var i = 0; i < symMixes.length; i++) {
      final answer = tester
          .widgetList<MixEquation>(find.byType(MixEquation))
          .map((m) => symMixes.entries.firstWhere((e) => e.value == m.parts))
          .single
          .key;
      if (i == 0) {
        final wrong = symMixes.keys.firstWhere(
          (c) =>
              c != answer &&
              find.byKey(Key('quizOption_$c')).evaluate().isNotEmpty,
        );
        await tester.tap(find.byKey(Key('quizOption_$wrong')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('quizNext')), findsNothing);
      }
      await tester.tap(find.byKey(Key('quizOption_$answer')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('quizNext')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quizNext')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('quizDone')), findsOneWidget);
    expect(find.textContaining('5 จาก 6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quizAgain')));
    await tester.pumpAndSettle();
    expect(find.byType(MixEquation), findsOneWidget);
  });

  for (final (mode, scale) in [('light', 1.0), ('dark', 1.6)]) {
    for (final path in ['', for (final b in LibraryBook.values) '/${b.name}']) {
      testWidgets('ไม่ล้น แตะได้ และมีป้ายชื่อ: $path $mode x$scale', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await openAt(tester, '/library$path', mode: mode, scale: scale);
        for (var i = 0; i < 10; i++) {
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          final list = find.byType(Scrollable).hitTestable().first;
          await tester.drag(list, const Offset(0, -450));
          await tester.pumpAndSettle();
        }
        if (path == '/symbols') {
          expect(find.byType(ColorNameLabel), findsWidgets);
        }
        handle.dispose();
      });
    }
  }
}
