import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_providers.dart';
import 'features/dev/theme_preview_page.dart';
import 'l10n/app_localizations.dart';

class ColorSenseApp extends ConsumerWidget {
  const ColorSenseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final light = ref.watch(colorTokensProvider(Brightness.light));
    final dark = ref.watch(colorTokensProvider(Brightness.dark));

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(light),
      darkTheme: buildAppTheme(dark),
      themeMode: toFlutterThemeMode(ref.watch(themeModeProvider)),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomePlaceholderPage(),
    );
  }
}

/// หน้าแรกชั่วคราว จะถูกแทนด้วย Dashboard ใน Phase 2
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.palette_outlined),
              label: Text(l10n.openThemePreview),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ThemePreviewPage(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
