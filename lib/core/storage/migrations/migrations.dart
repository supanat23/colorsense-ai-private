import 'package:drift/drift.dart';

import '../app_database.dart';

/// เวอร์ชันปัจจุบันของ schema
///
/// วิธีเพิ่มเวอร์ชัน (เช่น 1 → 2):
/// 1. แก้ตารางใน `tables/` (เพิ่มตารางหรือคอลัมน์ใหม่ อย่าลบของเดิม)
/// 2. เพิ่ม [currentSchemaVersion] เป็น 2 แล้วรัน `dart run build_runner build`
/// 3. เพิ่ม step ใน [_steps] ด้วย key = เวอร์ชันใหม่ เช่น
///    `2: (m, db) async => m.addColumn(db.analysisHistory, db.analysisHistory.note)`
/// 4. เพิ่มเทสต์ที่สร้างฐานข้อมูลเวอร์ชันเก่าแล้ว migrate (ดู test/storage/)
/// 5. ฟีเจอร์ใหม่ที่มีผลวิเคราะห์ให้สร้างตารางรายละเอียดของตัวเองที่อ้าง
///    `analysis_history.id` โดยไม่แก้ตารางเดิม
const int currentSchemaVersion = 1;

typedef MigrationStep = Future<void> Function(Migrator m, AppDatabase db);

/// step ของแต่ละเวอร์ชัน: key คือเวอร์ชันปลายทาง
final Map<int, MigrationStep> _steps = {
  // 2: (m, db) async { ... },
};

/// รัน step ทีละเวอร์ชันจาก [from] ถึง [to]
Future<void> runMigrationSteps(
  Migrator m,
  AppDatabase db,
  int from,
  int to, {
  Map<int, MigrationStep>? steps,
}) async {
  final all = steps ?? _steps;
  for (var v = from + 1; v <= to; v++) {
    final step = all[v];
    if (step == null) {
      throw StateError('ไม่มี migration step สำหรับเวอร์ชัน $v');
    }
    await step(m, db);
  }
}

MigrationStrategy buildMigrationStrategy(AppDatabase db) => MigrationStrategy(
  onCreate: (m) => m.createAll(),
  onUpgrade: (m, from, to) => runMigrationSteps(m, db, from, to),
  beforeOpen: (details) async {
    // บังคับ foreign key เพื่อให้ลบประวัติแล้วรายละเอียดถูกลบตาม
    await db.customStatement('PRAGMA foreign_keys = ON');
  },
);
