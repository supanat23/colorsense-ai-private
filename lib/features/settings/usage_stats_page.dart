import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/metrics/csv_sharer.dart';
import '../../core/metrics/metrics_service.dart';
import '../../core/metrics/metrics_stats.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';
import '../../core/ui/on_off_switch_tile.dart';
import '../../core/ui/skeleton.dart';

/// ชื่อฟีเจอร์สำหรับแสดงในสถิติ
String metricsFeatureName(
  AppLocalizations l10n,
  FeatureRegistry registry,
  String id,
) {
  if (id == 'traffic_curb') return l10n.statsFeatureCurb;
  final module = registry.byId(id);
  if (module != null) return module.title(l10n);
  // สถิติบางรายการเก็บเป็นชื่อเส้นทาง เช่น analyze
  for (final m in registry.modules) {
    if (m.location == '/$id') return m.title(l10n);
  }
  return id;
}

String metricsModeName(AppLocalizations l10n, String mode) => switch (mode) {
  'offline' => l10n.aiModeOffline,
  'online' => l10n.aiModeOnline,
  'auto' => l10n.aiModeAuto,
  _ => mode,
};

/// Settings > สถิติการใช้งาน
class UsageStatsPage extends ConsumerStatefulWidget {
  const UsageStatsPage({super.key});

  @override
  ConsumerState<UsageStatsPage> createState() => _UsageStatsPageState();
}

class _UsageStatsPageState extends ConsumerState<UsageStatsPage> {
  bool _busy = false;

  Future<void> _export(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final csv = await ref
          .read(metricsRepositoryProvider)
          .csv(ref.read(metricsServiceProvider).device);
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      await ref
          .read(csvSharerProvider)
          .share(
            'colorsense_metrics_$stamp.csv',
            csvBytes(csv),
            subject: l10n.statsExportSubject,
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.statsExportError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear(AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.statsClearTitle),
        content: Text(l10n.statsClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            key: const Key('confirmClearStatsButton'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.statsClear),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(metricsRepositoryProvider).clear();
    ref.invalidate(metricsSummaryProvider);
    messenger.showSnackBar(SnackBar(content: Text(l10n.statsCleared)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final enabled = ref.watch(settingsProvider.select((s) => s.metricsEnabled));
    final summary = ref.watch(metricsSummaryProvider);
    final registry = ref.watch(featureRegistryProvider);
    final device = ref.read(metricsServiceProvider).device;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('usageStatsList'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            OnOffSwitchTile(
              switchKey: const Key('statsMetricsSwitch'),
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                enabled ? Icons.insights_outlined : Icons.block,
                color: t.textPrimary,
              ),
              title: Text(l10n.settingsMetrics),
              subtitle: Text(
                enabled ? l10n.statsOnNotice : l10n.statsOffNotice,
                key: const Key('statsStatus'),
              ),
              value: enabled,
              onChanged: (v) async {
                await ref.read(settingsProvider.notifier).setMetricsEnabled(v);
                if (v) {
                  await ref.read(metricsServiceProvider).recordDeviceOnce();
                }
                if (mounted) setState(() {});
              },
            ),
            ...switch (summary) {
              AsyncData(:final value) => _content(
                l10n,
                text,
                t,
                value,
                registry,
              ),
              AsyncError() => [Text(l10n.statsEmpty)],
              _ => [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    key: const Key('statsLoading'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Row(
                          children: [
                            Icon(Icons.hourglass_empty, color: t.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.statsLoading,
                                style: text.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const SkeletonBlock(lines: 2),
                      const SizedBox(height: 16),
                      const SkeletonBlock(lines: 4),
                    ],
                  ),
                ),
              ],
            },
            SectionHeader(l10n.statsDeviceTitle),
            if (device == null)
              Text(l10n.statsDeviceUnknown, key: const Key('statsDevice'))
            else
              Text(
                [
                  '${device.os} ${device.osVersion} · ${device.model}',
                  if (device.ramGb != null) l10n.statsDeviceRam(device.ramGb!),
                ].join('\n'),
                key: const Key('statsDevice'),
                style: text.bodyLarge,
              ),
            const SizedBox(height: 24),
            AppButton(
              key: const Key('exportCsvButton'),
              label: l10n.statsExport,
              icon: Icons.ios_share,
              expand: true,
              onPressed: _busy ? null : () => _export(l10n),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.statsExportHint,
              style: text.bodySmall?.copyWith(color: t.textSecondary),
            ),
            const SizedBox(height: 16),
            AppButton(
              key: const Key('clearStatsButton'),
              label: l10n.statsClear,
              icon: Icons.delete_sweep_outlined,
              expand: true,
              variant: AppButtonVariant.secondary,
              onPressed: _busy ? null : () => _clear(l10n),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    AppLocalizations l10n,
    TextTheme text,
    ColorTokens t,
    MetricsSummary s,
    FeatureRegistry registry,
  ) {
    if (s.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(l10n.statsEmpty, key: const Key('statsEmpty')),
        ),
      ];
    }
    String ms(double v) => v.toStringAsFixed(v < 10 ? 1 : 0);
    final rate = s.voiceSuccessRate;
    return [
      SectionHeader(l10n.statsTimingTitle),
      if (s.timings.isEmpty) Text(l10n.statsEmpty),
      for (final tm in s.timings)
        ListTile(
          key: Key('timing_${tm.feature}_${tm.mode}'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.timer_outlined),
          title: Text(
            '${metricsFeatureName(l10n, registry, tm.feature)} · ${metricsModeName(l10n, tm.mode)}',
          ),
          subtitle: Text(
            '${l10n.statsTimingRow(tm.count, ms(tm.meanMs), ms(tm.medianMs), tm.maxMs)}\n'
            '${l10n.statsSuccessRow(tm.successCount, tm.count)}',
          ),
        ),
      SectionHeader(l10n.statsFeatureTitle),
      if (s.featureOpens.isEmpty) Text(l10n.statsEmpty),
      for (final e in s.featureOpens.entries)
        ListTile(
          key: Key('opens_${e.key}'),
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(metricsFeatureName(l10n, registry, e.key)),
          trailing: Text(l10n.statsTimes(e.value), style: text.bodyLarge),
        ),
      SectionHeader(l10n.statsVoiceTitle),
      Text(
        rate == null
            ? l10n.statsVoiceNone
            : l10n.statsVoiceRate(
                s.voiceSuccess,
                s.voiceTotal,
                (rate * 100).round(),
              ),
        key: const Key('statsVoice'),
        style: text.bodyLarge,
      ),
      SectionHeader(l10n.statsOtherTitle),
      Text(
        [
          l10n.statsAppOpens(s.appOpens),
          l10n.statsOrbUses(s.orbUses),
          l10n.statsProfileChanges(s.profileChanges),
        ].join('\n'),
        style: text.bodyLarge,
      ),
    ];
  }
}
