import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/app_settings.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/contrast.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../l10n/app_localizations.dart';

/// หน้าทดสอบชั่วคราวของ Phase 1 ใช้ดูสีทั้ง 10 ธีมบนมือถือจริง
class ThemePreviewPage extends ConsumerWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(visionProfileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.themePreviewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.visionProfileLabel, style: text.titleMedium),
          const SizedBox(height: 8),
          DropdownButton<VisionProfile>(
            key: const Key('profileDropdown'),
            isExpanded: true,
            value: profile,
            items: [
              for (final p in VisionProfile.values)
                DropdownMenuItem(
                  value: p,
                  child: Text(visionProfileLabel(l10n, p)),
                ),
            ],
            onChanged: (p) {
              if (p != null) ref.read(visionProfileProvider.notifier).select(p);
            },
          ),
          SwitchListTile(
            key: const Key('darkSwitch'),
            contentPadding: EdgeInsets.zero,
            secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            title: Text(l10n.darkModeLabel),
            value: isDark,
            onChanged: (v) => ref
                .read(themeModeProvider.notifier)
                .select(v ? AppThemeMode.dark : AppThemeMode.light),
          ),
          Text(l10n.languageLabel, style: text.titleMedium),
          const SizedBox(height: 8),
          const _LanguagePicker(),
          const SizedBox(height: 16),
          Text(l10n.fontScaleLabel, style: text.titleMedium),
          const SizedBox(height: 8),
          const _FontScalePicker(),
          const SizedBox(height: 8),
          // ชั่วคราวจนกว่าหน้าตั้งค่าจะเสร็จ (Phase 10)
          SwitchListTile(
            key: const Key('autoSpeakSwitch'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.record_voice_over_outlined),
            title: Text(l10n.settingsAutoSpeak),
            value: ref.watch(settingsProvider.select((s) => s.autoSpeak)),
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setAutoSpeak(v),
          ),
          Text(l10n.settingsSpeechRate, style: text.titleMedium),
          Slider(
            key: const Key('speechRateSlider'),
            value: ref.watch(settingsProvider.select((s) => s.speechRate)),
            divisions: 10,
            label: ref
                .watch(settingsProvider.select((s) => s.speechRate))
                .toStringAsFixed(1),
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setSpeechRate(v),
          ),
          const SizedBox(height: 16),
          if (profile == VisionProfile.normal) ...[
            Text(l10n.accentLabel, style: text.titleMedium),
            const SizedBox(height: 8),
            _AccentPicker(l10n: l10n),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.sampleCardTitle, style: text.titleLarge),
                  const SizedBox(height: 8),
                  Text(l10n.samplePrimaryText, style: text.bodyLarge),
                  const SizedBox(height: 4),
                  Text(
                    l10n.sampleSecondaryText,
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.sampleLinkText,
                    style: text.bodyLarge?.copyWith(color: t.primary),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton(
                        onPressed: () {},
                        child: Text(l10n.buttonEnabled),
                      ),
                      FilledButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.block),
                        label: Text(l10n.buttonDisabled),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.statusSectionTitle, style: text.titleMedium),
          const SizedBox(height: 8),
          _StatusRow(
            icon: Icons.check_circle,
            label: l10n.statusSuccess,
            color: t.success,
          ),
          _StatusRow(
            icon: Icons.warning_rounded,
            label: l10n.statusWarning,
            color: t.warning,
          ),
          _StatusRow(
            icon: Icons.disabled_by_default,
            label: l10n.statusError,
            color: t.error,
          ),
          const SizedBox(height: 16),
          Text(l10n.tokensSectionTitle, style: text.titleMedium),
          const SizedBox(height: 8),
          for (final e in t.toMap().entries)
            _TokenSwatch(name: e.key, color: e.value),
        ],
      ),
    );
  }
}

class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(settingsProvider.select((s) => s.language));
    final options = <String?, String>{
      null: l10n.languageSystem,
      'th': l10n.languageThai,
      'en': l10n.languageEnglish,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in options.entries)
          ChoiceChip(
            key: Key('language_${e.key ?? 'system'}'),
            label: Text(e.value),
            selected: current == e.key,
            onSelected: (_) =>
                ref.read(settingsProvider.notifier).setLanguage(e.key),
          ),
      ],
    );
  }
}

class _FontScalePicker extends ConsumerWidget {
  const _FontScalePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(fontScaleProvider);
    final labels = [
      l10n.fontScaleNormal,
      l10n.fontScaleLarge,
      l10n.fontScaleExtraLarge,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < fontScaleOptions.length; i++)
          ChoiceChip(
            key: Key('fontScale_${fontScaleOptions[i]}'),
            label: Text(labels[i]),
            selected: current == fontScaleOptions[i],
            onSelected: (_) => ref
                .read(settingsProvider.notifier)
                .setFontScale(fontScaleOptions[i]),
          ),
      ],
    );
  }
}

class _AccentPicker extends ConsumerWidget {
  const _AccentPicker({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = ref.watch(normalAccentProvider);
    String label(NormalAccent a) => switch (a) {
      NormalAccent.blue => l10n.accentBlue,
      NormalAccent.teal => l10n.accentTeal,
      NormalAccent.purple => l10n.accentPurple,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in NormalAccent.values)
          ChoiceChip(
            label: Text(label(a)),
            selected: accent == a,
            onSelected: (_) =>
                ref.read(normalAccentProvider.notifier).select(a),
          ),
      ],
    );
  }
}

/// สถานะต้องมีไอคอนต่างรูปทรงและข้อความเสมอ ไม่ใช้สีอย่างเดียว
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TokenSwatch extends StatelessWidget {
  const _TokenSwatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: t.border),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name)),
          Text(
            colorToHex(color),
            style: TextStyle(color: t.textSecondary, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}
