import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/metrics/metrics_consent.dart';
import '../../core/navigation/feature_module.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/collapsible_menu.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// กดย้อนซ้ำภายในเวลานี้จึงออกจากแอป
const Duration homeBackWindow = Duration(seconds: 3);

/// Screen 04 หน้าหลัก: ปุ่มดูสีปุ่มใหญ่ แล้วฟีเจอร์จัดเป็นหมวด (จาก FeatureRegistry)
///
/// ปุ่มย้อนของมือถือที่หน้านี้ไม่ออกจากแอปทันที ครั้งแรกบอกว่าอยู่หน้าหลักแล้ว
/// กดอีกครั้งจึงออก
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  /// พื้นที่ว่างมุมขวาล่างสำหรับ CS Orb
  static const double orbSpace = 136;

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  DateTime? _lastBack;

  void _onBack() {
    final now = DateTime.now();
    final last = _lastBack;
    final messenger = ScaffoldMessenger.of(context);
    if (last != null && now.difference(last) < homeBackWindow) {
      messenger.hideCurrentSnackBar();
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('homeBackHint'),
          duration: homeBackWindow,
          // เว้นที่ให้ Orb มุมขวาล่าง ไม่บังข้อความ
          padding: const EdgeInsets.fromLTRB(16, 14, 120, 14),
          content: Row(
            children: [
              Icon(Icons.home, color: context.tokens.surface),
              const SizedBox(width: 12),
              Expanded(
                child: Text(AppLocalizations.of(context).dashboardBackAgain),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final registry = ref.watch(featureRegistryProvider);
    final profile = visionProfileLabel(l10n, ref.watch(visionProfileProvider));
    final primary = registry.primaryAction;
    final more = registry.collapsedModules;

    const daily = {FeatureGroup.dailyLife};
    const mine = {FeatureGroup.history, FeatureGroup.vision};
    const learn = {FeatureGroup.learning};
    final groups = [
      (l10n.dashboardGroupDaily, registry.dashboardIn(daily)),
      (l10n.dashboardGroupMine, registry.dashboardIn(mine)),
      (l10n.dashboardGroupLearn, registry.dashboardIn(learn)),
      // ที่เหลือทั้งหมด: ฟีเจอร์ใหม่หมวดอื่นจึงไม่หายไปจากหน้าหลัก
      (
        l10n.dashboardGroupApp,
        registry.dashboardModules
            .where((m) => ![...daily, ...mine, ...learn].contains(m.group))
            .toList(),
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: MetricsConsentGate(
        child: Scaffold(
          appBar: AppBar(
            // หน้าหลักเท่านั้นที่มีรูปบ้านและพื้นสี หน้าอื่นมีลูกศรย้อนกลับ
            automaticallyImplyLeading: false,
            backgroundColor: t.surfaceVariant,
            title: Row(
              key: const Key('homeTitle'),
              children: [
                Icon(Icons.home, size: 30, color: t.textPrimary),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.screenDashboard,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            key: const Key('dashboardList'),
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              DashboardPage.orbSpace,
            ),
            children: [
              Text(l10n.appTitle, style: text.titleSmall),
              Text(
                l10n.dashboardGreeting,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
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
              for (final (title, modules) in groups)
                if (modules.isNotEmpty) ...[
                  SectionHeader(title),
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final m in modules) ...[
                          if (m != modules.first)
                            Divider(height: 1, indent: 60, color: t.border),
                          _FeatureRow(
                            key: Key('dashboardCard_${m.id}'),
                            icon: m.icon,
                            title: m.title(l10n),
                            subtitle: m.location == '/vision-profile'
                                ? profile
                                : m.subtitle(l10n),
                            onTap: () => context.push(m.location),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              if (more.isNotEmpty) ...[
                const SizedBox(height: 16),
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
                        trailing: Icon(
                          Icons.chevron_right,
                          color: t.textSecondary,
                        ),
                        onTap: () => context.push(m.location),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// แถวของฟีเจอร์ในหมวด (รวมเป็นปุ่มเดียวสำหรับโปรแกรมอ่านหน้าจอ)
class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          focusColor: t.focus.withValues(alpha: 0.12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, size: 28, color: t.primary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: text.bodyMedium?.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: t.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
