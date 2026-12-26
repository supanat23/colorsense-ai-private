import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/tm_image_input.dart';
import '../../../core/storage/app_settings.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../application/meat_freshness_model.dart';

/// ชื่อโมเดลตามชนิดเนื้อ
String meatKindName(AppLocalizations l10n, MeatModelKind k) => switch (k) {
  MeatModelKind.beef => l10n.meatModelBeef,
  MeatModelKind.chickenPork => l10n.meatModelChickenPork,
};

/// ขั้นของระดับความสดตามโมเดล (เรียงจากสดไปเน่า)
/// - ไก่/หมู: ดิบ (สด) → เริ่มเน่า → เน่า
/// - เนื้อวัว: ดิบ (สด) → เน่า (โมเดลไม่มีขั้นกลาง)
List<MeatClass> meatSteps(MeatModelKind kind) => switch (kind) {
  MeatModelKind.beef => const [MeatClass.fresh, MeatClass.spoiled],
  MeatModelKind.chickenPork => const [
    MeatClass.fresh,
    MeatClass.startingToSpoil,
    MeatClass.spoiled,
  ],
};

/// ชื่อระดับสั้น ๆ (ใช้บนแถบระดับ หัวผล และประวัติ)
String meatLevelName(AppLocalizations l10n, MeatClass c) => switch (c) {
  MeatClass.fresh => l10n.meatLevelFresh,
  MeatClass.startingToSpoil => l10n.meatLevelStartingToSpoil,
  MeatClass.spoiled => l10n.meatLevelSpoiled,
  MeatClass.notFound => l10n.meatLevelUncertain,
};

/// ผลฟันธงได้หรือไม่ (ไม่ใช่ไม่พบเนื้อ และความมั่นใจถึงเกณฑ์)
bool meatDecided(MeatFreshnessResult r) =>
    r.verdict != MeatVerdict.uncertain &&
    r.verdict != MeatVerdict.lowConfidence;

/// ข้อความสั้นของผลหลัก (ฟันธงได้ = ชื่อระดับ ไม่เช่นนั้น = ไม่แน่ใจ)
String meatLevelShort(AppLocalizations l10n, MeatFreshnessResult r) =>
    meatDecided(r) ? meatLevelName(l10n, r.top) : l10n.meatLevelUncertain;

/// ข้อความอ่านออกเสียงของผลระดับ (ไม่รวมคำเตือนความปลอดภัย)
String meatSpokenLevel(
  AppLocalizations l10n,
  String food,
  MeatFreshnessResult r,
) {
  final main = meatDecided(r)
      ? l10n.meatSpokenLevel(
          food,
          meatLevelName(l10n, r.top),
          (r.confidence * 100).round(),
        )
      : l10n.meatSpokenUncertain(food);
  return '$main ${l10n.meatSpokenChecks}';
}

/// ผลหลักของหน้าเนื้อสัตว์: ระดับความสดจากโมเดล AI ในเครื่อง (ทดลอง)
///
/// มีตัวเลือกชนิดเนื้อด้านบน (รันเฉพาะโมเดลที่เลือก) ชื่อระดับตัวใหญ่ ความมั่นใจ
/// และแถบระดับตามโมเดล บอกผลด้วยไอคอน + ข้อความ (ไม่ใช้สีอย่างเดียว)
/// คลาส "ไม่พบเนื้อ" แสดงเป็นไม่แน่ใจ ความมั่นใจต่ำกว่าเกณฑ์ไม่ฟันธง
/// โหลดโมเดลไม่ได้ = "ไม่มีผลประเมินระดับ" (ไม่แสดงระดับปลอม)
class MeatLevelResult extends StatelessWidget {
  const MeatLevelResult({
    super.key,
    required this.kind,
    required this.onKindChanged,
    required this.status,
    required this.result,
  });

  final MeatModelKind kind;
  final ValueChanged<MeatModelKind> onKindChanged;
  final AsyncValue<TmClassifier?> status;

  /// ผลของโมเดลที่เลือกอยู่ ณ จุดปัจจุบัน (null = ยังไม่มีผล)
  final MeatFreshnessResult? result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final unavailable = status.hasValue && status.value == null;
    final r = unavailable || result?.kind != kind ? null : result;
    final threshold = (MeatFreshnessRunner.minConfidence * 100).round();

    final warning = r?.isWarning ?? false;
    final lowConfidence = r?.verdict == MeatVerdict.lowConfidence;
    final decided = r != null && meatDecided(r);
    final percent = decided ? (r.confidence * 100).round() : null;

    final (
      IconData icon,
      String level,
      String? detail,
      String? help,
    ) = switch (r?.verdict) {
      _ when unavailable => (
        Icons.block,
        l10n.meatNoLevel,
        l10n.meatModelUnavailable,
        l10n.meatNoLevelHelp,
      ),
      null => (Icons.hourglass_empty, l10n.meatModelLoading, null, null),
      MeatVerdict.fresh => (
        Icons.info_outline,
        l10n.meatLevelFresh,
        l10n.meatModelFresh,
        l10n.meatModelFreshHelp,
      ),
      MeatVerdict.startingToSpoil => (
        Icons.warning_amber_rounded,
        l10n.meatLevelStartingToSpoil,
        l10n.meatModelStartingToSpoil,
        l10n.meatModelStartingToSpoilHelp,
      ),
      MeatVerdict.spoiled => (
        Icons.report_outlined,
        l10n.meatLevelSpoiled,
        l10n.meatModelSpoiled,
        l10n.meatModelSpoiledHelp,
      ),
      MeatVerdict.uncertain => (
        Icons.question_mark,
        l10n.meatLevelUncertain,
        l10n.meatModelUncertain,
        l10n.meatModelUncertainHelp,
      ),
      MeatVerdict.lowConfidence => (
        Icons.question_mark,
        l10n.meatLevelUncertain,
        l10n.meatModelLowConfidence((r!.confidence * 100).round(), threshold),
        l10n.meatModelLowConfidenceHelp,
      ),
    };
    final levelKey = unavailable
        ? 'meatNoLevel'
        : 'meatLevel_${r?.verdict.name ?? 'none'}';

    final lines = [
      l10n.meatModelTitle,
      meatKindName(l10n, kind),
      if (warning) l10n.meatModelCaution,
      if (lowConfidence) l10n.meatModelLowConfidenceBadge,
      level,
      if (percent != null) l10n.foodConfidence(percent),
      ?detail,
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
                    meatKindName(l10n, k),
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
                      size: 48,
                      color: warning ? t.warning : t.textPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        level,
                        key: Key(levelKey),
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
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
                if (detail != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    detail,
                    key: Key('meatModel_${r?.verdict.name ?? 'none'}'),
                    style: text.bodyLarge,
                  ),
                ],
                if (!unavailable) ...[
                  const SizedBox(height: 12),
                  MeatFreshnessTrack(
                    kind: kind,
                    current: decided ? r.top : null,
                  ),
                ],
                if (help != null) ...[
                  const SizedBox(height: 8),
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

/// แถบระดับความสดตามโมเดลที่เลือก ขั้นปัจจุบันมีขอบหนา พื้นต่าง และตัวหนา
/// (ไม่ใช้สีอย่างเดียว) ไม่แน่ใจ = ไม่มีขั้นใดถูกเลือก
class MeatFreshnessTrack extends StatelessWidget {
  const MeatFreshnessTrack({super.key, required this.kind, this.current});

  final MeatModelKind kind;
  final MeatClass? current;

  static IconData iconOf(MeatClass c) => switch (c) {
    MeatClass.fresh => Icons.info_outline,
    MeatClass.startingToSpoil => Icons.warning_amber_rounded,
    MeatClass.spoiled => Icons.report_outlined,
    MeatClass.notFound => Icons.question_mark,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return ExcludeSemantics(
      child: Column(
        key: Key('meatTrack_${kind.name}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.meatTrackTitle,
            style: text.bodySmall?.copyWith(color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in meatSteps(kind))
                Expanded(
                  child: Container(
                    key: Key('meatStep_${s.name}${s == current ? '_on' : ''}'),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 2,
                    ),
                    decoration: BoxDecoration(
                      color: s == current ? t.surfaceVariant : null,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: s == current ? t.textPrimary : t.border,
                        width: s == current ? 3 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          iconOf(s),
                          size: 20,
                          color: s == current ? t.textPrimary : t.textSecondary,
                        ),
                        Text(
                          meatLevelName(l10n, s),
                          textAlign: TextAlign.center,
                          style: text.bodySmall?.copyWith(
                            fontWeight: s == current
                                ? FontWeight.w800
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ปิดการประเมินด้วย AI ไว้ในตั้งค่า: ไม่มีกฎสีสำหรับเนื้อ จึงไม่มีระดับให้แสดง
class MeatNoLevelOff extends StatelessWidget {
  const MeatNoLevelOff({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Semantics(
      key: const Key('meatNoLevelOff'),
      container: true,
      liveRegion: true,
      label: [
        l10n.meatNoLevel,
        l10n.meatNoLevelOff,
        l10n.meatNoLevelHelp,
      ].join(' '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border.all(color: t.border, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.toggle_off_outlined, size: 48, color: t.textPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.meatNoLevel,
                    key: const Key('meatNoLevel'),
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.meatNoLevelOff, style: text.bodyLarge),
            const SizedBox(height: 6),
            Text(l10n.meatNoLevelHelp, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }
}
