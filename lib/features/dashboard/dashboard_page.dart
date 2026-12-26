import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/color_name_label.dart';
import '../../core/metrics/metrics_consent.dart';
import '../../core/navigation/feature_module.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/navigation/home_bar.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/ui/reveal_page.dart';
import '../../core/widgets/collapsible_menu.dart';
import '../../l10n/app_localizations.dart';
import '../smart_analysis/application/last_result.dart';
import 'camera_hint.dart';
import 'camera_menu.dart';
import 'home_shortcuts.dart';

/// กดย้อนซ้ำภายในเวลานี้จึงออกจากแอป
const Duration homeBackWindow = Duration(seconds: 3);

/// หัวข้อบนแถบล่างของหน้าหลัก
enum HomeTab { home, helpers, learn, mine }

/// Screen 04 หน้าหลัก: หน้าแรกมีสีล่าสุดและปุ่มลัดที่ผู้ใช้เลือกเอง
/// ปุ่มวิเคราะห์สีอยู่กลางแถบล่างเสมอ ฟีเจอร์อื่นอยู่ในหัวข้อของแถบ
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

  /// กำลังเลือกปุ่มลัด: แตะปุ่มลัดแล้วเปลี่ยนแทนการเปิดฟีเจอร์
  bool _editing = false;

  void _select(HomeTab tab) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _tab = tab;
      _editing = false;
    });
  }

  Future<void> _changeShortcut(int slot) async {
    final id = await _showShortcutPicker(context, slot);
    if (id != null && mounted) await setHomeShortcut(ref, slot, id);
  }

  /// ใช้ปุ่มกล้องแล้ว หรือปิดคำแนะนำแล้ว: ไม่แสดงอีก
  void _hintSeen() {
    if (ref.read(settingsProvider).cameraHintSeen) return;
    ref.read(settingsProvider.notifier).setCameraHintSeen();
  }

  /// เปิดหน้ากล้องแบบขยายออกจากปุ่มกลาง
  void _openCamera(String location) {
    _hintSeen();
    context.push(
      location,
      extra: RevealOrigin.at(
        homeCameraCenter(context),
        MediaQuery.sizeOf(context),
      ),
    );
  }

  Future<void> _openCameraMenu() async {
    _hintSeen();
    final choice = await showCameraMenu(context);
    if (choice != null && mounted) _openCamera(choice.location);
  }

  void _onBack() {
    if (_editing) {
      setState(() => _editing = false);
      return;
    }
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
    final primary = registry.primaryAction;
    HomeBarItem item(HomeTab tab) => HomeBarItem(
      key: Key('homeTab_${tab.name}'),
      label: _label(l10n, tab),
      icon: _icons(tab).$1,
      selectedIcon: _icons(tab).$2,
      selected: tab == _tab,
      onTap: () => _select(tab),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: MetricsConsentGate(
        child: Scaffold(
          // เนื้อหาเลื่อนผ่านหลังส่วนที่ปุ่มกลางนูนขึ้นมา
          extendBody: true,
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
          // เว้นความสูงของแถบ: รายการที่เลื่อนมาถึงขอบล่างไม่ไปอยู่หลังแถบ
          body: Padding(
            key: ValueKey(_tab),
            padding: EdgeInsets.only(
              bottom:
                  homeBarHeight(context) + MediaQuery.paddingOf(context).bottom,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: SafeArea(
                    top: false,
                    bottom: false,
                    child: ListView(
                      key: const Key('dashboardList'),
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        DashboardPage.orbSpace,
                      ),
                      children: _tab == HomeTab.home
                          ? _homeChildren(l10n)
                          : _topicChildren(l10n, registry, _tab),
                    ),
                  ),
                ),
                if (_tab == HomeTab.home &&
                    !ref.watch(
                      settingsProvider.select((s) => s.cameraHintSeen),
                    ))
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: homeBarRise + 4,
                    child: CameraHint(onClose: _hintSeen),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: primary == null
              ? null
              : HomeBar(
                  left: [item(HomeTab.home), item(HomeTab.helpers)],
                  center: HomeBarItem(
                    key: const Key('primaryActionButton'),
                    label: primary.title(l10n),
                    icon: primary.icon,
                    onTap: () => _openCamera(primary.location),
                    onLongPress: _openCameraMenu,
                    longPressHint: l10n.cameraMenuHint,
                  ),
                  right: [item(HomeTab.learn), item(HomeTab.mine)],
                ),
        ),
      ),
    );
  }

  List<Widget> _homeChildren(AppLocalizations l10n) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final shortcuts = ref.watch(homeShortcutsProvider);
    return [
      _HeadingRow(
        title: Text(
          l10n.dashboardGreeting,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        // คู่มือเป็นปุ่มให้กดเอง ไม่เด้งขึ้นมา
        action: TextButton.icon(
          key: const Key('guideButton'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.help_outline),
          label: Text(l10n.screenGuide),
          onPressed: () => context.push('/guide'),
        ),
      ),
      const SizedBox(height: 4),
      const _LastColorCard(),
      const SizedBox(height: 12),
      _HeadingRow(
        title: Text(
          _editing ? l10n.homeShortcutsEditing : l10n.homeShortcuts,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        action: TextButton.icon(
          key: const Key('editShortcuts'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: Icon(_editing ? Icons.check : Icons.edit_outlined),
          label: Text(
            _editing ? l10n.homeShortcutsDone : l10n.homeShortcutsEdit,
          ),
          onPressed: () => setState(() => _editing = !_editing),
        ),
      ),
      const SizedBox(height: 4),
      for (final (i, m) in shortcuts.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _FeatureCard(
            key: Key('homeShortcut_$i'),
            module: m,
            color: t.primary,
            compact: true,
            subtitle: _editing ? l10n.homeShortcutsTapToChange : null,
            trailing: _editing ? Icons.swap_horiz : Icons.chevron_right,
            onTap: _editing ? () => _changeShortcut(i) : null,
          ),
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

/// หัวข้อซ้าย ปุ่มขวา ถ้าตัวอักษรใหญ่จนไม่พอดีปุ่มจะลงบรรทัดใหม่
class _HeadingRow extends StatelessWidget {
  const _HeadingRow({required this.title, required this.action});

  final Widget title;
  final Widget action;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [title, action],
  );
}

/// การ์ด "สีล่าสุดที่ดู": ช่องสีจริง ชื่อสีพร้อม ColorSym และปุ่มฟังเสียง
class _LastColorCard extends ConsumerWidget {
  const _LastColorCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final last = ref.watch(lastColorProvider);
    return Card(
      key: const Key('lastColorCard'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (last == null)
              Icon(Icons.palette_outlined, size: 48, color: t.textSecondary)
            else
              // ช่องสีแสดงค่าจริงที่วัดได้ (ข้อยกเว้นของกฎห้าม hardcode สี)
              ExcludeSemantics(
                child: Container(
                  key: const Key('lastColorSwatch'),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Color.fromARGB(
                      255,
                      last.rgb.r,
                      last.rgb.g,
                      last.rgb.b,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.border, width: 1.5),
                  ),
                ),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    last != null && last.fromHistory
                        ? l10n.homeLastColorSaved
                        : l10n.homeLastColor,
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  if (last == null)
                    Text(l10n.homeLastColorEmpty, style: text.bodyLarge)
                  else
                    ColorNameLabel.reference(
                      last.reference,
                      approximate: last.approximate,
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            if (last != null)
              IconButton(
                key: const Key('lastColorSpeak'),
                tooltip: l10n.homeLastColorSpeak,
                iconSize: 30,
                icon: const Icon(Icons.volume_up_outlined),
                onPressed: () => speakLastColor(context, ref, last),
              ),
          ],
        ),
      ),
    );
  }
}

/// แผ่นเลือกฟีเจอร์ให้ปุ่มลัดช่อง [slot] คืน null ถ้าปิดโดยไม่เลือก
Future<String?> _showShortcutPicker(BuildContext context, int slot) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      // อยู่เหนือน้องหมึก ไม่ให้บังรายการ
      useRootNavigator: true,
      builder: (_) => _ShortcutSheet(slot: slot),
    );

class _ShortcutSheet extends ConsumerWidget {
  const _ShortcutSheet({required this.slot});

  final int slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final current = ref.watch(homeShortcutsProvider);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('shortcutSheet'),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.homeShortcutsPick(slot + 1),
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final m in ref.watch(shortcutChoicesProvider))
              ListTile(
                key: Key('shortcutChoice_${m.id}'),
                minTileHeight: 56,
                selected: current[slot].id == m.id,
                leading: Icon(m.icon, color: t.primary),
                title: Text(m.title(l10n)),
                // อยู่ช่องอื่นแล้ว: บอกก่อนว่าจะสลับที่กัน
                subtitle: switch (current.indexWhere((s) => s.id == m.id)) {
                  final i when i >= 0 && i != slot => Text(
                    l10n.homeShortcutsSwap(i + 1),
                  ),
                  _ => null,
                },
                trailing: current[slot].id == m.id
                    ? Icon(Icons.check, color: t.primary)
                    : null,
                onTap: () => Navigator.of(context).pop(m.id),
              ),
          ],
        ),
      ),
    );
  }
}

/// การ์ดของฟีเจอร์ในหัวข้อ (รวมเป็นปุ่มเดียวสำหรับโปรแกรมอ่านหน้าจอ)
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    super.key,
    required this.module,
    required this.color,
    required this.subtitle,
    this.compact = false,
    this.trailing = Icons.chevron_right,
    this.onTap,
  });

  final FeatureModule module;

  /// สีประจำหัวข้อ (มีชื่อกำกับ ไม่สื่อด้วยสีอย่างเดียว)
  final Color color;
  final String? subtitle;

  /// เตี้ยลง สำหรับปุ่มลัดบนหน้าหลัก
  final bool compact;
  final IconData trailing;

  /// null = เปิดหน้าของฟีเจอร์
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          key: compact ? null : Key('dashboardCard_${module.id}'),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap ?? () => context.push(module.location),
            focusColor: t.focus.withValues(alpha: 0.12),
            child: Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Row(
                children: [
                  Container(
                    width: compact ? 48 : 56,
                    height: compact ? 48 : 56,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      module.icon,
                      size: compact ? 26 : 30,
                      color: t.surface,
                    ),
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
                  Icon(trailing, color: t.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
