import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// คำอธิบายสั้นของแต่ละโปรไฟล์
String visionProfileDescription(AppLocalizations l10n, VisionProfile p) =>
    switch (p) {
      VisionProfile.normal => l10n.profileNormalDesc,
      VisionProfile.protanopia => l10n.profileProtanopiaDesc,
      VisionProfile.deuteranopia => l10n.profileDeuteranopiaDesc,
      VisionProfile.tritanopia => l10n.profileTritanopiaDesc,
      VisionProfile.monochromacy => l10n.profileMonochromacyDesc,
    };

/// Screen 03: เลือกชุดสีที่ดูสบายตา
///
/// รายการเดียวให้เลือก และตัวอย่างสีของชุดที่เลือกอยู่ชุดเดียว
class VisionProfilePage extends ConsumerWidget {
  const VisionProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final selected = ref.watch(visionProfileProvider);
    final onboarding = !ref.watch(
      settingsProvider.select((s) => s.onboardingDone),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenVisionProfile)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 128),
          children: [
            Text(l10n.visionProfileIntro, style: text.bodyLarge),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final p in VisionProfile.values) ...[
                    if (p != VisionProfile.values.first)
                      Divider(height: 1, color: t.border),
                    _ProfileRow(
                      key: Key('profileCard_${p.name}'),
                      profile: p,
                      selected: p == selected,
                      onTap: () =>
                          ref.read(visionProfileProvider.notifier).select(p),
                    ),
                  ],
                ],
              ),
            ),
            SectionHeader(l10n.profileSampleTitle),
            _SwatchStrip(sample: t),
            const SizedBox(height: 16),
            if (onboarding)
              AppButton(
                key: const Key('finishOnboardingButton'),
                label: l10n.onboardingFinish,
                icon: Icons.check,
                large: true,
                expand: true,
                onPressed: () async {
                  await ref
                      .read(settingsProvider.notifier)
                      .setOnboardingDone(true);
                  if (context.mounted) context.go('/');
                },
              )
            else
              AppButton(
                key: const Key('tryScreeningButton'),
                label: l10n.profileTryGame,
                icon: Icons.pin_outlined,
                expand: true,
                variant: AppButtonVariant.secondary,
                onPressed: () => context.push('/screening'),
              ),
          ],
        ),
      ),
    );
  }
}

/// แถวตัวเลือก: วงกลมเลือก + ชื่อแบบเข้าใจง่าย + ตัวอย่างอาการสั้น ๆ
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    super.key,
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final VisionProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? t.primary : t.textSecondary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visionProfileLabel(l10n, profile),
                        style: text.titleMedium?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        visionProfileDescription(l10n, profile),
                        style: text.bodyMedium?.copyWith(
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
