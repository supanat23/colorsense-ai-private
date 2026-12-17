import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/analysis_pipeline.dart';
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
  final outcome = await orbSpeak(ref, text, languageCode: lang);
  if (outcome == SpeakOutcome.missingVoice && lang == 'th') {
    orb.flash(OrbState.error, l10n.orbVoiceMissing);
  }
}
