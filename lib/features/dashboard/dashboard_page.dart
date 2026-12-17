import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_registry.dart';
import '../../core/orb/voice_command_sheet.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/collapsible_menu.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// Screen 04: เมนูทั้งหมดสร้างจาก FeatureRegistry
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  /// พื้นที่ว่างมุมขวาล่างสำหรับ CS Orb (Phase 11)
  static const double orbSpace = 112;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final registry = ref.watch(featureRegistryProvider);
    final profile = ref.watch(visionProfileProvider);
    final primary = registry.primaryAction;
    final more = registry.collapsedModules;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('voiceCommandButton'),
            tooltip: l10n.voiceCommandButton,
            icon: const Icon(Icons.mic_none),
            iconSize: 28,
            onPressed: () => showVoiceCommandSheet(context),
          ),
        ],
      ),
      body: ListView(
        key: const Key('dashboardList'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, orbSpace),
        children: [
          AppCard(
            key: const Key('currentProfileCard'),
            onTap: () => context.push('/vision-profile'),
            child: Row(
              children: [
                Icon(Icons.visibility_outlined, color: t.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.dashboardCurrentProfile(
                      visionProfileLabel(l10n, profile),
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: t.textSecondary),
              ],
            ),
          ),
          if (primary != null) ...[
            const SizedBox(height: 16),
            AppButton(
              key: const Key('primaryActionButton'),
              label: primary.title(l10n),
              icon: primary.icon,
              large: true,
              expand: true,
              onPressed: () => context.push(primary.location),
            ),
          ],
          SectionHeader(l10n.dashboardMainMenu),
          for (final m in registry.dashboardModules) ...[
            AppCardTile(
              key: Key('dashboardCard_${m.id}'),
              icon: m.icon,
              title: m.title(l10n),
              subtitle: m.subtitle(l10n),
              onTap: () => context.push(m.location),
            ),
            const SizedBox(height: 12),
          ],
          if (more.isNotEmpty) ...[
            const SizedBox(height: 8),
            CollapsibleMenu(
              title: l10n.dashboardMoreMenu,
              children: [
                for (final m in more)
                  ListTile(
                    key: Key('moreMenu_${m.id}'),
                    minTileHeight: 48,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(m.icon, color: t.primary),
                    title: Text(m.title(l10n)),
                    trailing: Icon(Icons.chevron_right, color: t.textSecondary),
                    onTap: () => context.push(m.location),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
