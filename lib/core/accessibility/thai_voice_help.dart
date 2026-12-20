import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';
import '../ui/appear.dart';
import 'tts_service.dart';

/// คำแนะนำเมื่ออ่านออกเสียงไม่ได้: บอกสาเหตุ ([problem]) และวิธีแก้
/// ตามภาษาของแอปและแพลตฟอร์ม
class VoiceHelp extends StatelessWidget {
  const VoiceHelp({super.key, required this.problem, required this.onDismiss});

  /// ผลการสั่งพูดที่ไม่สำเร็จ (ไม่ใช่ [SpeakOutcome.spoken])
  final SpeakOutcome problem;
  final VoidCallback onDismiss;

  (String, String) _message(AppLocalizations l10n, bool isIos) {
    final thai = l10n.localeName == 'th';
    return switch (problem) {
      SpeakOutcome.noEngine => (l10n.ttsNoEngineTitle, l10n.ttsNoEngineAndroid),
      SpeakOutcome.failed => (l10n.ttsFailedTitle, l10n.ttsFailedBody),
      _ when thai => (
        l10n.ttsThaiMissingTitle,
        isIos ? l10n.ttsThaiMissingIos : l10n.ttsThaiMissingAndroid,
      ),
      _ => (
        l10n.ttsEnglishMissingTitle,
        isIos ? l10n.ttsEnglishMissingIos : l10n.ttsEnglishMissingAndroid,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;
    final (title, steps) = _message(l10n, isIos);
    // แบนเนอร์ข้อผิดพลาดเลื่อนลงจากด้านบน (ลดการเคลื่อนไหว = แสดงทันที)
    return Appear(
      key: const Key('errorBanner'),
      offset: const Offset(0, -0.4),
      child: _banner(context, t, text, title, steps, l10n),
    );
  }

  Widget _banner(
    BuildContext context,
    ColorTokens t,
    TextTheme text,
    String title,
    String steps,
    AppLocalizations l10n,
  ) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border(left: BorderSide(color: t.warning, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  problem == SpeakOutcome.failed
                      ? Icons.volume_off_outlined
                      : Icons.record_voice_over_outlined,
                  color: t.textPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    key: const Key('voiceHelpTitle'),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              steps,
              key: const Key('thaiVoiceSteps'),
              style: text.bodyMedium,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('thaiVoiceDismiss'),
                onPressed: onDismiss,
                child: Text(l10n.ttsHelpDismiss),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
