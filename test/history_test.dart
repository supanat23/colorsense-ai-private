import 'dart:io';

import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/accessibility/colorsym_symbol.dart';
import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:colorsense_ai/features/history/presentation/history_page.dart';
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

AnalysisResult analyzeRgb(int r, int g, int b) {
  final image = img.Image(width: 20, height: 20)..clear(img.ColorRgb8(r, g, b));
  return AnalysisPipeline(loadTestClassifier()).analyze(image, 0.5, 0.5);
}

class HistoryHarness {
  HistoryHarness(this.container, this.repo);

  final ProviderContainer container;
  final AnalysisHistoryRepository repo;
}

/// เปิดหน้าประวัติ โดยบันทึกรายการตาม [items] ไว้ก่อน (ภาพบันทึกเมื่อ withPhoto)
Future<HistoryHarness> openHistory(
  WidgetTester tester, {
  List<({int r, int g, int b, bool withPhoto})> items = const [],
  String lang = 'th',
  double fontScale = 1.0,
}) async {
  usePhoneView(tester);
  late AppDatabase db;
  late HistoryImageStore images;
  late AnalysisHistoryRepository repo;
  await tester.runAsync(() async {
    db = await makeTestDatabase();
    images = makeTestImageStore();
    repo = AnalysisHistoryRepository(db, images);
    var t = DateTime(2026, 12, 17, 9);
    for (final it in items) {
      await repo.saveColorAnalysis(
        analyzeRgb(it.r, it.g, it.b),
        saveImage: it.withPhoto,
        imageBytes: img.encodePng(img.Image(width: 4, height: 4)),
        at: t,
      );
      t = t.add(const Duration(minutes: 5));
    }
  });
  final c = await makeContainer(
    prefs: {'settings.language': lang, 'settings.fontScale': fontScale},
    database: db,
    images: images,
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).push('/history');
  // ภาพย่อโหลดจากไฟล์จริง ต้องรอให้อ่านไฟล์เสร็จ (Windows ล็อกไฟล์ที่เปิดอยู่)
  await settle(tester, rounds: 20);
  return HistoryHarness(c, repo);
}

/// ให้ query ของฐานข้อมูลทำงานจริง แล้ววาดหน้าใหม่
Future<void> settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// แตะแล้วรอให้งานฐานข้อมูล/ไฟล์ที่เกิดจากการแตะเสร็จจริง
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await settle(tester);
}

const red = (r: 255, g: 0, b: 0, withPhoto: false);
const blue = (r: 0x1E, g: 0x40, b: 0xC8, withPhoto: false);
const darkRedWithPhoto = (r: 0x8B, g: 0x1A, b: 0x1A, withPhoto: true);

void main() {
  // ชนิดอาหารที่เอาออกจากแอปแล้ว: ประวัติเก่ายังเปิดได้ ลิงก์เก่ากลับหน้าเลือกชนิด
  for (final (id, th, en) in [
    ('papaya', 'มะละกอ', 'Papaya'),
    ('avocado', 'อะโวคาโด', 'Avocado'),
  ]) {
    testWidgets('ประวัติ$thที่บันทึกไว้ก่อนเอาออก ยังเปิดดูได้ไม่พัง', (
      tester,
    ) async {
      usePhoneView(tester);
      late AppDatabase db;
      late HistoryImageStore images;
      await tester.runAsync(() async {
        db = await makeTestDatabase();
        images = makeTestImageStore();
        await AnalysisHistoryRepository(db, images).saveFoodAnalysis(
          analyzeRgb(240, 130, 40),
          foodType: id,
          stage: 'ripe',
          confidence: 0.8,
          explanation: '{}',
          summaryTh: '$th: สุกพอดี',
          summaryEn: '$en: Ripe',
          saveImage: false,
          at: DateTime(2026, 12, 17, 9),
        );
      });
      final c = await makeContainer(
        prefs: {'settings.language': 'th'},
        database: db,
        images: images,
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/history');
      await settle(tester, rounds: 20);
      expect(tester.takeException(), isNull);
      // รายการเดิมยังแสดง (ประวัติแสดงสีที่วัดได้ ไม่ต้องหาชนิดอาหารจากกฎ)
      expect(find.byType(ColorNameLabel), findsOneWidget);
      expect(find.byKey(const Key('historyEmpty')), findsNothing);
    });

    testWidgets('ลิงก์เก่า /food/$id กลับไปหน้าเลือกชนิดอาหาร', (tester) async {
      usePhoneView(tester);
      final c = await makeContainer(prefs: {'settings.language': 'th'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/food/$id');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('foodType_mango')), findsOneWidget);
      expect(find.byKey(Key('foodType_$id')), findsNothing);
    });
  }

  testWidgets('ยังไม่มีประวัติ: แสดงข้อความแนะนำ', (tester) async {
    await openHistory(tester);
    expect(find.byKey(const Key('historyEmpty')), findsOneWidget);
    expect(find.textContaining('ยังไม่มีประวัติ'), findsOneWidget);
  });

  testWidgets('เรียงล่าสุดก่อน แสดง ColorNameLabel วันที่ และภาพย่อ', (
    tester,
  ) async {
    final h = await openHistory(tester, items: [red, blue, darkRedWithPhoto]);
    final labels = tester
        .widgetList<ColorNameLabel>(find.byType(ColorNameLabel))
        .toList();
    expect(labels.map((l) => l.reference.nameTh), [
      'แดงเข้ม',
      'น้ำเงิน',
      'แดง',
    ]);
    for (final l in find.byType(ColorNameLabel).evaluate()) {
      expect(
        find.descendant(
          of: find.byWidget(l.widget),
          matching: find.byType(ColorSymSymbol),
        ),
        findsOneWidget,
      );
    }
    expect(find.textContaining('17/12/2026 09:10'), findsOneWidget);
    final entries = await tester.runAsync(() => h.repo.search());
    final withPhoto = entries!.firstWhere((e) => e.imagePath != null);
    expect(find.byKey(Key('historyThumb_${withPhoto.id}')), findsOneWidget);
    final noPhoto = entries.firstWhere((e) => e.imagePath == null);
    expect(find.byKey(Key('historySwatch_${noPhoto.id}')), findsOneWidget);
  });

  testWidgets('ค้นหา "แดง" เจอเฉพาะรายการสีแดง และกรองตามฟีเจอร์', (
    tester,
  ) async {
    await openHistory(tester, items: [red, blue, darkRedWithPhoto]);
    await tester.enterText(find.byKey(const Key('historySearch')), 'แดง');
    await settle(tester);
    expect(
      tester
          .widgetList<ColorNameLabel>(find.byType(ColorNameLabel))
          .map((l) => l.reference.nameTh),
      ['แดงเข้ม', 'แดง'],
    );

    await tester.enterText(find.byKey(const Key('historySearch')), 'ม่วง');
    await settle(tester);
    expect(find.byType(ColorNameLabel), findsNothing);
    expect(find.text('ไม่พบรายการที่ตรงกับการค้นหา'), findsOneWidget);

    // ค้นด้วยชื่อประเภทฟีเจอร์
    await tester.enterText(find.byKey(const Key('historySearch')), 'วิเคราะห์');
    await settle(tester);
    expect(find.byType(ColorNameLabel), findsNWidgets(3));

    await tester.enterText(find.byKey(const Key('historySearch')), '');
    await tapAndSettle(tester, find.byKey(const Key('filter_food')));
    expect(find.byType(ColorNameLabel), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('filter_smart_analysis')));
    expect(find.byType(ColorNameLabel), findsNWidgets(3));
  });

  testWidgets('ปัดเพื่อลบ: ยกเลิกแล้วยังอยู่ ยืนยันแล้วลบพร้อมไฟล์ภาพ', (
    tester,
  ) async {
    final h = await openHistory(tester, items: [red, darkRedWithPhoto]);
    final target = (await tester.runAsync(() => h.repo.search()))!.first;
    expect(target.imagePath, isNotNull);
    final item = find.byKey(ValueKey('history_${target.id}'));

    await tester.drag(item, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cancelDeleteButton')));
    await tester.pumpAndSettle();
    expect(item, findsOneWidget);

    await tester.drag(item, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byKey(const Key('confirmDeleteButton')));
    expect(item, findsNothing);
    final left = await tester.runAsync(() => h.repo.search());
    expect(left, hasLength(1));
    expect(File(target.imagePath!).existsSync(), isFalse);
  });

  testWidgets('ปุ่มลบของรายการ (ไม่ต้องปัด) ลบได้หลังยืนยัน', (tester) async {
    final h = await openHistory(tester, items: [red, blue]);
    final target = (await tester.runAsync(() => h.repo.search()))!.first;
    await tester.tap(find.byKey(Key('deleteEntry_${target.id}')));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byKey(const Key('confirmDeleteButton')));
    expect(await tester.runAsync(() => h.repo.search()), hasLength(1));
    expect(find.byType(ColorNameLabel), findsOneWidget);
  });

  testWidgets('ลบทั้งหมดหลังยืนยัน: ไม่เหลือรายการและไฟล์ภาพ', (tester) async {
    final h = await openHistory(
      tester,
      items: [red, darkRedWithPhoto, darkRedWithPhoto],
    );
    final paths = (await tester.runAsync(() => h.repo.search()))!
        .map((e) => e.imagePath)
        .whereType<String>()
        .toList();
    expect(paths, hasLength(2));
    await tester.tap(find.byKey(const Key('deleteAllButton')));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byKey(const Key('confirmDeleteButton')));
    expect(await tester.runAsync(() => h.repo.search()), isEmpty);
    for (final p in paths) {
      expect(File(p).existsSync(), isFalse);
    }
    expect(find.byKey(const Key('historyEmpty')), findsOneWidget);
  });

  for (final lang in ['th', 'en']) {
    testWidgets('ไม่ overflow ที่ fontScale 1.6 ($lang)', (tester) async {
      await openHistory(
        tester,
        items: [red, blue, darkRedWithPhoto],
        lang: lang,
        fontScale: 1.6,
      );
      expect(tester.takeException(), isNull);
      expect(formatHistoryDate(DateTime(2026, 1, 2, 3, 4)), '02/01/2026 03:04');
    });
  }
}
