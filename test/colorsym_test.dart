import 'dart:io';

import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/features/settings/about_page.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/analysis_result_panel.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// แสดง [child] ในแอปเปล่าที่มีธีมและภาษา
Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  String lang = 'en',
}) async {
  final c = await makeContainer(prefs: {'settings.language': lang});
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildAppTheme(
            ref.watch(colorTokensProvider(Brightness.light)),
          ),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final classifier = loadTestClassifier();
  final allCodes = classifier.references.map((r) => r.colorSymCode).toSet();

  setUp(resetColorSymWarnings);

  group('ColorSymSymbol', () {
    testWidgets(
      'code ที่ไม่มีในระบบ: คืนช่องว่างขนาดเท่าเดิม ไม่เดารูป และเตือนครั้งเดียว',
      (tester) async {
        final logs = <String?>[];
        final original = debugPrint;
        debugPrint = (message, {wrapWidth}) => logs.add(message);
        addTearDown(() => debugPrint = original);

        await pumpInApp(
          tester,
          const Column(
            children: [
              ColorSymSymbol(code: 'not_in_system', size: 30),
              ColorSymSymbol(code: 'not_in_system', size: 30),
            ],
          ),
        );
        final missing = find.byKey(
          const ValueKey('colorSymMissing_not_in_system'),
        );
        expect(missing, findsNWidgets(2));
        expect(tester.getSize(missing.first), const Size(30, 30));
        expect(find.byType(SvgPicture), findsNothing);
        expect(warnedColorSymCodes, {'not_in_system'});
        expect(logs.where((m) => m!.contains('not_in_system')), hasLength(1));
      },
    );

    test('ทุกสีอ้างอิงมี code และมีไฟล์สัญลักษณ์ (ไม่มี code ที่ขาด)', () {
      expect(missingColorSymCodes(allCodes), isEmpty);
      expect(allCodes, everyElement(isIn(colorSymSymbols.keys)));
    });

    test('มี 11 สัญลักษณ์ตามระบบ ColorSym และไฟล์ SVG ครบ', () {
      expect(colorSymSymbols.keys.toSet(), {
        'R',
        'Y',
        'B',
        'K',
        'W',
        'O',
        'G',
        'N',
        'V',
        'P',
        'A',
      });
      for (final entry in colorSymSymbols.entries) {
        final file = File(entry.value);
        expect(file.existsSync(), isTrue, reason: entry.value);
        expect(file.readAsStringSync(), contains('<svg'));
      }
    });

    testWidgets('แสดงสัญลักษณ์จาก SVG ทุกตัวและใช้สีเส้นจากธีม', (
      tester,
    ) async {
      await pumpInApp(
        tester,
        Column(
          children: [
            for (final code in colorSymSymbols.keys)
              ColorSymSymbol(code: code, size: 40),
          ],
        ),
      );
      expect(find.byType(SvgPicture), findsNWidgets(colorSymSymbols.length));
      final tokens = tester.element(find.byType(ColorSymSymbol).first).tokens;
      for (final pic in tester.widgetList<SvgPicture>(
        find.byType(SvgPicture),
      )) {
        expect(
          pic.colorFilter,
          ColorFilter.mode(tokens.textPrimary, BlendMode.srcIn),
        );
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('กรอบสัญลักษณ์', () {
    testWidgets('ทุกตัวมีกรอบขนาดตรงตามที่ขอ และรูปอยู่กลางกรอบ', (
      tester,
    ) async {
      await pumpInApp(
        tester,
        Column(
          children: [
            for (final code in colorSymSymbols.keys)
              ColorSymSymbol(code: code, size: 40),
          ],
        ),
      );
      for (final code in colorSymSymbols.keys) {
        final frame = find.byKey(ValueKey('colorSymFrame_$code'));
        final art = find.byKey(ValueKey('colorSym_$code'));
        expect(tester.getSize(frame), const Size(40, 40));
        expect(tester.getCenter(art), tester.getCenter(frame));
        final border =
            (tester.widget<Container>(frame).foregroundDecoration!
                    as BoxDecoration)
                .border!
                .top;
        expect(border.width, greaterThanOrEqualTo(1.5));
        expect(border.color, tester.element(frame).tokens.textPrimary);
      }
    });
  });

  group('ColorNameLabel', () {
    for (final lang in ['en', 'th']) {
      testWidgets('แสดงสัญลักษณ์คู่กับชื่อสีทุกสีอ้างอิง ($lang)', (
        tester,
      ) async {
        await pumpInApp(
          tester,
          Column(
            children: [
              for (final ref in classifier.references)
                ColorNameLabel.reference(ref),
            ],
          ),
          lang: lang,
        );
        final labels = find.byType(ColorNameLabel);
        expect(labels, findsNWidgets(classifier.references.length));
        for (final ref in classifier.references) {
          final label = find.ancestor(
            of: find.text(ref.nameFor(lang)),
            matching: find.byType(ColorNameLabel),
          );
          expect(label, findsOneWidget, reason: ref.id);
          expect(
            find.descendant(of: label, matching: find.byType(ColorSymSymbol)),
            findsOneWidget,
            reason: '${ref.id} ต้องมีสัญลักษณ์คู่กับชื่อ',
          );
          final symbol = tester.widget<ColorSymSymbol>(
            find.descendant(of: label, matching: find.byType(ColorSymSymbol)),
          );
          expect(symbol.code, ref.colorSymCode);
        }
      });
    }

    testWidgets('ความมั่นใจต่ำแสดงว่าใกล้เคียง และยังมีสัญลักษณ์', (
      tester,
    ) async {
      final low = classifier.classify(classifier.references.first.rgb);
      final unusual = img.Image(width: 10, height: 10)
        ..clear(img.ColorRgb8(0x33, 0x33, 0));
      final approx = AnalysisPipeline(classifier)
          .analyze(unusual, 0.5, 0.5)
          .match;
      expect(approx.isApproximate, isTrue);
      await pumpInApp(
        tester,
        Column(
          children: [ColorNameLabel.match(low), ColorNameLabel.match(approx)],
        ),
      );
      expect(find.text('Close to ${approx.reference.nameEn}'), findsOneWidget);
      expect(find.text(low.reference.nameEn), findsOneWidget);
      expect(find.byType(ColorSymSymbol), findsNWidgets(2));
    });
  });

  testWidgets('หน้าผลลัพธ์: ทุกชื่อสีอยู่ใน ColorNameLabel ที่มีสัญลักษณ์', (
    tester,
  ) async {
    final pipeline = AnalysisPipeline(classifier);
    for (final lang in ['en', 'th']) {
      for (final ref in classifier.references) {
        final image = img.Image(width: 10, height: 10)
          ..clear(img.ColorRgb8(ref.rgb.r, ref.rgb.g, ref.rgb.b));
        await pumpInApp(
          tester,
          AnalysisResultPanel(result: pipeline.analyze(image, 0.5, 0.5)),
          lang: lang,
        );
        final names = classifier.references.map((r) => r.nameFor(lang)).toSet();
        final nameTexts = find.byWidgetPredicate(
          (w) => w is Text && names.contains(w.data),
        );
        expect(nameTexts, findsNWidgets(4), reason: 'ชื่อหลัก 1 + ทางเลือก 3');
        for (final e in nameTexts.evaluate()) {
          final label = find.ancestor(
            of: find.byWidget(e.widget),
            matching: find.byType(ColorNameLabel),
          );
          expect(
            label,
            findsOneWidget,
            reason: '${(e.widget as Text).data} ต้องอยู่ใน ColorNameLabel',
          );
          expect(
            find.descendant(of: label, matching: find.byType(ColorSymSymbol)),
            findsOneWidget,
          );
        }
      }
    }
  });

  group('หน้า About', () {
    for (final lang in ['en', 'th']) {
      testWidgets('ระบุแหล่งที่มาของ ColorSym และสถานะ ($lang)', (
        tester,
      ) async {
        usePhoneView(tester);
        final c = await makeContainer(prefs: {'settings.language': lang});
        addTearDown(c.dispose);
        await tester.pumpWidget(buildApp(c));
        await tester.pumpAndSettle();
        c.read(appRouterProvider).push('/about');
        await tester.pumpAndSettle();

        expect(find.byType(AboutPage), findsOneWidget);
        final source = tester
            .widget<Text>(find.byKey(const Key('aboutColorSymSource')))
            .data!;
        expect(source, contains('ColorSym'));
        expect(source, contains('Chris Eastridge'));
        expect(source, contains('Luis Francisco'));
        expect(source, contains('colorsym.com'));
        await tester.dragUntilVisible(
          find.byKey(const Key('aboutColorSymLicense')),
          find.byKey(const Key('aboutList')),
          const Offset(0, -200),
        );
        final license = tester
            .widget<Text>(find.byKey(const Key('aboutColorSymLicense')))
            .data!;
        expect(license, contains('CC BY-SA 4.0'));
        expect(license, contains('© 2026 ColorSym'));
        expect(
          find.descendant(
            of: find.byKey(const Key('aboutSymbolLegend')),
            matching: find.byType(ColorSymSymbol),
          ),
          findsNWidgets(11),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('ไม่ overflow ที่ fontScale 1.6', (tester) async {
      usePhoneView(tester);
      final c = await makeContainer(
        prefs: {'settings.language': 'th', 'settings.fontScale': 1.6},
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/about');
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const Key('aboutList')),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
