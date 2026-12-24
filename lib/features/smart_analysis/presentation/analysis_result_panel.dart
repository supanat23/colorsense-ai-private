import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/color_name_label.dart';
import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';

/// ข้อความความมั่นใจตามระดับ (มีตัวเลขเปอร์เซ็นต์กำกับเสมอ)
String confidenceLabel(AppLocalizations l10n, ColorMatch match) {
  final percent = (match.confidence * 100).round();
  return switch (match.level) {
    ConfidenceLevel.high => l10n.resultConfidenceHigh(percent),
    ConfidenceLevel.medium => l10n.resultConfidenceMedium(percent),
    ConfidenceLevel.low => l10n.resultConfidenceLow(percent),
  };
}

/// ชื่อสีที่แสดง: ความมั่นใจต่ำจะขึ้นว่า "ใกล้เคียง <ชื่อ>"
String displayColorName(AppLocalizations l10n, ColorMatch match) =>
    ColorNameLabel.nameOf(
      l10n,
      match.reference,
      approximate: match.isApproximate,
    );

/// ประโยคอ่านออกเสียง เช่น "สีแดงเข้ม ความมั่นใจสูง"
String spokenResult(AppLocalizations l10n, ColorMatch match) {
  final level = switch (match.level) {
    ConfidenceLevel.high => l10n.confidenceWordHigh,
    ConfidenceLevel.medium => l10n.confidenceWordMedium,
    ConfidenceLevel.low => l10n.confidenceWordLow,
  };
  final name = match.nameFor(l10n.localeName);
  return match.isApproximate
      ? l10n.speakResultNear(name, level)
      : l10n.speakResult(name, level);
}

/// ส่วนแสดงผลวิเคราะห์สีของ Screen 05
///
/// ช่องสีใช้ค่าที่วัดได้จริง ไม่ผ่านธีม ส่วนอื่นใช้ ColorTokens
class AnalysisResultPanel extends StatelessWidget {
  const AnalysisResultPanel({super.key, required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final match = result.match;
    final rgb = match.rgb;
    final name = displayColorName(l10n, match);
    final confidence = confidenceLabel(l10n, match);
    final kind = switch (match.level) {
      ConfidenceLevel.high => StatusKind.success,
      ConfidenceLevel.medium => StatusKind.info,
      ConfidenceLevel.low => StatusKind.warning,
    };
    final alternatives = match.alternatives;

    return Semantics(
      container: true,
      liveRegion: true,
      label: [
        name,
        l10n.resultHex(match.hex),
        l10n.photoRgb(rgb.r, rgb.g, rgb.b),
        confidence,
        if (match.lightAdjusted) l10n.whiteRefApplied,
        if (alternatives.isNotEmpty)
          '${l10n.resultAlternativesTitle}: ${alternatives.map((a) => ColorNameLabel.nameOf(l10n, a.reference)).join(', ')}',
      ].join(', '),
      child: Column(
        key: const Key('analysisResult'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ช่องสีแสดงค่าจริงที่วัดได้ (ข้อยกเว้นของกฎห้าม hardcode สี)
                Container(
                  key: const Key('measuredSwatch'),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Color.fromARGB(255, rgb.r, rgb.g, rgb.b),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.border, width: 1.5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.photoMeasured, style: text.labelLarge),
                      const SizedBox(height: 2),
                      ColorNameLabel.match(
                        match,
                        key: const Key('colorNameLabel'),
                        textKey: const Key('colorNameText'),
                        style: text.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  l10n.resultHex(match.hex),
                  key: const Key('hexText'),
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.photoRgb(rgb.r, rgb.g, rgb.b),
                  key: const Key('rgbText'),
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusBadge(
              key: const Key('confidenceBadge'),
              kind: kind,
              label: confidence,
            ),
          ),
          if (match.lightAdjusted) ...[
            const SizedBox(height: 8),
            ExcludeSemantics(
              child: Row(
                key: const Key('lightAdjustedNote'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    color: t.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.whiteRefApplied,
                      style: text.bodyMedium?.copyWith(color: t.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (match.isApproximate) ...[
            const SizedBox(height: 8),
            Row(
              key: const Key('lowConfidenceHint'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: t.textSecondary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.resultLowHint,
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
          ],
          if (alternatives.isNotEmpty) ...[
            const SizedBox(height: 8),
            ExcludeSemantics(
              child: Text(
                l10n.resultAlternativesTitle,
                style: text.bodyMedium?.copyWith(color: t.textSecondary),
              ),
            ),
            const SizedBox(height: 4),
            ExcludeSemantics(
              child: Wrap(
                key: const Key('alternatives'),
                spacing: 16,
                runSpacing: 4,
                children: [
                  for (final a in alternatives)
                    ColorNameLabel.reference(
                      a.reference,
                      style: text.bodyLarge?.copyWith(color: t.textPrimary),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.phone_android, color: t.textSecondary, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.resultOffline(result.durationMs),
                  key: const Key('offlineText'),
                  style: text.bodySmall?.copyWith(color: t.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
