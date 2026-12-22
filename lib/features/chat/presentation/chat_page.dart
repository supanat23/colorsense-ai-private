import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/tts_service.dart';
import '../../../core/device/speech_input.dart';
import '../../../core/navigation/feature_module.dart';
import '../../../core/navigation/feature_registry.dart';
import '../../../core/orb/octopus_mascot.dart';
import '../../../core/orb/orb_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../application/chat_engine.dart';
import 'chat_replies.dart';

class _Message {
  const _Message(this.text, {required this.mine, this.module});

  final String text;
  final bool mine;

  /// ฟีเจอร์ที่น้องหมึกแนะนำ (มีปุ่มเปิดใต้ข้อความ)
  final FeatureModule? module;
}

/// แชทกับน้องหมึก: พิมพ์หรือพูดก็ได้ บทสนทนาอยู่ในหน่วยความจำ
/// และหายไปเมื่อออกจากหน้านี้
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  late final ChatEngine _engine = ChatEngine(ref.read(featureRegistryProvider));
  // เก็บไว้ตั้งแต่เปิดหน้า เพราะ dispose ใช้ ref ไม่ได้
  late final TtsService _tts;
  late final SpeechInput _speech;
  final TextEditingController _input = TextEditingController();
  final List<_Message> _messages = [];
  OrbState _mood = OrbState.idle;

  /// ลำดับการพูด: การพูดเก่าที่ถูกแทนที่ต้องไม่เปลี่ยนท่าทางของรอบใหม่
  int _speakTurn = 0;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
    _speech = ref.read(speechInputProvider);
  }

  @override
  void dispose() {
    _tts.stop();
    if (_mood == OrbState.listening) _speech.cancel();
    _input.dispose();
    super.dispose();
  }

  void _send(String raw, {bool spoken = false}) {
    final text = raw.trim();
    if (text.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final answer = _engine.reply(text);
    final reply = chatReplyText(l10n, answer);
    setState(() {
      _messages
        ..add(_Message(text, mine: true))
        ..add(_Message(reply, mine: false, module: answer.module));
      _input.clear();
    });
    // พูดตอบเฉพาะเมื่อผู้ใช้พูดมา พิมพ์มาก็ตอบเป็นข้อความ (กดฟังเองได้)
    if (spoken) unawaited(_speak(reply));
  }

  Future<void> _speak(String text) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final turn = ++_speakTurn;
    setState(() => _mood = OrbState.speaking);
    final outcome = await speakWithSettings(
      ref,
      text,
      languageCode: l10n.localeName,
    );
    if (!mounted || turn != _speakTurn) return;
    setState(() => _mood = OrbState.idle);
    if (outcome != SpeakOutcome.spoken) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.localeName == 'th' && outcome == SpeakOutcome.missingVoice
                ? l10n.orbVoiceMissing
                : l10n.ttsFailedTitle,
          ),
        ),
      );
    }
  }

  Future<void> _toggleMic() async {
    if (_mood == OrbState.listening) {
      await _speech.stop();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    _speakTurn++;
    setState(() => _mood = OrbState.listening);
    await _tts.stop();
    SpeechCapture capture;
    try {
      capture = await _speech
          .listenOnce(
            languageCode: l10n.localeName,
            onPartial: (t) {
              if (mounted && _mood == OrbState.listening) _input.text = t;
            },
          )
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      await _speech.cancel();
      capture = const SpeechCapture(SpeechCaptureStatus.noSpeech);
    } catch (_) {
      await _speech.cancel();
      capture = const SpeechCapture(SpeechCaptureStatus.unavailable);
    }
    if (!mounted) return;
    setState(() {
      _mood = OrbState.idle;
      _input.clear();
    });
    final heard = capture.transcripts.where((t) => t.trim().isNotEmpty);
    if (capture.status == SpeechCaptureStatus.ok && heard.isNotEmpty) {
      _send(heard.first, spoken: true);
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (capture.status) {
          SpeechCaptureStatus.ok ||
          SpeechCaptureStatus.noSpeech => l10n.voiceNoSpeech,
          SpeechCaptureStatus.unavailable => l10n.orbVoiceNoService,
          SpeechCaptureStatus.permissionDenied => l10n.orbVoiceNoPermission,
          SpeechCaptureStatus.network => l10n.orbVoiceNetwork,
          SpeechCaptureStatus.languageUnsupported =>
            l10n.orbVoiceLanguageMissing,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final listening = _mood == OrbState.listening;
    final chips = [
      l10n.chatChipHelp,
      l10n.chatChipColor,
      l10n.chatChipFact,
      l10n.chatChipJoke,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenChat)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              // กลับด้าน: ข้อความล่าสุดอยู่ล่างสุดเสมอ แม้แป้นพิมพ์เปิด
              child: ListView(
                key: const Key('chatList'),
                reverse: true,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  for (var i = _messages.length - 1; i >= 0; i--)
                    _Bubble(
                      key: Key('chatMessage_$i'),
                      message: _messages[i],
                      latest: i == _messages.length - 1,
                      onSpeak: _speak,
                    ),
                  _Bubble(
                    key: const Key('chatWelcome'),
                    message: _Message(l10n.chatWelcome, mine: false),
                    latest: false,
                    onSpeak: _speak,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      l10n.chatNote,
                      key: const Key('chatNote'),
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: t.textSecondary),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Center(
                      child: OctopusMascot(state: _mood, size: 128),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              key: const Key('chatChips'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (final (i, chip) in chips.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ActionChip(
                        key: Key('chatChip_$i'),
                        label: Text(chip),
                        onPressed: listening ? null : () => _send(chip),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('chatMicButton'),
                    tooltip: listening ? l10n.chatMicStop : l10n.chatMic,
                    icon: Icon(listening ? Icons.stop : Icons.mic_none),
                    onPressed: _toggleMic,
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('chatInput'),
                      controller: _input,
                      readOnly: listening,
                      maxLength: 300,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: listening
                            ? l10n.voiceListening
                            : l10n.chatInputHint,
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            context.appStyle.largePanelRadius,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('chatSendButton'),
                    tooltip: l10n.chatSend,
                    icon: const Icon(Icons.send),
                    onPressed: listening ? null : () => _send(_input.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// กล่องข้อความ: ฝั่งและมุมต่างกัน ผู้พูดบอกใน semantics (ไม่ใช้สีอย่างเดียว)
class _Bubble extends StatelessWidget {
  const _Bubble({
    super.key,
    required this.message,
    required this.latest,
    required this.onSpeak,
  });

  final _Message message;
  final bool latest;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final mine = message.mine;
    final r = Radius.circular(context.appStyle.largePanelRadius);
    final module = message.module;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Semantics(
                    liveRegion: latest && !mine,
                    label: mine
                        ? l10n.chatYou(message.text)
                        : l10n.chatInky(message.text),
                    excludeSemantics: true,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 320),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: mine ? t.surfaceVariant : t.surface,
                        border: Border.all(color: t.border),
                        borderRadius: BorderRadiusDirectional.only(
                          topStart: r,
                          topEnd: r,
                          bottomStart: mine ? r : const Radius.circular(4),
                          bottomEnd: mine ? const Radius.circular(4) : r,
                        ),
                      ),
                      child: Text(
                        message.text,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: t.textPrimary),
                      ),
                    ),
                  ),
                ),
                if (!mine)
                  IconButton(
                    tooltip: l10n.chatSpeak,
                    icon: Icon(
                      Icons.volume_up_outlined,
                      color: t.textSecondary,
                    ),
                    onPressed: () => onSpeak(message.text),
                  ),
              ],
            ),
            if (module != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: OutlinedButton.icon(
                  key: Key('chatOpen_${module.id}'),
                  icon: Icon(module.icon),
                  label: Text(l10n.chatOpenFeature(module.title(l10n))),
                  onPressed: () => context.push(module.location),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
