import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/theme_providers.dart';
import 'core/theme/theme_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themes = await ThemeRepository.load(rootBundle);
  final settings = await SettingsStore.create();

  runApp(
    ProviderScope(
      overrides: [
        themeRepositoryProvider.overrideWithValue(themes),
        settingsStoreProvider.overrideWithValue(settings),
      ],
      child: const ColorSenseApp(),
    ),
  );
}
