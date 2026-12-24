import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/metrics/metrics_consent.dart';
import '../../core/navigation/feature_module.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/style_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile_l10n.dart';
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
    const learn = {FeatureGroup.learning, FeatureGroup.assistant};
    // ตั้งค่าอยู่บนแถบหัว เห็นตลอดไม่ต้องเลื่อนหา
    final settings = registry.dashboardIn(const {FeatureGroup.settings});
    final groups = [
      (l10n.dashboardGroupDaily, t.primary, registry.dashboardIn(daily)),
      (l10n.dashboardGroupMine, t.secondary, registry.dashboardIn(mine)),
      (l10n.dashboardGroupLearn, t.accent, registry.dashboardIn(learn)),
      // ที่เหลือทั้งหมด: ฟีเจอร์ใหม่หมวดอื่นจึงไม่หายไปจากหน้าหลัก
      (
        l10n.dashboardGroupApp,
        t.primary,
        registry.dashboardModules
            .where(
              (m) =>
                  ![...daily, ...mine, ...learn].contains(m.group) &&
                  !settings.contains(m),
            )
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
          body: ListView(
            key: const Key('dashboardList'),
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              DashboardPage.orbSpace,
            ),
            children: [
              // คู่มือเป็นปุ่มให้กดเอง ไม่เด้งขึ้นมา ตัวอักษรใหญ่จะตกลงบรรทัดถัดไป
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.dashboardGreeting,
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('guideButton'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.help_outline),
                    label: Text(l10n.screenGuide),
                    onPressed: () => context.push('/guide'),
                  ),
                ],
              ),
              if (primary != null) ...[
                const SizedBox(height: 8),
                _HeroAction(
                  title: primary.title(l10n),
                  subtitle: primary.subtitle(l10n),
                  icon: primary.icon,
                  onTap: () => context.push(primary.location),
                ),
              ],
              for (final (title, color, modules) in groups)
                if (modules.isNotEmpty) ...[
                  SectionHeader(
                    title,
                    padding: const EdgeInsets.only(top: 18, bottom: 8),
                  ),
                  _FeatureGrid(
                    color: color,
                    items: [
                      for (final m in modules)
                        _Feature(
                          module: m,
                          title: m.title(l10n),
                          subtitle: m.subtitle(l10n),
                          status: m.location == '/vision-profile'
                              ? profile
                              : null,
                        ),
                    ],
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
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: on,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 34, color: t.button),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: text.headlineSmall?.copyWith(
                              color: on,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              style: text.bodyMedium?.copyWith(color: on),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward, color: on),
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

/// ข้อมูลของฟีเจอร์หนึ่งช่อง ([status] = ค่าที่ใช้อยู่ตอนนี้ แสดงเสมอ)
class _Feature {
  const _Feature({
    required this.module,
    required this.title,
    this.subtitle,
    this.status,
  });

  final FeatureModule module;
  final String title;
  final String? subtitle;
  final String? status;
}

/// ฟีเจอร์ในหมวด แถวละ 3 ช่อง ตัวอักษรใหญ่จะเปลี่ยนเป็นรายการแถวเดียว
class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.color, required this.items});

  final Color color;
  final List<_Feature> items;

  static const int _columns = 3;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final titleSize = MediaQuery.textScalerOf(context)
        .scale(Theme.of(context).textTheme.titleSmall?.fontSize ?? 14);
    if (titleSize > 17) {
      return Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final f in items) ...[
              if (f != items.first)
                Divider(height: 1, indent: 76, color: t.border),
              _FeatureRow(feature: f, color: color),
            ],
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < items.length; i += _columns) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var k = i; k < i + _columns; k++) ...[
                  if (k > i) const SizedBox(width: 10),
                  Expanded(
                    child: k < items.length
                        ? _FeatureTile(feature: items[k], color: color)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// วงกลมไอคอนสีประจำหมวด (หมวดมีชื่อกำกับ ไม่สื่อด้วยสีอย่างเดียว)
class _IconDisk extends StatelessWidget {
  const _IconDisk({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Icon(icon, size: 26, color: context.tokens.surface),
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.feature, required this.color});

  final _Feature feature;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final status = feature.status;
    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: feature.subtitle,
        child: Card(
          key: Key('dashboardCard_${feature.module.id}'),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(feature.module.location),
            focusColor: t.focus.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Column(
                children: [
                  _IconDisk(icon: feature.module.icon, color: color),
                  const SizedBox(height: 8),
                  Text(
                    feature.title,
                    textAlign: TextAlign.center,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (status != null)
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: t.textSecondary),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// แถวของฟีเจอร์ในหมวด (รวมเป็นปุ่มเดียวสำหรับโปรแกรมอ่านหน้าจอ)
class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature, required this.color});

  final _Feature feature;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final subtitle = feature.status ?? feature.subtitle;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          key: Key('dashboardCard_${feature.module.id}'),
          onTap: () => context.push(feature.module.location),
          focusColor: t.focus.withValues(alpha: 0.12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  _IconDisk(icon: feature.module.icon, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feature.title,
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
