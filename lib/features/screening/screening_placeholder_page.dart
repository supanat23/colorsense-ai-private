import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/settings_store.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../l10n/app_localizations.dart';

/// หน้าชั่วคราวของแบบคัดกรอง (ทำจริงใน Phase 9)
///
/// ระหว่าง onboarding ครั้งแรกมีปุ่มไปต่อที่ Screen 03
class ScreeningPlaceholderPage extends ConsumerWidget {
  const ScreeningPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final onboarding = !ref.watch(settingsProvider.select((s) => s.onboardingDone));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenScreening)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DisclaimerBanner(message: l10n.disclaimerScreening),
          const SizedBox(height: 16),
          Text(l10n.placeholderBody),
          if (onboarding) ...[
            const SizedBox(height: 24),
            AppButton(
              key: const Key('screeningNextButton'),
              label: l10n.onboardingToProfile,
              icon: Icons.arrow_forward,
              expand: true,
              onPressed: () => context.push('/vision-profile'),
            ),
          ],
        ],
      ),
    );
  }
}
