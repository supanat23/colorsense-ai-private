import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/tm_image_input.dart';
import '../../../core/storage/app_settings.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../application/meat_freshness_model.dart';

/// การ์ด "ประเมินความสดเนื้อสัตว์เบื้องต้น (ทดลอง)" จากโมเดล AI ในเครื่อง
///
/// ผู้ใช้เลือกโมเดล เนื้อวัว หรือ ไก่/หมู (รันเฉพาะโมเดลที่เลือก)
/// บอกผลด้วยไอคอน + ข้อความ (ไม่ใช้สีอย่างเดียว) คลาส "ไม่พบเนื้อ" แสดงเป็นไม่แน่ใจ
/// ความมั่นใจต่ำกว่าเกณฑ์แสดงคำเตือน และมีคำเตือนว่ายืนยันความปลอดภัยของอาหารไม่ได้เสมอ
class MeatModelOpinion extends StatelessWidget {
  const MeatModelOpinion({
    super.key,
    required this.kind,
    required this.onKindChanged,
    required this.status,
    required this.result,
  });

  final MeatModelKind kind;
  final ValueChanged<MeatModelKind> onKindChanged;
  final AsyncValue<TmClassifier?> status;

  /// ผลของโมเดลที่เลือกอยู่ (null = ยังไม่มีผล)
  final MeatFreshnessResult? result;

  static String kindName(AppLocalizations l10n, MeatModelKind k) => switch (k) {
    MeatModelKind.beef => l10n.meatModelBeef,
    MeatModelKind.chickenPork => l10n.meatModelChickenPork,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final unavailable = status.hasValue && status.value == null;
    final r = unavailable || result?.kind != kind ? null : result;
    final threshold = (MeatFreshnessRunner.minConfidence * 100).round();

    final (IconData icon, String message, String? help) = switch (r?.verdict) {
      _ when unavailable => (Icons.block, l10n.meatModelUnavailable, null),
      null => (Icons.hourglass_empty, l10n.meatModelLoading, null),
      MeatVerdict.fresh => (
        Icons.info_outline,
        l10n.meatModelFresh,
        l10n.meatModelFreshHelp,
      ),
      MeatVerdict.startingToSpoil => (
        Icons.warning_amber_rounded,
        l10n.meatModelStartingToSpoil,
        l10n.meatModelStartingToSpoilHelp,
      ),
      MeatVerdict.spoiled => (
        Icons.report_outlined,
        l10n.meatModelSpoiled,
        l10n.meatModelSpoiledHelp,
      ),
      MeatVerdict.uncertain => (
        Icons.question_mark,
        l10n.meatModelUncertain,
        l10n.meatModelUncertainHelp,
      ),
      MeatVerdict.lowConfidence => (
        Icons.question_mark,
        l10n.meatModelLowConfidence((r!.confidence * 100).round(), threshold),
        l10n.meatModelLowConfidenceHelp,
      ),
    };

    final warning = r?.isWarning ?? false;
    final lowConfidence = r?.verdict == MeatVerdict.lowConfidence;
    final decided =
        r != null &&
        r.verdict != MeatVerdict.uncertain &&
        r.verdict != MeatVerdict.lowConfidence;
    final percent = decided ? (r.confidence * 100).round() : null;

    final lines = [
      l10n.meatModelTitle,
      kindName(l10n, kind),
      if (warning) l10n.meatModelCaution,
      if (lowConfidence) l10n.meatModelLowConfidenceBadge,
      message,
      if (percent != null) l10n.foodConfidence(percent),
      ?help,
      l10n.meatModelNote,
    ];

    return Container(
      key: const Key('meatModelOpinion'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
        border: Border.all(
          color: warning ? t.warning : t.border,
          width: warning ? 3 : 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy_outlined, color: t.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.meatModelTitle, style: text.titleSmall),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.meatModelPick,
            style: text.bodyMedium?.copyWith(color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          SegmentedButton<MeatModelKind>(
            key: const Key('meatModelKindSwitch'),
            segments: [
              for (final k in MeatModelKind.values)
                ButtonSegment(
                  value: k,
                  icon: Icon(
                    k == MeatModelKind.beef
                        ? Icons.lunch_dining_outlined
                        : Icons.set_meal_outlined,
                  ),
                  label: Text(
                    kindName(l10n, k),
                    key: Key('meatModelKind_${k.name}'),
                  ),
                ),
            ],
            selected: {kind},
            onSelectionChanged: (s) => onKindChanged(s.single),
          ),
          const SizedBox(height: 12),
          Semantics(
            key: const Key('meatModelResult'),
            container: true,
            liveRegion: true,
            label: lines.join(' '),
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (warning || lowConfidence) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StatusBadge(
                      key: Key(
                        warning ? 'meatModelCaution' : 'meatModelLowConfidence',
                      ),
                      kind: StatusKind.warning,
                      label: warning
                          ? l10n.meatModelCaution
                          : l10n.meatModelLowConfidenceBadge,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Icon(
                      icon,
                      size: 28,
                      color: warning ? t.warning : t.textPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        message,
                        key: Key('meatModel_${r?.verdict.name ?? 'none'}'),
                        style: text.titleMedium?.copyWith(
                          fontWeight: warning ? FontWeight.w800 : null,
                        ),
                      ),
                    ),
                  ],
                ),
                if (percent != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.foodConfidence(percent),
                    key: const Key('meatModelConfidence'),
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                ],
                if (help != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    help,
                    key: const Key('meatModelHelp'),
                    style: text.bodyLarge,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: t.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.meatModelNote,
                        key: const Key('meatModelNote'),
                        style: text.bodySmall?.copyWith(color: t.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
