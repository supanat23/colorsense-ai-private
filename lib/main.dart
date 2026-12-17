import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/ai/offline/color_classifier.dart';
import 'core/storage/app_database.dart';
import 'core/storage/database_seeder.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/theme_providers.dart';
import 'core/theme/theme_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themes = await ThemeRepository.load(rootBundle);
  final settings = await SettingsStore.create();
  final classifier = await ColorClassifier.load(rootBundle);
  final database = AppDatabase.open();
  await seedDatabase(database, themes: themes, classifier: classifier);

  runApp(
    ProviderScope(
      overrides: [
        themeRepositoryProvider.overrideWithValue(themes),
        settingsStoreProvider.overrideWithValue(settings),
        colorClassifierProvider.overrideWithValue(classifier),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: const ColorSenseApp(),
    ),
  );
}
