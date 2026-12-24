import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/history/data/history_image_store.dart';
import '../../features/smart_analysis/application/last_result.dart';
import '../accessibility/tts_service.dart';
import '../ai/offline/color_classifier.dart';
import '../theme/theme_providers.dart';
import 'app_database.dart';
import 'database_seeder.dart';
import 'secure_store.dart';
import 'settings_store.dart';

/// ลบข้อมูลทั้งหมดของผู้ใช้ให้แอปกลับเป็นเหมือนติดตั้งใหม่
///
/// ลบ: ไฟล์ภาพที่บันทึก, ข้อมูลทุกตารางใน SQLite, secure storage และ key-value
/// แล้ว seed ข้อมูลตั้งต้นใหม่ (ธีม สีอ้างอิง ผล contrast และผู้ใช้ UUID ใหม่)
class DataWipeService {
  DataWipeService(this._ref);

  final Ref _ref;

  Future<void> wipeEverything() async {
    await _ref.read(ttsServiceProvider).stop();
    // ปุ่ม "อ่านสีล่าสุด" ต้องไม่เหลือผลเก่า
    _ref.invalidate(lastAnalysisProvider);
    await _ref.read(historyImageStoreProvider).deleteAll();

    final db = _ref.read(appDatabaseProvider);
    await db.wipeAll();
    await seedDatabase(
      db,
      themes: _ref.read(themeRepositoryProvider),
      classifier: _ref.read(colorClassifierProvider),
    );

    await _ref.read(secureStoreProvider).deleteAll();
    await _ref.read(settingsProvider.notifier).resetToDefaults();
  }
}

final dataWipeServiceProvider = Provider<DataWipeService>(DataWipeService.new);
