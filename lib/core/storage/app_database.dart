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
}

/// ฐานข้อมูลที่เปิดแล้ว (override ใน main และในเทสต์ด้วยฐานข้อมูลในหน่วยความจำ)
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('ต้อง override appDatabaseProvider'),
);
