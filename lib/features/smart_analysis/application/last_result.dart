import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/tts_service.dart';
import '../../../core/accessibility/color_name_label.dart';
import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/ai/offline/pixel_sampler.dart';
import '../../../core/orb/orb_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/data/analysis_history_repository.dart';
import '../presentation/analysis_result_panel.dart';

/// ผลวิเคราะห์ล่าสุดในรอบการใช้งานนี้ (ยังไม่บันทึกก็ได้) ใช้กับปุ่มลัด "อ่านสีล่าสุด"
class LastAnalysisNotifier extends Notifier<AnalysisResult?> {
  @override
  AnalysisResult? build() => null;

  void set(AnalysisResult result) => state = result;
}

final lastAnalysisProvider =
    NotifierProvider<LastAnalysisNotifier, AnalysisResult?>(
      LastAnalysisNotifier.new,
    );

/// สีล่าสุดที่แสดงบนหน้าหลัก
@immutable
class LastColor {
  const LastColor({
    required this.reference,
    required this.rgb,
    required this.approximate,
    this.match,
  });

  final ColorReference reference;

  /// ค่าสีจริงที่วัดได้ (ไม่ผ่านธีม)
  final RgbSample rgb;
  final bool approximate;

  /// ผลของรอบการใช้งานนี้ (null = มาจากประวัติที่บันทึกไว้)
  final ColorMatch? match;

  bool get fromHistory => match == null;
}

final _savedColorProvider = StreamProvider.autoDispose<HistoryEntry?>(
  (ref) => ref.watch(analysisHistoryRepositoryProvider).watchLastColor(),
);

/// สีล่าสุด: ผลในรอบนี้ก่อน ถ้าไม่มีใช้สีล่าสุดในประวัติ (null = ยังไม่มีสี)
final lastColorProvider = Provider.autoDispose<LastColor?>((ref) {
  final match = ref.watch(lastAnalysisProvider)?.match;
  if (match != null) {
    return LastColor(
      reference: match.reference,
      rgb: match.rgb,
      approximate: match.isApproximate,
      match: match,
    );
  }
  final saved = ref.watch(_savedColorProvider).value;
  final color = saved?.color;
  if (saved == null || color == null) return null;
  return LastColor(
    reference: saved.referenceIn(ref.watch(colorClassifierProvider).references),
    rgb: RgbSample(color.r, color.g, color.b),
    approximate: color.level == ConfidenceLevel.low,
  );
});

/// อ่านสีบนการ์ด "สีล่าสุด" ออกเสียง
Future<void> speakLastColor(
  BuildContext context,
  WidgetRef ref,
  LastColor color,
) {
  final l10n = AppLocalizations.of(context);
  final match = color.match;
  return _speak(
    ref,
    l10n,
    match != null
        ? spokenResult(l10n, match)
        : l10n.orbLastSaved(
            ColorNameLabel.nameOf(
              l10n,
              color.reference,
              approximate: color.approximate,
            ),
          ),
  );
}

Future<void> _speak(WidgetRef ref, AppLocalizations l10n, String text) async {
  final lang = l10n.localeName;
  final orb = ref.read(orbActivityProvider.notifier);
  final outcome = await orbSpeak(ref, text, languageCode: lang);
  if (outcome == SpeakOutcome.missingVoice && lang == 'th') {
    orb.flash(OrbState.error, l10n.orbVoiceMissing);
  }
}

/// อ่านผลล่าสุดออกเสียง: ผลในรอบนี้ก่อน ถ้าไม่มีใช้ผลล่าสุดที่บันทึกไว้
Future<void> speakLastResult(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final lang = l10n.localeName;
  final orb = ref.read(orbActivityProvider.notifier);

  String? text;
  final last = ref.read(lastAnalysisProvider);
  if (last != null) {
    text = spokenResult(l10n, last.match);
  } else {
    final saved = await ref.read(analysisHistoryRepositoryProvider).search();
    if (saved.isNotEmpty) {
      final e = saved.first;
      text = l10n.orbLastSaved(lang == 'th' ? e.summaryTh : e.summaryEn);
    }
  }
  if (text == null) {
    orb.flash(null, l10n.orbNoResult);
    await orbSpeak(ref, l10n.orbNoResult, languageCode: lang);
    return;
  }
  await _speak(ref, l10n, text);
}
