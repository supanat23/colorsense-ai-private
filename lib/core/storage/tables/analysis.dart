import 'package:drift/drift.dart';

import 'color_references.dart';
import 'users.dart';

/// ประวัติการวิเคราะห์ทุกฟีเจอร์ (รายละเอียดอยู่ในตารางของแต่ละฟีเจอร์)
@DataClassName('AnalysisHistoryRow')
class AnalysisHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get feature => text()();

  /// null ถ้าผู้ใช้ไม่ได้เลือกบันทึกภาพ
  TextColumn get imagePath => text().nullable()();
  TextColumn get summaryTh => text()();
  TextColumn get summaryEn => text()();
  IntColumn get createdAt => integer()();
}

/// รายละเอียดผลวิเคราะห์สี: ค่าสีจริงจากภาพ ไม่ผ่านธีม
@DataClassName('ColorAnalysisRow')
class ColorAnalysis extends Table {
  IntColumn get historyId =>
      integer().references(AnalysisHistory, #id, onDelete: KeyAction.cascade)();
  IntColumn get r => integer()();
  IntColumn get g => integer()();
  IntColumn get b => integer()();
  TextColumn get hex => text()();
  RealColumn get labL => real()();
  RealColumn get labA => real()();
  RealColumn get labB => real()();
  IntColumn get referenceId =>
      integer().nullable().references(ColorReferences, #id)();
  RealColumn get deltaE => real()();
  RealColumn get confidence => real()();
  TextColumn get source => text()();

  @override
  Set<Column> get primaryKey => {historyId};
}

@DataClassName('FoodAnalysisRow')
class FoodAnalysis extends Table {
  IntColumn get historyId =>
      integer().references(AnalysisHistory, #id, onDelete: KeyAction.cascade)();
  TextColumn get foodType => text()();
  TextColumn get stage => text()();
  RealColumn get confidence => real()();
  TextColumn get explanation => text()();
  TextColumn get source => text()();

  @override
  Set<Column> get primaryKey => {historyId};
}

@DataClassName('FashionAnalysisRow')
class FashionAnalysis extends Table {
  IntColumn get historyId =>
      integer().references(AnalysisHistory, #id, onDelete: KeyAction.cascade)();
  TextColumn get mainHex => text()();
  TextColumn get mainName => text()();
  TextColumn get suggestionsJson => text()();
  TextColumn get harmonyRule => text()();

  @override
  Set<Column> get primaryKey => {historyId};
}

@DataClassName('TrafficAnalysisRow')
class TrafficAnalysis extends Table {
  IntColumn get historyId =>
      integer().references(AnalysisHistory, #id, onDelete: KeyAction.cascade)();

  /// red / yellow / green / unknown
  TextColumn get signal => text()();
  RealColumn get confidence => real()();
  TextColumn get source => text()();

  @override
  Set<Column> get primaryKey => {historyId};
}

/// เวลาประมวลผลของแต่ละการวิเคราะห์ (online/offline)
class AiProcessingLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get historyId => integer().nullable().references(
    AnalysisHistory,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get feature => text()();
  TextColumn get mode => text()();
  IntColumn get durationMs => integer()();
  IntColumn get success => integer()();
  TextColumn get errorCode => text().nullable()();
  IntColumn get createdAt => integer()();
}
