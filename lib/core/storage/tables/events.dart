import 'package:drift/drift.dart';

import 'users.dart';

/// คำสั่งเสียงที่ได้ยิน (ใช้วัดความแม่นยำของการจับคู่คำสั่ง)
class VoiceCommands extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get transcript => text()();
  TextColumn get matchedCommand => text().nullable()();
  TextColumn get language => text()();
  IntColumn get success => integer()();
  IntColumn get createdAt => integer()();
}

/// ตัวชี้วัดการใช้งานแบบไม่ระบุตัวตน (เก็บเมื่อผู้ใช้เปิดเท่านั้น)
class UsageEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get event => text()();
  TextColumn get feature => text().nullable()();
  IntColumn get value => integer().nullable()();
  IntColumn get createdAt => integer()();
}
