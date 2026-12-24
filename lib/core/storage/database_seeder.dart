import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../ai/offline/color_classifier.dart';
import '../theme/contrast.dart';
import '../theme/theme_repository.dart';
import 'app_database.dart';

/// เวอร์ชันของชุดสีธีมที่ seed (เพิ่มเมื่อแก้ theme_tokens.json)
const int themeSeedVersion = 1;

/// เติมข้อมูลเริ่มต้นตอนเปิดแอปครั้งแรก (เรียกซ้ำได้ ไม่เพิ่มซ้ำ)
///
/// - users 1 แถว (UUID ในเครื่อง ไม่มีข้อมูลส่วนตัว)
/// - vision_profile_themes + theme_color_tokens จาก theme_tokens.json
/// - color_contrast_validation คำนวณด้วย contrast.dart
/// - color_references จาก color_references.json
Future<void> seedDatabase(
  AppDatabase db, {
  required ThemeRepository themes,
  required ColorClassifier classifier,
  DateTime Function() clock = DateTime.now,
  String Function()? newId,
}) async {
  final now = clock().millisecondsSinceEpoch;
  await db.transaction(() async {
    if (await _isEmpty(db, db.users)) {
      await db
          .into(db.users)
          .insert(
            UsersCompanion.insert(
              id: newId?.call() ?? const Uuid().v4(),
              createdAt: now,
            ),
          );
    }

    if (await _isEmpty(db, db.visionProfileThemes)) {
      for (final id in themes.themeIds) {
        final tokens = themes.byId(id);
        final split = id.lastIndexOf('_');
        await db
            .into(db.visionProfileThemes)
            .insert(
              VisionProfileThemesCompanion.insert(
                id: id,
                profile: id.substring(0, split),
                mode: id.substring(split + 1),
                version: themeSeedVersion,
              ),
            );
        final hexes = tokens.toHexMap();
        await db.batch((b) {
          b.insertAll(db.themeColorTokens, [
            for (final e in hexes.entries)
              () {
                final (r, g, bl) = hexToRgb(e.value);
                return ThemeColorTokensCompanion.insert(
                  themeId: id,
                  token: e.key,
                  hex: e.value,
                  r: r,
                  g: g,
                  b: bl,
                );
              }(),
          ]);
          b.insertAll(db.colorContrastValidation, [
            for (final check in contrastChecks)
              () {
                final ratio = contrastRatio(
                  hexes[check.foreground]!,
                  hexes[check.background]!,
                );
                return ColorContrastValidationCompanion.insert(
                  themeId: id,
                  fgToken: check.foreground,
                  bgToken: check.background,
                  ratio: ratio,
                  requiredRatio: check.minimum,
                  passed: ratio >= check.minimum ? 1 : 0,
                  checkedAt: now,
                );
              }(),
          ]);
        });
      }
    }

    // เติมเฉพาะสีที่ยังไม่มี: เครื่องที่อัปเดตแอปจึงได้สีที่เพิ่มใหม่ด้วย
    final known = {
      for (final row in await db.select(db.colorReferences).get()) row.key,
    };
    final missing = [
      for (final ref in classifier.references)
        if (!known.contains(ref.id)) ref,
    ];
    if (missing.isNotEmpty) {
      await db.batch((b) {
        b.insertAll(db.colorReferences, [
          for (final ref in missing)
            ColorReferencesCompanion.insert(
              key: ref.id,
              nameTh: ref.nameTh,
              nameEn: ref.nameEn,
              hex: ref.hex,
              l: ref.lab.l,
              a: ref.lab.a,
              b: ref.lab.b,
              colorsymCode: ref.colorSymCode,
              family: ref.family,
            ),
        ]);
      });
    }
  });
}

Future<bool> _isEmpty(AppDatabase db, TableInfo<Table, Object?> table) async {
  final count = countAll();
  final row = await (db.selectOnly(table)..addColumns([count])).getSingle();
  return (row.read(count) ?? 0) == 0;
}

/// UUID ของผู้ใช้ในเครื่อง
Future<String> localUserId(AppDatabase db) async =>
    (await db.select(db.users).getSingle()).id;
