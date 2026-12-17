import 'package:drift/drift.dart';

/// สีอ้างอิงสำหรับจำแนกสี (คัดลอกจาก assets/data/color_references.json)
///
/// [key] คือ id แบบข้อความในไฟล์ JSON เช่น `dark_red` (เพิ่มจาก ER Diagram
/// เพื่อจับคู่กับตัวจำแนกสีในหน่วยความจำ)
@DataClassName('ColorReferenceRow')
class ColorReferences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get nameTh => text()();
  TextColumn get nameEn => text()();
  TextColumn get hex => text()();
  RealColumn get l => real()();
  RealColumn get a => real()();
  RealColumn get b => real()();
  TextColumn get coloraddCode => text()();
  TextColumn get family => text()();
}
