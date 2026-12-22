import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/orb/octopus_mascot.dart';
import '../../core/orb/orb_state.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../l10n/app_localizations.dart';

/// Screen 01: ยินดีต้อนรับ เลือกภาษา แล้วเลือกว่าจะทำแบบคัดกรองหรือข้าม
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  /// 0 = เลือกภาษา, 1 = ถามเรื่องแบบคัดกรอง
  int _step = 0;

  Future<void> _next(String currentLanguage) async {
    final settings = ref.read(settingsProvider.notifier);
    // บันทึกภาษาที่เห็นอยู่ให้ชัดเจน แม้ผู้ใช้ไม่ได้กดเลือก
    if (ref.read(settingsProvider).language == null) {
      await settings.setLanguage(currentLanguage);
    }
    setState(() => _step = 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final current = Localizations.localeOf(context).languageCode;

    final List<Widget> body;
    if (_step == 0) {
      body = [
        const SizedBox(height: 24),
        Center(
          child: Semantics(
            image: true,
            label: l10n.appTitle,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: t.surface,
                shape: BoxShape.circle,
                border: Border.all(color: t.accent, width: 4),
              ),
              child: Icon(Icons.palette_outlined, size: 64, color: t.accent),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.appTitle,
          textAlign: TextAlign.center,
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.welcomeTagline,
          textAlign: TextAlign.center,
          style: text.bodyLarge?.copyWith(color: t.textSecondary),
        ),
        const SizedBox(height: 32),
        Text(l10n.welcomeChooseLanguage, style: text.titleMedium),
        const SizedBox(height: 12),
        AppButton(
          key: const Key('languageThaiButton'),
          label: l10n.languageThaiFull,
          large: true,
          expand: true,
          variant: AppButtonVariant.secondary,
          selected: current == 'th',
          onPressed: () =>
              ref.read(settingsProvider.notifier).setLanguage('th'),
        ),
        const SizedBox(height: 12),
        AppButton(
          key: const Key('languageEnglishButton'),
          label: l10n.languageEnglish,
          large: true,
          expand: true,
          variant: AppButtonVariant.secondary,
          selected: current == 'en',
          onPressed: () =>
              ref.read(settingsProvider.notifier).setLanguage('en'),
        ),
        const SizedBox(height: 32),
        AppButton(
          key: const Key('welcomeNextButton'),
          label: l10n.next,
          icon: Icons.arrow_forward,
          expand: true,
          onPressed: () => _next(current),
        ),
      ];
    } else {
      body = [
        const SizedBox(height: 24),
        const Center(
          child: ExcludeSemantics(
            child: OctopusMascot(state: OrbState.idle, size: 144),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.welcomeScreeningTitle,
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Text(l10n.welcomeScreeningBody, style: text.bodyLarge),
        const SizedBox(height: 16),
        DisclaimerBanner(message: l10n.disclaimerScreening),
        const SizedBox(height: 32),
        AppButton(
          key: const Key('doScreeningButton'),
          label: l10n.welcomeDoScreening,
          icon: Icons.play_arrow,
          expand: true,
          onPressed: () => context.push('/screening'),
        ),
        const SizedBox(height: 12),
        AppButton(
          key: const Key('skipScreeningButton'),
          label: l10n.welcomeSkipScreening,
          icon: Icons.skip_next,
          expand: true,
          variant: AppButtonVariant.secondary,
          onPressed: () => context.push('/vision-profile'),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            key: const Key('welcomeBackButton'),
            icon: const Icon(Icons.arrow_back),
            label: Text(l10n.back),
            onPressed: () => setState(() => _step = 0),
          ),
        ),
      ];
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: body),
      ),
    );
  }
}
