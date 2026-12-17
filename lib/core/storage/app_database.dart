import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'migrations/migrations.dart';
import 'tables/analysis.dart';
import 'tables/color_references.dart';
import 'tables/events.dart';
import 'tables/themes.dart';
import 'tables/users.dart';

part 'app_database.g.dart';

/// ฐานข้อมูล SQLite ในเครื่อง (16 ตารางตาม PLAN หัวข้อ 3.1)
///
/// สร้างโค้ดใหม่หลังแก้ตาราง: `dart run build_runner build`
@DriftDatabase(
  tables: [
    Users,
    UserProfiles,
    AppSettingsTable,
    VisionScreeningResults,
    VisionProfileThemes,
    ThemeColorTokens,
    ColorContrastValidation,
    ColorReferences,
    AnalysisHistory,
    ColorAnalysis,
    FoodAnalysis,
    FashionAnalysis,
    TrafficAnalysis,
    AiProcessingLogs,
    VoiceCommands,
    UsageEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// เปิดไฟล์ฐานข้อมูลของแอปในเครื่อง
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'colorsense'));

  /// เวอร์ชันของ schema ดูวิธีเพิ่มเวอร์ชันใน `migrations/migrations.dart`
  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => buildMigrationStrategy(this);

  /// ลบข้อมูลทุกแถวในทุกตาราง (ใช้กับ "ลบข้อมูลทั้งหมดและเริ่มใหม่")
  ///
  /// ปิด foreign key ชั่วคราวเพื่อไม่ต้องเรียงลำดับตาราง แล้ว VACUUM
  /// เพื่อเขียนไฟล์ฐานข้อมูลใหม่ ข้อมูลเดิมจะไม่ค้างอยู่ในหน้าว่างของไฟล์
  Future<void> wipeAll() async {
    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() async {
        for (final table in allTables) {
          await delete(table).go();
        }
        final seq = await customSelect(
          "SELECT name FROM sqlite_master WHERE name = 'sqlite_sequence'",
        ).get();
        if (seq.isNotEmpty) await customStatement('DELETE FROM sqlite_sequence');
      });
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
    await customStatement('VACUUM');
  }
}

/// ฐานข้อมูลที่เปิดแล้ว (override ใน main และในเทสต์ด้วยฐานข้อมูลในหน่วยความจำ)
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('ต้อง override appDatabaseProvider'),
);
