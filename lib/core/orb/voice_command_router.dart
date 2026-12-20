import 'dart:async';
import 'dart:math' as math;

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

/// คำภาษาอังกฤษที่ไม่ใช่เนื้อคำสั่ง (คำสุภาพ คำเชื่อม คำว่าเปิด/ไป)
const _englishFillers = {
  'please', 'pls', 'plz', 'can', 'could', 'would', 'will', 'you', 'the', 'a', //
  'an', 'me', 'for', 'my', 'open', 'go', 'to', 'show', 'hey', 'hi', 'ok', //
  'okay', 'i', 'want', 'need', 'let', 'lets', 'let\'s', 'us', 'now', 'page', //
  'screen', 'app', 'this', 'that', 'thanks', 'thank',
};

/// คำไทยที่มักอยู่หน้าคำสั่ง ("ช่วย", "ขอ", "เปิด") ไม่ตัด "ช่วยเหลือ" และ "ของ"
final _thaiPrefix = RegExp(
  r'^(?:ช่วย(?!เหลือ)|กรุณา|โปรด|ขอ(?!ง)|เปิด|ไปที่|ไป|อยาก|ฉันอยาก|ผมอยาก)',
);

/// คำลงท้าย/คำสุภาพไทย (ไม่ตัด "ค่า" เพราะเป็นส่วนของ "ตั้งค่า")
final _thaiSuffix = RegExp(
  r'(?:ครับผม|ครับ|คับ|ค่ะ|คะ|จ้า|จ้ะ|จ๊ะ|นะ|หน่อย|ด้วย|ให้ที|ให้ฟัง|ให้ดู|ให้)$',
);

/// ตัดคำสุภาพและส่วนเกินออก เหลือเนื้อคำสั่ง (ข้อความต้อง normalize แล้ว)
///
/// เช่น "ช่วยวิเคราะห์สีหน่อยครับ" → "วิเคราะห์สี", "please open history" → "history"
String stripCommandFillers(String normalized) {
  final out = <String>[];
  for (final word in normalized.split(' ')) {
    if (_englishFillers.contains(word)) continue;
    var w = word;
    for (var changed = true; changed && w.isNotEmpty;) {
      final before = w;
      w = w.replaceFirst(_thaiPrefix, '').replaceFirst(_thaiSuffix, '');
      changed = w != before;
    }
    if (w.isNotEmpty) out.add(w);
  }
  return out.join(' ');
}

/// รูปแบบหลวม: ไม่มีช่องว่าง และตัดวรรณยุกต์/ไม้ไต่คู้/การันต์
/// (การรู้จำเสียงไทยมักสะกดต่างกันตรงนี้ เช่น "วิเคราะ" กับ "วิเคราะห์")
String _loose(String s) =>
    s.replaceAll(' ', '').replaceAll(RegExp('[\u0E47-\u0E4C]'), '');

/// ระยะแก้ไขน้อยที่สุดของ [pattern] กับข้อความย่อยใดก็ได้ใน [text]
int _substringDistance(String text, String pattern) {
  final m = pattern.length;
  var prev = List<int>.generate(m + 1, (i) => i);
  var best = prev[m];
  for (var j = 1; j <= text.length; j++) {
    final cur = List<int>.filled(m + 1, 0);
    for (var i = 1; i <= m; i++) {
      final cost = pattern.codeUnitAt(i - 1) == text.codeUnitAt(j - 1) ? 0 : 1;
      cur[i] = math.min(
        math.min(prev[i] + 1, cur[i - 1] + 1),
        prev[i - 1] + cost,
      );
    }
    best = math.min(best, cur[m]);
    prev = cur;
  }
  return best;
}

/// คำสั่งที่จับคู่ได้ พร้อมคำที่ทำให้ตรง
@immutable
class VoiceCommandMatch {
  const VoiceCommandMatch(this.command, this.keyword, {this.transcript});

  final OrbCommand command;
  final String keyword;

  /// ข้อความ (ตัวเลือกจากการรู้จำเสียง) ที่ตรงกับคำสั่ง
  final String? transcript;
}

/// จับคู่ข้อความกับ [OrbCommand] ที่ module ลงทะเบียนไว้
///
/// - ใช้ได้ทั้งคำไทยและอังกฤษ ไม่ขึ้นกับภาษาของแอป
/// - มีคำอื่นปนได้ เช่น "ช่วยวิเคราะห์สีหน่อย" หรือ "please open history"
/// - ไม่สนช่องว่าง เพราะการรู้จำเสียงภาษาไทยมักเว้นวรรคระหว่างคำ ("วิเคราะห์ สี")
/// - คำภาษาอังกฤษหลายคำ ยอมให้มีคำอื่นคั่น เช่น "analyze this color"
/// - ทนการสะกดเพี้ยนเล็กน้อยของคำยาว เช่น "วิเคราะสี", "histry"
/// - ถ้าตรงหลายคำสั่ง เลือกที่ตรงตัวก่อน แล้วคำที่ยาวที่สุด (เจาะจงที่สุด)
class VoiceCommandMatcher {
  VoiceCommandMatcher(List<OrbCommand> commands)
    : commands = List.unmodifiable(commands);

  final List<OrbCommand> commands;

  static String _compact(String s) => s.replaceAll(' ', '');

  /// คะแนนสำหรับตรงตัว (ชนะการสะกดเพี้ยนเสมอ)
  static const _exactTier = 100000;

  /// คะแนนความตรงของ [keyword] กับ [text] ที่ทำความสะอาดแล้ว (0 = ไม่ตรง)
  static int _score(String text, String keyword) {
    final k = stripCommandFillers(normalizeSpeech(keyword));
    if (k.isEmpty || text.isEmpty) return 0;
    final compactK = _compact(k);
    final n = compactK.length;
    if (_compact(text).contains(compactK)) return _exactTier + n * 4;

    final looseK = _loose(k);
    final looseText = _loose(text);
    if (looseK.isNotEmpty && looseText.contains(looseK)) {
      return _exactTier + n * 4 - 1;
    }

    // คำหลายคำ: ทุกคำต้องอยู่ครบตามลำดับ (มีคำอื่นคั่นได้)
    final kWords = k.split(' ');
    if (kWords.length >= 2) {
      final words = text.split(' ');
      var i = 0;
      for (final w in words) {
        if (i < kWords.length && w == kWords[i]) i++;
      }
      if (i == kWords.length) return _exactTier + n * 4 - 2;
    }

    // สะกดเพี้ยน: คำยาวยอมให้ผิดได้ 1–2 ตัวอักษร
    final allowed = looseK.length >= 10
        ? 2
        : looseK.length >= 6
        ? 1
        : 0;
    if (allowed == 0) return 0;
    final d = _substringDistance(looseText, looseK);
    return d <= allowed ? looseK.length * 4 - d * 4 : 0;
  }

  (VoiceCommandMatch?, int) _best(String transcript) {
    final text = stripCommandFillers(normalizeSpeech(transcript));
    if (text.isEmpty) return (null, 0);
    VoiceCommandMatch? best;
    var bestScore = 0;
    for (final command in commands) {
      for (final keyword in [...command.keywordsTh, ...command.keywordsEn]) {
        final score = _score(text, keyword);
        if (score > bestScore) {
          bestScore = score;
          best = VoiceCommandMatch(command, keyword, transcript: transcript);
        }
      }
    }
    return (best, bestScore);
  }

  /// คำสั่งที่ตรงกับ [transcript] มากที่สุด หรือ null ถ้าไม่ตรงคำสั่งใด
  VoiceCommandMatch? match(String transcript) => _best(transcript).$1;

  /// ลองทุกตัวเลือกจากการรู้จำเสียง คืนคำสั่งที่ตรงที่สุด
  /// (คะแนนเท่ากัน เลือกตัวเลือกที่มาก่อน)
  VoiceCommandMatch? matchAny(Iterable<String> transcripts) {
    VoiceCommandMatch? best;
    var bestScore = 0;
    for (final t in transcripts) {
      final (m, score) = _best(t);
      if (m != null && score > bestScore) {
        best = m;
        bestScore = score;
      }
    }
    return best;
  }

  /// คำสั่งที่ใช้ได้ สำหรับแสดงเมื่อไม่เข้าใจ: คำแรกของแต่ละคำสั่งตามภาษา
  List<String> examples(String languageCode) => [
    for (final c in commands)
      ...(languageCode == 'th' ? c.keywordsTh : c.keywordsEn).take(2),
  ];
}

/// ผลของคำสั่งเสียงหนึ่งครั้ง
enum VoiceOutcome {
  matched,
  notUnderstood,
  noSpeech,

  /// เครื่องไม่มีบริการรู้จำเสียง
  unavailable,
  permissionDenied,
  network,

  /// บริการรู้จำเสียงไม่มีภาษาที่ต้องการและไม่มีภาษาอื่นให้ลอง
  languageUnsupported,
}

@immutable
class VoiceCommandResult {
  const VoiceCommandResult(
    this.outcome, {
    this.transcript,
    this.match,
    this.localeId,
    this.localeFallback = false,
  });

  final VoiceOutcome outcome;

  /// ข้อความที่ได้ยิน (ตัวเลือกที่ตรงคำสั่ง หรือตัวเลือกแรก)
  final String? transcript;
  final VoiceCommandMatch? match;

  /// ภาษาที่ใช้ฟังจริง
  final String? localeId;

  /// true = เครื่องไม่มีภาษาของแอป จึงฟังด้วยภาษาอื่น
  final bool localeFallback;
}

/// ฟังเสียง → แปลงเป็นข้อความ → จับคู่กับคำสั่ง
///
/// การเปิดหน้าและการพูดตอบกลับทำโดย UI (ดู `CsOrb`)
class VoiceCommandRouter {
  VoiceCommandRouter({
    required this.input,
    required this.matcher,
    this.timeout = const Duration(seconds: 25),
  });

  final SpeechInput input;
  final VoiceCommandMatcher matcher;

  /// เวลาสูงสุดของการฟังหนึ่งครั้ง กันไม่ให้ Orb ค้างในสถานะกำลังฟัง
  final Duration timeout;

  VoiceCommandResult resolve(
    List<String> transcripts, {
    String? localeId,
    bool localeFallback = false,
  }) {
    final texts = [
      for (final t in transcripts)
        if (t.trim().isNotEmpty) t.trim(),
    ];
    if (texts.isEmpty) {
      return VoiceCommandResult(
        VoiceOutcome.noSpeech,
        localeId: localeId,
        localeFallback: localeFallback,
      );
    }
    final m = matcher.matchAny(texts);
    return VoiceCommandResult(
      m == null ? VoiceOutcome.notUnderstood : VoiceOutcome.matched,
      transcript: m?.transcript ?? texts.first,
      match: m,
      localeId: localeId,
      localeFallback: localeFallback,
    );
  }

  Future<VoiceCommandResult> listen({
    required String languageCode,
    SpeechPartialCallback? onPartial,
  }) async {
    SpeechCapture capture;
    try {
      capture = await input
          .listenOnce(languageCode: languageCode, onPartial: onPartial)
          .timeout(timeout);
    } on TimeoutException {
      await input.cancel();
      capture = const SpeechCapture(SpeechCaptureStatus.noSpeech);
    } catch (_) {
      await input.cancel();
      capture = const SpeechCapture(SpeechCaptureStatus.unavailable);
    }
    VoiceCommandResult plain(VoiceOutcome o) => VoiceCommandResult(
      o,
      localeId: capture.localeId,
      localeFallback: capture.fellBack,
    );
    return switch (capture.status) {
      SpeechCaptureStatus.ok => resolve(
        capture.transcripts,
        localeId: capture.localeId,
        localeFallback: capture.fellBack,
      ),
      SpeechCaptureStatus.unavailable => plain(VoiceOutcome.unavailable),
      SpeechCaptureStatus.permissionDenied => plain(
        VoiceOutcome.permissionDenied,
      ),
      SpeechCaptureStatus.noSpeech => plain(VoiceOutcome.noSpeech),
      SpeechCaptureStatus.network => plain(VoiceOutcome.network),
      SpeechCaptureStatus.languageUnsupported => plain(
        VoiceOutcome.languageUnsupported,
      ),
    };
  }

  /// หยุดฟังแล้วใช้คำที่ได้ยินแล้ว (กด Orb ซ้ำระหว่างฟัง)
  Future<void> stop() => input.stop();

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
