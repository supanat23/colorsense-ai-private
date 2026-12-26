import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:colorsense_ai/core/ai/offline/white_reference.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/photo_sample_view.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

double _lin(num v) => math.pow(v / 255, 2.2).toDouble();
int _enc(double v) => (math.pow(v.clamp(0, 1), 1 / 2.2) * 255).round();

/// แสงหลอดไส้ที่กล้องแก้ไม่หมด: แดงเต็ม เขียวลดลง น้ำเงินหายไปมาก
RgbSample warm(RgbSample c) => RgbSample(
  _enc(_lin(c.r) * 0.95),
  _enc(_lin(c.g) * 0.66),
  _enc(_lin(c.b) * 0.32),
);

const paper = RgbSample(231, 231, 231);

void main() {
  final classifier = loadTestClassifier();

  test('แสงส้ม: เทียบกับกระดาษขาวแล้วบอกกลุ่มสีถูกขึ้นชัดเจน', () {
    final white = WhiteReference.tryFrom(warm(paper))!;
    var total = 0, before = 0, after = 0;
    for (final line in File(
      'test/fixtures/color_survey.tsv',
    ).readAsLinesSync()) {
      if (!line.endsWith('holdout')) continue;
      final [hex, code, _] = line.split('\t');
      final v = int.parse(hex.substring(1), radix: 16);
      final shot = warm(RgbSample(v >> 16, (v >> 8) & 0xFF, v & 0xFF));
      total++;
      if (classifier.classify(shot).reference.colorSymCode == code) before++;
      if (classifier.classify(shot, light: white).reference.colorSymCode ==
          code) {
        after++;
      }
    }
    printOnFailure('before $before after $after of $total');
    expect(total, 252);
    expect(before / total, lessThan(0.75));
    expect(after / total, greaterThan(0.88));
  });

  test('ค่าที่วัดได้ไม่เปลี่ยน เปลี่ยนเฉพาะชื่อสี', () {
    final shot = warm(paper);
    final plain = classifier.classify(shot);
    final fixed = classifier.classify(
      shot,
      light: WhiteReference.tryFrom(shot),
    );
    expect(fixed.hex, plain.hex);
    expect(fixed.lab.toList(), plain.lab.toList());
    expect(plain.reference.id, isNot('white'));
    expect(['white', 'light_grey'], contains(fixed.reference.id));
    expect((plain.lightAdjusted, fixed.lightAdjusted), (false, true));
  });

  test('ไม่รับจุดที่มืดหรือสีจัดเป็นตัวเทียบ แต่รับกระดาษในแสงสลัว', () {
    for (final bad in const [
      RgbSample(20, 20, 20),
      RgbSample(211, 47, 47),
      RgbSample(30, 64, 200),
      RgbSample(255, 224, 27),
      RgbSample(46, 158, 68),
    ]) {
      expect(WhiteReference.tryFrom(bad), isNull, reason: '$bad');
    }
    expect(WhiteReference.tryFrom(const RgbSample(120, 110, 95)), isNotNull);
    expect(WhiteReference.tryFrom(warm(paper)), isNotNull);
  });

  for (final lang in ['th', 'en']) {
    testWidgets('หน้าผล ($lang): แตะสีขาว เรียกชื่อใหม่ และเลิกได้', (
      tester,
    ) async {
      // ซ้ายกระดาษ กลางเทาในแสงส้ม ขวาดำ
      final grey = warm(const RgbSample(128, 128, 128));
      final sheet = warm(paper);
      final image = img.Image(width: 90, height: 60);
      for (final p in image) {
        final c = p.x < 30
            ? sheet
            : p.x < 60
            ? grey
            : const RgbSample(10, 10, 10);
        p.setRgb(c.r, c.g, c.b);
      }
      final Uint8List bytes = img.encodePng(image);
      final c = await makeContainer();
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
              home: PhotoSampleView(
                bytes: bytes,
                image: image,
                onRetake: () {},
                onPickAnother: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      String name() =>
          tester.widget<Text>(find.byKey(const Key('colorNameText'))).data!;
      String hex() =>
          tester.widget<Text>(find.byKey(const Key('hexText'))).data!;
      final area = tester.getRect(find.byKey(const Key('photoTapArea')));
      final shown = containRect(area.size, const Size(90, 60));
      Future<void> tapPhoto(double fx) async {
        await tester.tapAt(
          area.topLeft +
              shown.topLeft +
              Offset(shown.width * fx, shown.height * 0.5),
        );
        await tester.pumpAndSettle();
      }

      Future<void> press(String key) async {
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
      }

      final names = {
        for (final r in classifier.references) r.id: r.nameFor(lang),
      };
      final before = name(), measured = hex();
      expect(before, isNot(names['grey']));

      await press('whiteRefStart');
      expect(
        find.byKey(const Key('whiteRefPickText')).hitTestable(),
        findsOneWidget,
      );
      await tapPhoto(0.85); // ดำ: ไม่รับ
      expect(find.byKey(const Key('whiteRefRejected')), findsOneWidget);
      await tapPhoto(0.15); // กระดาษ
      expect(name(), names['grey']);
      expect(hex(), measured);
      expect(find.byKey(const Key('lightAdjustedNote')), findsOneWidget);

      await press('whiteRefClear');
      expect(name(), before);
      expect(find.byKey(const Key('lightAdjustedNote')), findsNothing);

      // ยกเลิกแล้วการแตะกลับเป็นการเลือกจุดวัด
      await press('whiteRefStart');
      await press('whiteRefCancel');
      await tapPhoto(0.85);
      expect(name(), names['black']);
      expect(tester.takeException(), isNull);
    });
  }

  test('pipeline ไม่แก้ไขภาพต้นฉบับเมื่อชดเชยแสง', () {
    final image = img.Image(width: 20, height: 20)
      ..clear(img.ColorRgb8(200, 150, 90));
    final before = image.getBytes().toList();
    final r = AnalysisPipeline(classifier)
        .analyze(image, 0.5, 0.5, light: WhiteReference.tryFrom(warm(paper)));
    expect(r.hex, '#C8965A');
    expect(image.getBytes().toList(), before);
  });
}
