import 'package:drift/drift.dart';

/// ผู้ใช้ในเครื่อง 1 แถว (UUID ที่สร้างในเครื่อง ไม่มีข้อมูลส่วนตัว)
class Users extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// โปรไฟล์การมองเห็นของผู้ใช้ (ไม่มีข้อมูลระบุตัวตน ชื่อไม่บังคับ)
class UserProfiles extends Table {
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get visionProfile => text()();
  TextColumn get displayName => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {userId};
}

/// สำเนาการตั้งค่า (ค่าที่ใช้จริงอยู่ใน Key-Value ตาม PLAN หัวข้อ 3)
@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get language => text().nullable()();
  TextColumn get themeMode => text()();
  TextColumn get visionProfile => text()();
  TextColumn get accent => text()();
  RealColumn get fontScale => real()();
  RealColumn get speechRate => real()();
  TextColumn get aiMode => text()();
  IntColumn get metricsEnabled => integer()();

  @override
  Set<Column> get primaryKey => {userId};
}

/// ผลคัดกรองสายตาเบื้องต้น (ไม่ใช่การวินิจฉัยทางการแพทย์)
class VisionScreeningResults extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  IntColumn get totalPlates => integer()();
  IntColumn get correct => integer()();
  TextColumn get suggestedProfile => text()();
  TextColumn get answersJson => text()();
  IntColumn get createdAt => integer()();
}
