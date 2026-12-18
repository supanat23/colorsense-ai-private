import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/ai/offline/color_classifier.dart';
import 'core/metrics/metrics_service.dart';
import 'core/storage/app_database.dart';
import 'core/storage/database_seeder.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/theme_providers.dart';
import 'core/theme/theme_repository.dart';
import 'features/food/application/ripeness_rules.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ใบอนุญาตฟอนต์ (SIL OFL) แสดงในหน้า License ของระบบ
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Noto Sans',
    ], await rootBundle.loadString('assets/fonts/OFL-NotoSans.txt'));
    yield LicenseEntryWithLineBreaks([
      'Noto Sans Thai',
    ], await rootBundle.loadString('assets/fonts/OFL-NotoSansThai.txt'));
  });
  final themes = await ThemeRepository.load(rootBundle);
  final settings = await SettingsStore.create();
  final classifier = await ColorClassifier.load(rootBundle);
  final ripeness = await RipenessRules.load(rootBundle);
  final database = AppDatabase.open();
  await seedDatabase(database, themes: themes, classifier: classifier);

  final container = ProviderContainer(
    overrides: [
      themeRepositoryProvider.overrideWithValue(themes),
      settingsStoreProvider.overrideWithValue(settings),
      colorClassifierProvider.overrideWithValue(classifier),
      ripenessRulesProvider.overrideWithValue(ripeness),
      appDatabaseProvider.overrideWithValue(database),
    ],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ColorSenseApp(),
    ),
  );
  // ตัวชี้วัด (บันทึกเฉพาะเมื่อผู้ใช้อนุญาต)
  final metrics = container.read(metricsServiceProvider);
  await metrics.logEvent(MetricsEvent.appOpen);
  await metrics.recordDeviceOnce();
}
