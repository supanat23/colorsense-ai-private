import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/color_tokens.dart';

/// คำแนะนำวิธีติดตั้งเสียงอ่านภาษาไทย เมื่อเครื่องยังไม่มี
class ThaiVoiceHelp extends StatelessWidget {
  const ThaiVoiceHelp({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: t.warning, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.record_voice_over_outlined, color: t.textPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.ttsThaiMissingTitle,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isIos ? l10n.ttsThaiMissingIos : l10n.ttsThaiMissingAndroid,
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
