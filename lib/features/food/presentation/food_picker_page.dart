import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/disclaimer_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../application/ripeness_rules.dart';
import 'food_labels.dart';

/// Screen 06 ขั้นแรก: เลือกชนิดอาหาร
class FoodPickerPage extends ConsumerWidget {
  const FoodPickerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final foods = ref.watch(ripenessRulesProvider).foods;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenFood)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DisclaimerBanner(
              key: const Key('foodDisclaimer'),
              message: l10n.disclaimerFood,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(l10n.foodPickTitle, style: text.titleLarge),
            ),
            Text(
              l10n.foodPickHint,
              style: text.bodyMedium?.copyWith(color: t.textSecondary),
            ),
            const SizedBox(height: 12),
            for (final f in foods)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  key: Key('foodType_${f.id}'),
                  minVerticalPadding: 18,
                  leading: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        foodEmoji(f),
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                  title: Text(
                    f.name(l10n.localeName),
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/food/${f.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
