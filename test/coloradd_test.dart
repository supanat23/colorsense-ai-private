import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/accessibility/coloradd_symbol.dart';
import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/features/settings/about_page.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/analysis_result_panel.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final allCodes = classifier.references.map((r) => r.colorAddCode).toSet();

  setUp(resetColorAddWarnings);

  group('ColorAddSymbol', () {
    testWidgets(
      'code ที่ยังไม่มีในคู่มือ: คืนช่องว่างขนาดเท่าเดิม ไม่เดารูป และเตือนครั้งเดียว',
      (tester) async {
        final logs = <String?>[];
        final original = debugPrint;
        debugPrint = (message, {wrapWidth}) => logs.add(message);
        addTearDown(() => debugPrint = original);

        await pumpInApp(
          tester,
          const Column(
            children: [
              ColorAddSymbol(code: 'not_in_guide', size: 30),
              ColorAddSymbol(code: 'not_in_guide', size: 30),
            ],
          ),
        );
        final missing = find.byKey(
          const ValueKey('colorAddMissing_not_in_guide'),
        );
        expect(missing, findsNWidgets(2));
        expect(tester.getSize(missing.first), const Size(30, 30));
        expect(
          find.byType(CustomPaint).evaluate().where((e) {
            final key = e.widget.key;
            return key is ValueKey && '${key.value}'.startsWith('colorAdd_');
          }),
          isEmpty,
        );
        expect(warnedColorAddCodes, {'not_in_guide'});
        expect(logs.where((m) => m!.contains('not_in_guide')), hasLength(1));
      },
    );

    test('รายงาน code ที่ยังขาดรูปสัญลักษณ์', () {
      final missing = missingColorAddCodes(allCodes);
      for (final code in allCodes) {
        expect(hasColorAddSymbol(code) || missing.contains(code), isTrue);
      }
      // ignore: avoid_print
      print(
        'ColorADD code ที่ยังขาดรูป (${missing.length}): ${missing.join(', ')}',
      );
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
            find.descendant(of: label, matching: find.byType(ColorAddSymbol)),
            findsOneWidget,
            reason: '${ref.id} ต้องมีสัญลักษณ์คู่กับชื่อ',
          );
          final symbol = tester.widget<ColorAddSymbol>(
            find.descendant(of: label, matching: find.byType(ColorAddSymbol)),
          );
          expect(symbol.code, ref.colorAddCode);
        }
      });
    }

    testWidgets('ความมั่นใจต่ำแสดงว่าใกล้เคียง และยังมีสัญลักษณ์', (
      tester,
    ) async {
      final low = classifier.classify(classifier.references.first.rgb);
      final magenta = img.Image(width: 10, height: 10)
        ..clear(img.ColorRgb8(255, 0, 255));
      final approx = AnalysisPipeline(classifier)
          .analyze(magenta, 0.5, 0.5)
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
      expect(find.byType(ColorAddSymbol), findsNWidgets(2));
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
            find.descendant(of: label, matching: find.byType(ColorAddSymbol)),
            findsOneWidget,
          );
        }
      }
    }
  });

  group('หน้า About', () {
    for (final lang in ['en', 'th']) {
      testWidgets('ระบุแหล่งที่มาของ ColorADD และสถานะ ($lang)', (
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
            .widget<Text>(find.byKey(const Key('aboutColorAddSource')))
            .data!;
        expect(source, contains('ColorADD'));
        expect(source, contains('Miguel Neiva'));
        expect(source, contains('coloradd.net'));
        final l10n = lookupAppLocalizations(Locale(lang));
        expect(find.text(l10n.aboutColorAddPending), findsOneWidget);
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
