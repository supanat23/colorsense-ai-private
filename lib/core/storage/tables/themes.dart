import 'package:drift/drift.dart';

/// ธีม UI ของแต่ละ Vision Profile เช่น `protanopia_dark` (สีของ UI เท่านั้น)
class VisionProfileThemes extends Table {
  TextColumn get id => text()();
  TextColumn get profile => text()();
  TextColumn get mode => text()();
  IntColumn get version => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// สีของแต่ละ token ในธีม
class ThemeColorTokens extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get themeId => text().references(
    VisionProfileThemes,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get token => text()();
  TextColumn get hex => text()();
  IntColumn get r => integer()();
  IntColumn get g => integer()();
  IntColumn get b => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {themeId, token},
  ];
}

/// ผลตรวจ contrast ของคู่สีในธีม (คำนวณด้วย contrast.dart)
@DataClassName('ContrastValidationRow')
class ColorContrastValidation extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get themeId => text().references(
    VisionProfileThemes,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get fgToken => text()();
  TextColumn get bgToken => text()();
  RealColumn get ratio => real()();
  RealColumn get requiredRatio => real().named('required')();
  IntColumn get passed => integer()();
  IntColumn get checkedAt => integer()();
}
