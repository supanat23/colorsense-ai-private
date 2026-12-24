import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/metrics/metrics_consent.dart';
import '../../core/navigation/feature_module.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/navigation/home_bar.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/style_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/widgets/collapsible_menu.dart';
import '../../l10n/app_localizations.dart';

/// กดย้อนซ้ำภายในเวลานี้จึงออกจากแอป
const Duration homeBackWindow = Duration(seconds: 3);

/// หัวข้อบนแถบล่างของหน้าหลัก
enum HomeTab { home, helpers, learn, mine }

/// Screen 04 หน้าหลัก: หน้าแรกมีแค่ปุ่มดูสี ฟีเจอร์อื่นอยู่ในหัวข้อที่แถบล่าง
/// (รายการมาจาก FeatureRegistry)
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
  HomeTab _tab = HomeTab.home;

  void _select(HomeTab tab) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _tab = tab);
  }

  void _onBack() {
    // อยู่ในหัวข้ออื่น: ย้อนมาหน้าแรกก่อน
    if (_tab != HomeTab.home) {
      _select(HomeTab.home);
      return;
    }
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

  String _label(AppLocalizations l10n, HomeTab tab) => switch (tab) {
    HomeTab.home => l10n.screenDashboard,
    HomeTab.helpers => l10n.homeTabHelpers,
    HomeTab.learn => l10n.homeTabLearn,
    HomeTab.mine => l10n.homeTabMine,
  };

  static (IconData, IconData) _icons(HomeTab tab) => switch (tab) {
    HomeTab.home => (Icons.home_outlined, Icons.home),
    HomeTab.helpers => (Icons.handyman_outlined, Icons.handyman),
    HomeTab.learn => (Icons.school_outlined, Icons.school),
    HomeTab.mine => (Icons.person_outline, Icons.person),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final registry = ref.watch(featureRegistryProvider);
    // ตั้งค่าอยู่บนแถบหัว เห็นตลอดทุกหัวข้อ
    final settings = registry.dashboardIn(const {FeatureGroup.settings});

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: MetricsConsentGate(
        child: Scaffold(
          appBar: AppBar(
            // หน้าหลักเท่านั้นที่มีพื้นสีและไอคอนหัวข้อ หน้าอื่นมีลูกศรย้อนกลับ
            automaticallyImplyLeading: false,
            backgroundColor: t.surfaceVariant,
            title: Row(
              key: const Key('homeTitle'),
              children: [
                Icon(_icons(_tab).$2, size: 30, color: t.textPrimary),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    _label(l10n, _tab),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            actions: [
              for (final m in settings)
                TextButton.icon(
                  key: Key('dashboardCard_${m.id}'),
                  style: TextButton.styleFrom(foregroundColor: t.textPrimary),
                  icon: Icon(m.icon),
                  label: Text(m.title(l10n)),
                  onPressed: () => context.push(m.location),
                ),
              const SizedBox(width: 4),
            ],
          ),
          // key ตามหัวข้อ: เปลี่ยนหัวข้อแล้วเริ่มจากบนสุดเสมอ
          body: KeyedSubtree(
            key: ValueKey(_tab),
            child: ListView(
              key: const Key('dashboardList'),
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                DashboardPage.orbSpace,
              ),
              children: _tab == HomeTab.home
                  ? _homeChildren(l10n, registry)
                  : _topicChildren(l10n, registry, _tab),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            key: const Key('homeBar'),
            height: homeBarHeight(context),
            selectedIndex: _tab.index,
            onDestinationSelected: (i) => _select(HomeTab.values[i]),
            destinations: [
              for (final tab in HomeTab.values)
                NavigationDestination(
                  key: Key('homeTab_${tab.name}'),
                  icon: Icon(_icons(tab).$1),
                  selectedIcon: Icon(_icons(tab).$2),
                  label: _label(l10n, tab),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _homeChildren(AppLocalizations l10n, FeatureRegistry registry) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final primary = registry.primaryAction;
    return [
      Text(
        l10n.dashboardGreeting,
        style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      if (primary != null) ...[
        const SizedBox(height: 16),
        _HeroAction(
          title: primary.title(l10n),
          subtitle: primary.subtitle(l10n),
          icon: primary.icon,
          onTap: () => context.push(primary.location),
        ),
      ],
      const SizedBox(height: 12),
      // คู่มือเป็นปุ่มให้กดเอง ไม่เด้งขึ้นมา
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          key: const Key('guideButton'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.help_outline),
          label: Text(l10n.screenGuide),
          onPressed: () => context.push('/guide'),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        key: const Key('homeBarHint'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.touch_app_outlined, color: t.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.homeBarHint,
              style: text.bodyMedium?.copyWith(color: t.textSecondary),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _topicChildren(
    AppLocalizations l10n,
    FeatureRegistry registry,
    HomeTab tab,
  ) {
    final t = context.tokens;
    const helpers = {FeatureGroup.dailyLife};
    const learn = {FeatureGroup.learning, FeatureGroup.assistant};
    final modules = switch (tab) {
      HomeTab.home => const <FeatureModule>[],
      HomeTab.helpers => registry.dashboardIn(helpers),
      HomeTab.learn => registry.dashboardIn(learn),
      // ที่เหลือทั้งหมด: ฟีเจอร์ใหม่หมวดอื่นจึงไม่หายไปจากหน้าหลัก
      HomeTab.mine =>
        registry.dashboardModules
            .where(
              (m) => !{
                ...helpers,
                ...learn,
                FeatureGroup.settings,
              }.contains(m.group),
            )
            .toList(),
    };
    final color = switch (tab) {
      HomeTab.learn => t.accent,
      HomeTab.mine => t.secondary,
      _ => t.primary,
    };
    final profile = visionProfileLabel(l10n, ref.watch(visionProfileProvider));
    final more = registry.collapsedModules;
    return [
      for (final m in modules)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _FeatureCard(
            module: m,
            color: color,
            subtitle: m.location == '/vision-profile'
                ? profile
                : m.subtitle(l10n),
          ),
        ),
      if (tab == HomeTab.mine && more.isNotEmpty)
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
    ];
  }
}

/// ปุ่มใหญ่ของฟีเจอร์หลัก: พื้นสีปุ่ม ไอคอนใหญ่ ชื่อและคำอธิบาย
class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = context.appStyle;
    final text = Theme.of(context).textTheme;
    final gradient = style.buttonGradient;
    final on = gradient == null ? t.buttonText : style.onGradient!;
    final fill = gradient == null ? t.button : t.button.withAlpha(0);
    final subtitle = this.subtitle;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          key: const Key('primaryActionButton'),
          color: fill,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(gradient: gradient),
            child: InkWell(
              onTap: onTap,
              focusColor: on.withValues(alpha: 0.24),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 32,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: on,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 56, color: t.button),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headlineMedium?.copyWith(
                        color: on,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(color: on),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// การ์ดของฟีเจอร์ในหัวข้อ (รวมเป็นปุ่มเดียวสำหรับโปรแกรมอ่านหน้าจอ)
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.module,
    required this.color,
    required this.subtitle,
  });

  final FeatureModule module;

  /// สีประจำหัวข้อ (มีชื่อกำกับ ไม่สื่อด้วยสีอย่างเดียว)
  final Color color;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          key: Key('dashboardCard_${module.id}'),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(module.location),
            focusColor: t.focus.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(module.icon, size: 30, color: t.surface),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title(AppLocalizations.of(context)),
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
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
