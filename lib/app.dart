import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/navigation/app_router.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_providers.dart';
import 'l10n/app_localizations.dart';

class ColorSenseApp extends ConsumerWidget {
  const ColorSenseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final light = ref.watch(colorTokensProvider(Brightness.light));
    final dark = ref.watch(colorTokensProvider(Brightness.dark));
    final fontScale = ref.watch(fontScaleProvider);
    final lightStyle = ref.watch(styleTokensProvider(Brightness.light));
    final darkStyle = ref.watch(styleTokensProvider(Brightness.dark));
    // ลดการเคลื่อนไหวของระบบ: สลับธีมทันที ไม่ค่อย ๆ เปลี่ยนสี
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    final language = ref.watch(settingsProvider.select((s) => s.language));

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(light, fontScale: fontScale, style: lightStyle),
      darkTheme: buildAppTheme(dark, fontScale: fontScale, style: darkStyle),
      themeMode: ref.watch(effectiveThemeModeProvider),
      themeAnimationDuration: reduceMotion
          ? Duration.zero
          : kThemeAnimationDuration,
      locale: language == null ? null : Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
