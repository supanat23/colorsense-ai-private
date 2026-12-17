import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../accessibility/tts_service.dart';
import '../theme/color_tokens.dart';
import '../widgets/app_button.dart';
import 'voice_command_router.dart';

/// เปิดแผ่นคำสั่งเสียง: ฟัง → จับคู่ → เปิดหน้า หรือบอกว่าไม่เข้าใจ
///
/// ปุ่มชั่วคราวจนกว่าจะมี CS Orb (Phase 11)
Future<void> showVoiceCommandSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const VoiceCommandSheet(),
    );

class VoiceCommandSheet extends ConsumerStatefulWidget {
  const VoiceCommandSheet({super.key});

  @override
  ConsumerState<VoiceCommandSheet> createState() => _VoiceCommandSheetState();
}

class _VoiceCommandSheetState extends ConsumerState<VoiceCommandSheet> {
  VoiceCommandResult? _result;
  bool _listening = false;
  late VoiceCommandRouter _router;

  @override
  void initState() {
    super.initState();
    _router = ref.read(voiceCommandRouterProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
  }

  @override
  void dispose() {
    _router.cancel();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    setState(() {
      _listening = true;
      _result = null;
    });
    await ref.read(ttsServiceProvider).stop();
    final result = await _router.listen(languageCode: lang);
    if (!mounted) return;
    setState(() {
      _listening = false;
      _result = result;
    });
    switch (result.outcome) {
      case VoiceOutcome.matched:
        final location = result.match!.command.location;
        final router = GoRouter.of(context);
        Navigator.of(context).pop();
        router.push(location);
      case VoiceOutcome.notUnderstood:
        await speakWithSettings(
          ref,
          l10n.voiceNotUnderstood,
          languageCode: lang,
        );
      case VoiceOutcome.noSpeech:
      case VoiceOutcome.unavailable:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final result = _result;
    final examples = _router.matcher.examples(l10n.localeName);

    final (IconData icon, String message) = switch (result?.outcome) {
      null when _listening => (Icons.mic, l10n.voiceListening),
      VoiceOutcome.notUnderstood => (
        Icons.help_outline,
        l10n.voiceNotUnderstood,
      ),
      VoiceOutcome.noSpeech => (Icons.mic_off_outlined, l10n.voiceNoSpeech),
      VoiceOutcome.unavailable => (
        Icons.mic_off_outlined,
        l10n.voiceUnavailable,
      ),
      _ => (Icons.mic, l10n.voiceListening),
    };

    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('voiceSheet'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Row(
                key: const Key('voiceStatus'),
                children: [
                  Icon(icon, color: t.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(child: Text(message, style: text.titleMedium)),
                ],
              ),
            ),
            if (result?.transcript case final heard?) ...[
              const SizedBox(height: 8),
              Text(
                l10n.voiceHeard(heard),
                key: const Key('voiceHeard'),
                style: text.bodyLarge?.copyWith(color: t.textSecondary),
              ),
            ],
            if (result != null && result.outcome != VoiceOutcome.matched) ...[
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  l10n.voiceAvailableCommands,
                  style: text.titleSmall,
                ),
              ),
              const SizedBox(height: 8),
              for (final e in examples)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.record_voice_over_outlined,
                        color: t.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text('“$e”', style: text.bodyLarge)),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              AppButton(
                key: const Key('voiceTryAgainButton'),
                label: l10n.voiceTryAgain,
                icon: Icons.mic,
                onPressed: _listen,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: t.textSecondary, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.voiceOnlineNote,
                    style: text.bodySmall?.copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
