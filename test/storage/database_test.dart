import 'dart:io';

import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/core/storage/database_seeder.dart';
import 'package:colorsense_ai/core/storage/migrations/migrations.dart';
import 'package:colorsense_ai/core/theme/contrast.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../helpers.dart';

AnalysisResult analyzeHex(int r, int g, int b) {
  final image = img.Image(width: 20, height: 20)..clear(img.ColorRgb8(r, g, b));
  return AnalysisPipeline(loadTestClassifier()).analyze(image, 0.5, 0.5);
}

Uint8List pngBytes() => img.encodePng(img.Image(width: 4, height: 4));

/// ฐานข้อมูลที่เพิ่ม schema เป็นเวอร์ชัน 2 ด้วย step ทดสอบ
class _V2Database extends AppDatabase {
  _V2Database(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) => runMigrationSteps(
      m,
      this,
      from,
      to,
      steps: {
        2: (m, db) => db.customStatement('CREATE TABLE extra_v2 (id INTEGER)'),
      },
    ),
  );
}

void main() {
  group('seed ตอนเปิดแอปครั้งแรก', () {
    test(
      'สร้างผู้ใช้ 1 คน ธีม 10 ชุด token สี ผล contrast และสีอ้างอิง',
      () async {
        final db = await makeTestDatabase();
        final users = await db.select(db.users).get();
        expect(users, hasLength(1));
        expect(
          users.single.id,
          matches(
            RegExp(
              r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
            ),
          ),
          reason: 'UUID v4 ในเครื่อง ไม่มีข้อมูลส่วนตัว',
        );

        final themes = loadTestThemes();
        expect(await db.select(db.visionProfileThemes).get(), hasLength(10));
        final tokens = await db.select(db.themeColorTokens).get();
        expect(tokens, hasLength(10 * 16));
        final redOfNormalLight = tokens.firstWhere(
          (t) => t.themeId == 'normal_light' && t.token == 'textPrimary',
        );
        expect(
          redOfNormalLight.hex,
          themes.byId('normal_light').toHexMap()['textPrimary'],
        );

        final checks = await db.select(db.colorContrastValidation).get();
        expect(checks, hasLength(10 * contrastChecks.length));
        for (final c in checks) {
          final hexes = themes.byId(c.themeId).toHexMap();
          expect(
            c.ratio,
            closeTo(contrastRatio(hexes[c.fgToken]!, hexes[c.bgToken]!), 1e-9),
          );
          expect(
            c.passed,
            1,
            reason: '${c.themeId} ${c.fgToken}/${c.bgToken} ${c.ratio}',
          );
        }

        final refs = await db.select(db.colorReferences).get();
        expect(refs, hasLength(loadTestClassifier().references.length));
        final red = refs.firstWhere((r) => r.key == 'red');
        expect(red.nameTh, 'แดง');
        expect(red.l, greaterThan(0));
      },
    );

    test('เรียกซ้ำไม่เพิ่มข้อมูลซ้ำ และผู้ใช้คนเดิม', () async {
      final db = await makeTestDatabase();
      final before = await localUserId(db);
      await seedDatabase(
        db,
        themes: loadTestThemes(),
        classifier: loadTestClassifier(),
      );
      expect(await db.select(db.users).get(), hasLength(1));
      expect(await localUserId(db), before);
      expect(await db.select(db.themeColorTokens).get(), hasLength(160));
    });
  });

  group('migration', () {
    test('schemaVersion = 1 และเปิด foreign key', () async {
      final db = await makeTestDatabase();
      expect(db.schemaVersion, 1);
      expect(currentSchemaVersion, 1);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 1);
      final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fk.data.values.single, 1);
      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      expect(tables.map((r) => r.data['name']).toSet(), {
        'users',
        'user_profiles',
        'app_settings',
        'vision_screening_results',
        'vision_profile_themes',
        'theme_color_tokens',
        'color_contrast_validation',
        'color_references',
        'analysis_history',
        'color_analysis',
        'food_analysis',
        'fashion_analysis',
        'traffic_analysis',
        'ai_processing_logs',
        'voice_commands',
        'usage_events',
      });
    });

    test('อัปเกรดไฟล์เวอร์ชัน 1 เป็น 2 แล้วข้อมูลเดิมยังอยู่', () async {
      final dir = Directory.systemTemp.createTempSync('colorsense_mig_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/db.sqlite');
      final images = makeTestImageStore();

      final v1 = AppDatabase(NativeDatabase(file));
      await seedDatabase(
        v1,
        themes: loadTestThemes(),
        classifier: loadTestClassifier(),
      );
      final repo = AnalysisHistoryRepository(v1, images);
      for (final c in [(255, 0, 0), (0, 0, 255), (0, 160, 60)]) {
        await repo.saveColorAnalysis(
          analyzeHex(c.$1, c.$2, c.$3),
          saveImage: false,
        );
      }
      await v1.close();

      final v2 = _V2Database(NativeDatabase(file));
      addTearDown(v2.close);
      final version = await v2.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 2);
      await v2.customSelect('SELECT * FROM extra_v2').get();
      expect(
        await AnalysisHistoryRepository(v2, images).search(),
        hasLength(3),
      );
    });

    test('ไม่มี step ของเวอร์ชันใดต้องแจ้ง error', () async {
      final db = await makeTestDatabase(seed: false);
      final calls = <int>[];
      await runMigrationSteps(
        _FakeMigrator(),
        db,
        1,
        3,
        steps: {
          2: (m, db) async => calls.add(2),
          3: (m, db) async => calls.add(3),
        },
      );
      expect(calls, [2, 3]);
      expect(
        () => runMigrationSteps(
          _FakeMigrator(),
          db,
          1,
          3,
          steps: {2: (m, db) async {}},
        ),
        throwsStateError,
      );
    });
  });

  group('AnalysisHistoryRepository', () {
    late AppDatabase db;
    late HistoryImageStore images;
    late AnalysisHistoryRepository repo;

    setUp(() async {
      db = await makeTestDatabase();
      images = makeTestImageStore();
      repo = AnalysisHistoryRepository(db, images);
    });

    test(
      'บันทึกค่าสีจริง รายละเอียด และ log เวลา ไม่บันทึกภาพถ้าไม่เลือก',
      () async {
        final result = analyzeHex(0x33, 0x66, 0xCC);
        final id = await repo.saveColorAnalysis(
          result,
          saveImage: false,
          imageBytes: pngBytes(),
        );
        final entry = (await repo.search()).single;
        expect(entry.id, id);
        expect(entry.imagePath, isNull);
        expect(entry.feature, 'smart_analysis');
        expect(entry.summaryTh, result.match.reference.nameTh);
        expect(entry.color!.hex, '#3366CC');
        expect(
          (entry.color!.r, entry.color!.g, entry.color!.b),
          (0x33, 0x66, 0xCC),
        );
        expect(entry.color!.referenceKey, result.match.reference.id);
        // เวลาประมวลผลบันทึกโดย MetricsService ตอนวิเคราะห์ (เมื่อเปิดสถิติ) ไม่ใช่ตอนบันทึก
        expect(await db.select(db.aiProcessingLogs).get(), isEmpty);
        final dir = Directory((await images.save(pngBytes()))).parent;
        expect(
          dir.listSync(),
          hasLength(1),
          reason: 'มีแค่ไฟล์ที่เพิ่งสร้างในเทสต์นี้',
        );
      },
    );

    test('บันทึกภาพเฉพาะเมื่อเลือก และไฟล์ตรงกับต้นฉบับ', () async {
      final bytes = pngBytes();
      await repo.saveColorAnalysis(
        analyzeHex(255, 0, 0),
        saveImage: true,
        imageBytes: bytes,
      );
      final entry = (await repo.search()).single;
      expect(entry.imagePath, endsWith('.png'));
      expect(File(entry.imagePath!).readAsBytesSync(), bytes);
    });

    test(
      'ค้นหา "แดง" เจอเฉพาะรายการสีแดง ค้นภาษาอังกฤษได้ และเรียงล่าสุดก่อน',
      () async {
        final t0 = DateTime(2026, 12, 1);
        await repo.saveColorAnalysis(
          analyzeHex(255, 0, 0),
          saveImage: false,
          at: t0,
        );
        await repo.saveColorAnalysis(
          analyzeHex(0x1E, 0x40, 0xC8),
          saveImage: false,
          at: t0.add(const Duration(hours: 1)),
        );
        await repo.saveColorAnalysis(
          analyzeHex(0x8B, 0x1A, 0x1A),
          saveImage: false,
          at: t0.add(const Duration(hours: 2)),
        );

        final all = await repo.search();
        expect(all.map((e) => e.summaryEn), ['Dark red', 'Blue', 'Red']);

        final red = await repo.search(query: 'แดง');
        expect(red.map((e) => e.summaryTh), ['แดงเข้ม', 'แดง']);
        expect((await repo.search(query: 'RED')).map((e) => e.summaryEn), [
          'Dark red',
          'Red',
        ]);
        expect(await repo.search(query: 'ม่วง'), isEmpty);
        expect(
          await repo.search(query: '%'),
          isEmpty,
          reason: 'อักขระพิเศษของ LIKE ต้องไม่ใช้เป็น wildcard',
        );
      },
    );

    test('ค้นด้วยประเภทฟีเจอร์ และกรองฟีเจอร์', () async {
      await repo.saveColorAnalysis(analyzeHex(255, 0, 0), saveImage: false);
      expect(
        await repo.search(query: 'วิเคราะห์', features: {'smart_analysis'}),
        hasLength(1),
      );
      expect(await repo.search(feature: 'smart_analysis'), hasLength(1));
      expect(await repo.search(feature: 'food'), isEmpty);
    });

    test('ลบรายการเดียว: ลบรายละเอียดและไฟล์ภาพด้วย', () async {
      await repo.saveColorAnalysis(
        analyzeHex(255, 0, 0),
        saveImage: true,
        imageBytes: pngBytes(),
      );
      await repo.saveColorAnalysis(
        analyzeHex(0, 0, 255),
        saveImage: true,
        imageBytes: pngBytes(),
      );
      final entries = await repo.search();
      final target = entries.first;
      await repo.delete(target.id);

      expect(File(target.imagePath!).existsSync(), isFalse);
      expect(File(entries.last.imagePath!).existsSync(), isTrue);
      expect(await repo.search(), hasLength(1));
      expect(await db.select(db.colorAnalysis).get(), hasLength(1));
      final logs = await db.select(db.aiProcessingLogs).get();
      expect(logs.where((l) => l.historyId == target.id), isEmpty);
    });

    test('ลบทั้งหมด: ไม่เหลือรายการและไฟล์ภาพ', () async {
      for (var i = 0; i < 3; i++) {
        await repo.saveColorAnalysis(
          analyzeHex(255, 0, 0),
          saveImage: true,
          imageBytes: pngBytes(),
        );
      }
      final paths = (await repo.search()).map((e) => e.imagePath!).toList();
      await repo.deleteAll();
      expect(await repo.search(), isEmpty);
      expect(await db.select(db.colorAnalysis).get(), isEmpty);
      for (final p in paths) {
        expect(File(p).existsSync(), isFalse);
      }
    });

    test('watch ส่งรายการใหม่เมื่อบันทึกหรือลบ', () async {
      final stream = repo.watch();
      final emitted = <int>[];
      final sub = stream.listen((l) => emitted.add(l.length));
      addTearDown(sub.cancel);
      await pumpEventQueue();
      final id = await repo.saveColorAnalysis(
        analyzeHex(255, 0, 0),
        saveImage: false,
      );
      await pumpEventQueue();
      await repo.delete(id);
      await pumpEventQueue();
      expect(emitted, [0, 1, 0]);
    });
  });
}

class _FakeMigrator implements Migrator {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
