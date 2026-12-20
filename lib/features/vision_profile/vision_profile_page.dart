import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../l10n/app_localizations.dart';
import '../../core/ui/on_off_switch_tile.dart';

/// คำอธิบายสั้นของแต่ละโปรไฟล์
String visionProfileDescription(AppLocalizations l10n, VisionProfile p) =>
    switch (p) {
      VisionProfile.normal => l10n.profileNormalDesc,
      VisionProfile.protanopia => l10n.profileProtanopiaDesc,
      VisionProfile.deuteranopia => l10n.profileDeuteranopiaDesc,
      VisionProfile.tritanopia => l10n.profileTritanopiaDesc,
      VisionProfile.monochromacy => l10n.profileMonochromacyDesc,
    };

/// Screen 03: เลือก Vision Profile พร้อมตัวอย่างสีทั้ง Light/Dark
class VisionProfilePage extends ConsumerStatefulWidget {
  const VisionProfilePage({super.key});

  @override
  ConsumerState<VisionProfilePage> createState() => _VisionProfilePageState();
}

class _VisionProfilePageState extends ConsumerState<VisionProfilePage> {
  /// ความสว่างของตัวอย่างสี (null = ตามธีมที่ใช้อยู่)
  Brightness? _preview;

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).setOnboardingDone(true);
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final repo = ref.watch(themeRepositoryProvider);
    final selected = ref.watch(visionProfileProvider);
    final onboarding = !ref.watch(
      settingsProvider.select((s) => s.onboardingDone),
    );
    final preview = _preview ?? Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenVisionProfile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.visionProfileIntro, style: text.bodyLarge),
          OnOffSwitchTile(
            switchKey: const Key('previewDarkSwitch'),
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              preview == Brightness.dark ? Icons.dark_mode : Icons.light_mode,
            ),
            title: Text(l10n.visionProfilePreviewDark),
            value: preview == Brightness.dark,
            onChanged: (v) => setState(
              () => _preview = v ? Brightness.dark : Brightness.light,
            ),
          ),
          const SizedBox(height: 8),
          for (final p in VisionProfile.values) ...[
            _ProfileCard(
              key: Key('profileCard_${p.name}'),
              profile: p,
              selected: p == selected,
              sample: repo.tokensFor(p, preview),
              onTap: () => ref.read(visionProfileProvider.notifier).select(p),
            ),
            const SizedBox(height: 12),
          ],
          if (onboarding) ...[
            const SizedBox(height: 12),
            AppButton(
              key: const Key('finishOnboardingButton'),
              label: l10n.onboardingFinish,
              icon: Icons.check,
              large: true,
              expand: true,
              onPressed: _finish,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    super.key,
    required this.profile,
    required this.selected,
    required this.sample,
    required this.onTap,
  });

  final VisionProfile profile;
  final bool selected;

  /// ชุดสีตัวอย่างของโปรไฟล์นี้ (ไม่ใช่ธีมที่ใช้อยู่)
  final ColorTokens sample;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final name = visionProfileLabel(l10n, profile);

    return Semantics(
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? t.primary : t.surface.withValues(alpha: 0),
            width: 3,
          ),
        ),
        child: AppCard(
          onTap: onTap,
          semanticLabel: name,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selected)
                    StatusBadge(kind: StatusKind.success, label: l10n.inUse),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                visionProfileDescription(l10n, profile),
                style: text.bodyMedium?.copyWith(color: t.textSecondary),
              ),
              const SizedBox(height: 12),
              _SwatchStrip(sample: sample),
            ],
          ),
        ),
      ),
    );
  }
}

/// แถบตัวอย่างสีบนพื้นหลังของธีมตัวอย่าง แต่ละสีมีไอคอนต่างรูปทรงกำกับ
class _SwatchStrip extends StatelessWidget {
  const _SwatchStrip({required this.sample});

  final ColorTokens sample;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(String, IconData, Color)>[
      (l10n.swatchPrimary, Icons.circle, sample.primary),
      (l10n.swatchAccent, Icons.star, sample.accent),
      (l10n.statusSuccess, Icons.check_circle, sample.success),
      (l10n.statusWarning, Icons.warning_rounded, sample.warning),
      (l10n.statusError, Icons.disabled_by_default, sample.error),
    ];
    return Container(
      key: const Key('swatchStrip'),
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: sample.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sample.border),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final (label, icon, color) in items)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: sample.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: color, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: sample.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
