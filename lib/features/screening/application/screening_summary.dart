import '../../../core/theme/vision_profile_l10n.dart';
import '../../../l10n/app_localizations.dart';
import 'screening_scorer.dart';

/// ข้อความหนึ่งบรรทัดของหน้าสรุป
enum SummaryLineKind {
  score,
  outcome,
  suggestion,
  seeDoctor,
  disclaimer,
  accuracy,
}

class SummaryLine {
  const SummaryLine(this.kind, this.text);

  final SummaryLineKind kind;
  final String text;
}

/// ข้อความทั้งหมดของหน้าสรุป
///
/// มีคำเตือน "ไม่ใช่การวินิจฉัยทางการแพทย์" และข้อจำกัดของแผ่นภาพเสมอ
/// และไม่ใช้ถ้อยคำแบบวินิจฉัย เช่น "คุณเป็นโรค" หรือ "ผลวินิจฉัย"
List<SummaryLine> screeningSummary(AppLocalizations l10n, ScreeningResult r) {
  final outcome = switch (r.outcome) {
    ScreeningOutcome.noDifficulty => [l10n.screeningOutcomeNone],
    ScreeningOutcome.redGreenProtan ||
    ScreeningOutcome.redGreenDeutan => [l10n.screeningOutcomeRedGreen],
    ScreeningOutcome.redGreenUnclear => [
      l10n.screeningOutcomeRedGreen,
      l10n.screeningOutcomeRedGreenUnclear,
    ],
    ScreeningOutcome.blueYellow => [l10n.screeningOutcomeBlueYellow],
    ScreeningOutcome.broad => [l10n.screeningOutcomeBroad],
    ScreeningOutcome.inconclusive => [l10n.screeningOutcomeInconclusive],
  };
  final profile = r.suggestedProfile;
  return [
    SummaryLine(SummaryLineKind.score, l10n.screeningScore(r.correct, r.total)),
    for (final o in outcome) SummaryLine(SummaryLineKind.outcome, o),
    if (profile != null)
      SummaryLine(
        SummaryLineKind.suggestion,
        l10n.screeningSuggested(visionProfileLabel(l10n, profile)),
      ),
    if (r.suggestEyeDoctor)
      SummaryLine(SummaryLineKind.seeDoctor, l10n.screeningSeeDoctor),
    SummaryLine(SummaryLineKind.disclaimer, l10n.disclaimerScreening),
    SummaryLine(SummaryLineKind.accuracy, l10n.screeningAccuracyNote),
  ];
}
