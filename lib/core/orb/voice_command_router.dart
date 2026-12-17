import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../device/speech_input.dart';
import '../navigation/feature_module.dart';
import '../navigation/feature_registry.dart';

/// ปรับข้อความที่ได้จากการรู้จำเสียงให้เทียบกันได้
///
/// ตัวพิมพ์เล็ก ตัดเครื่องหมายวรรคตอน และยุบช่องว่างให้เหลือช่องเดียว
/// (ตัวอักษรไทยรวมสระและวรรณยุกต์ยังอยู่ครบ)
String normalizeSpeech(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'''[.,!?;:"'“”‘’()\[\]{}\-_/\\]'''), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// คำสั่งที่จับคู่ได้ พร้อมคำที่ทำให้ตรง
@immutable
class VoiceCommandMatch {
  const VoiceCommandMatch(this.command, this.keyword);

  final OrbCommand command;
  final String keyword;
}

/// จับคู่ข้อความกับ [OrbCommand] ที่ module ลงทะเบียนไว้
///
/// - ใช้ได้ทั้งคำไทยและอังกฤษ ไม่ขึ้นกับภาษาของแอป
/// - มีคำอื่นปนได้ เช่น "ช่วยวิเคราะห์สีหน่อย" หรือ "please open history"
/// - ไม่สนช่องว่าง เพราะการรู้จำเสียงภาษาไทยมักเว้นวรรคระหว่างคำ ("วิเคราะห์ สี")
/// - คำภาษาอังกฤษหลายคำ ยอมให้มีคำอื่นคั่น เช่น "analyze this color"
/// - ถ้าตรงหลายคำสั่ง เลือกคำที่ยาวที่สุด (เจาะจงที่สุด)
class VoiceCommandMatcher {
  VoiceCommandMatcher(List<OrbCommand> commands)
    : commands = List.unmodifiable(commands);

  final List<OrbCommand> commands;

  static String _compact(String s) => s.replaceAll(' ', '');

  /// คะแนนความตรงของ [keyword] กับ [text] ที่ normalize แล้ว (0 = ไม่ตรง)
  static int _score(String text, String keyword) {
    final k = normalizeSpeech(keyword);
    if (k.isEmpty) return 0;
    final compactK = _compact(k);
    if (_compact(text).contains(compactK)) return compactK.length * 2;

    // คำหลายคำ: ทุกคำต้องอยู่ครบตามลำดับ (มีคำอื่นคั่นได้)
    final kWords = k.split(' ');
    if (kWords.length < 2) return 0;
    final words = text.split(' ');
    var i = 0;
    for (final w in words) {
      if (i < kWords.length && w == kWords[i]) i++;
    }
    return i == kWords.length ? compactK.length * 2 - 1 : 0;
  }

  /// คำสั่งที่ตรงกับ [transcript] มากที่สุด หรือ null ถ้าไม่ตรงคำสั่งใด
  VoiceCommandMatch? match(String transcript) {
    final text = normalizeSpeech(transcript);
    if (text.isEmpty) return null;
    VoiceCommandMatch? best;
    var bestScore = 0;
    for (final command in commands) {
      for (final keyword in [...command.keywordsTh, ...command.keywordsEn]) {
        final score = _score(text, keyword);
        if (score > bestScore) {
          bestScore = score;
          best = VoiceCommandMatch(command, keyword);
        }
      }
    }
    return best;
  }

  /// ลองทีละข้อความ (ตัวเลือกจากการรู้จำเสียง) คืนคำสั่งแรกที่ตรง
  VoiceCommandMatch? matchAny(Iterable<String> transcripts) {
    for (final t in transcripts) {
      final m = match(t);
      if (m != null) return m;
    }
    return null;
  }

  /// คำสั่งที่ใช้ได้ สำหรับแสดงเมื่อไม่เข้าใจ: คำแรกของแต่ละคำสั่งตามภาษา
  List<String> examples(String languageCode) => [
    for (final c in commands)
      ...(languageCode == 'th' ? c.keywordsTh : c.keywordsEn).take(2),
  ];
}

/// ผลของคำสั่งเสียงหนึ่งครั้ง
enum VoiceOutcome { matched, notUnderstood, noSpeech, unavailable }

@immutable
class VoiceCommandResult {
  const VoiceCommandResult(this.outcome, {this.transcript, this.match});

  final VoiceOutcome outcome;

  /// ข้อความที่ได้ยิน (ตัวเลือกแรก)
  final String? transcript;
  final VoiceCommandMatch? match;
}

/// ฟังเสียง → แปลงเป็นข้อความ → จับคู่กับคำสั่ง
///
/// การเปิดหน้าและการพูดตอบกลับทำโดย UI (ดู `VoiceCommandSheet`)
class VoiceCommandRouter {
  VoiceCommandRouter({required this.input, required this.matcher});

  final SpeechInput input;
  final VoiceCommandMatcher matcher;

  VoiceCommandResult resolve(List<String> transcripts) {
    if (transcripts.isEmpty) {
      return const VoiceCommandResult(VoiceOutcome.noSpeech);
    }
    final m = matcher.matchAny(transcripts);
    return VoiceCommandResult(
      m == null ? VoiceOutcome.notUnderstood : VoiceOutcome.matched,
      transcript: transcripts.first,
      match: m,
    );
  }

  Future<VoiceCommandResult> listen({required String languageCode}) async {
    final capture = await input.listenOnce(languageCode: languageCode);
    return switch (capture.status) {
      SpeechCaptureStatus.unavailable => const VoiceCommandResult(
        VoiceOutcome.unavailable,
      ),
      SpeechCaptureStatus.noSpeech => const VoiceCommandResult(
        VoiceOutcome.noSpeech,
      ),
      SpeechCaptureStatus.ok => resolve(capture.transcripts),
    };
  }

  Future<void> cancel() => input.cancel();
}

final voiceCommandRouterProvider = Provider<VoiceCommandRouter>(
  (ref) => VoiceCommandRouter(
    input: ref.watch(speechInputProvider),
    matcher: VoiceCommandMatcher(
      ref.watch(featureRegistryProvider).orbCommands,
    ),
  ),
);
