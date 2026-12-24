import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, immutable, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../storage/settings_store.dart';

/// ผลของการสั่งอ่านออกเสียง
enum SpeakOutcome {
  spoken,

  /// เครื่องไม่มีเสียงอ่านของภาษานี้ (ให้แสดงวิธีติดตั้ง)
  missingVoice,

  /// เครื่องไม่มีโปรแกรมอ่านออกเสียง (TTS engine) เลย
  /// พบบ่อยในโปรแกรมจำลอง เช่น BlueStacks
  noEngine,

  /// สั่งพูดแล้วแต่ไม่มีเสียงออก (เครื่องแจ้งข้อผิดพลาด หรือไม่เริ่มพูดภายในเวลาที่กำหนด)
  failed,
}

/// รหัสภาษาของเสียงอ่าน: th → th-TH, อื่น ๆ → en-US
String ttsLocaleFor(String languageCode) =>
    languageCode == 'th' ? 'th-TH' : 'en-US';

/// เสียงหนึ่งเสียงที่เครื่องมี
@immutable
class TtsVoice {
  const TtsVoice({
    required this.name,
    required this.locale,
    this.quality = 0,
    this.needsNetwork = false,
    this.identifier,
  });

  final String name;
  final String locale;

  /// ยิ่งมากยิ่งเป็นธรรมชาติ (ตามที่เครื่องแจ้ง)
  final int quality;

  /// true = สังเคราะห์เสียงบนเซิร์ฟเวอร์ของผู้ให้บริการ (ข้อความถูกส่งออกจากเครื่อง)
  final bool needsNetwork;

  /// รหัสเสียงของ iOS
  final String? identifier;

  /// ระดับคุณภาพจากคำที่ Android / iOS ใช้
  static int qualityFrom(Object? raw) => switch ('$raw'.toLowerCase()) {
    'very high' || 'premium' => 5,
    'high' || 'enhanced' => 4,
    'normal' || 'default' => 3,
    'low' => 2,
    'very low' => 1,
    _ => 0,
  };

  /// อ่านจากข้อมูลของ flutter_tts คืน null ถ้าใช้ไม่ได้หรือยังไม่ได้ติดตั้ง
  static TtsVoice? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final locale = raw['locale'];
    if (name is! String || locale is! String) return null;
    if ('${raw['features']}'.contains('notInstalled')) return null;
    return TtsVoice(
      name: name,
      locale: locale,
      quality: qualityFrom(raw['quality']),
      needsNetwork: '${raw['network_required']}' == '1',
      identifier: raw['identifier'] as String?,
    );
  }

  /// เสียงที่ดีที่สุดที่ใช้ได้โดยไม่ส่งข้อความออกจากเครื่อง
  static TtsVoice? bestOffline(List<TtsVoice> voices) {
    TtsVoice? best;
    for (final v in voices) {
      if (v.needsNetwork) continue;
      if (best == null || v.quality > best.quality) best = v;
    }
    return best;
  }
}

/// เสียงอ่านข้อความ (แยกจาก UI เพื่อเปลี่ยนเป็นตัวปลอมในเทสต์ได้)
abstract class TtsService {
  /// อ่าน [text] ด้วยภาษา [languageCode] และความเร็ว [rate] (0..1, 0.5 = ปกติ)
  ///
  /// หยุดเสียงที่กำลังอ่านอยู่ก่อนเสมอ และจบเมื่อพูดเสร็จหรือล้มเหลว (ไม่ค้าง)
  Future<SpeakOutcome> speak(
    String text, {
    required String languageCode,
    required double rate,
  });

  Future<void> stop();

  /// เสียงของภาษา [languageCode] ที่เครื่องมี (ว่าง = เครื่องไม่บอก)
  Future<List<TtsVoice>> voices(String languageCode);
}

/// เสียงอ่านจริงของเครื่องผ่าน flutter_tts (ทำงานในเครื่อง ไม่ส่งข้อความออก)
///
/// ทุกการเรียกไปยังเครื่องมีเวลาจำกัด เพราะ flutter_tts บน Android จะรอ
/// ไม่มีกำหนดเมื่อเครื่องไม่มี TTS engine หรือ engine เริ่มทำงานไม่สำเร็จ
/// และไม่ปลด `speak()` เมื่อ engine แจ้งข้อผิดพลาด จึงรอผลจาก handler เอง
class DeviceTtsService implements TtsService {
  DeviceTtsService({
    FlutterTts? tts,
    this.preferredVoice,
    this.pitch,
    @visibleForTesting this.callTimeout = const Duration(seconds: 4),
    @visibleForTesting this.startTimeout = const Duration(seconds: 8),
  }) : _tts = tts ?? FlutterTts();

  /// engine ของ Google (Speech Services by Google) ซึ่งมีเสียงไทย
  static const googleEngine = 'com.google.android.tts';

  /// ชื่อเสียงที่ผู้ใช้เลือกของภาษานั้น (null = เลือกเสียงที่ดีที่สุดในเครื่องให้)
  final String? Function(String languageCode)? preferredVoice;

  /// โทนเสียงจากการตั้งค่า (1.0 = ปกติ)
  final double Function()? pitch;

  final FlutterTts _tts;
  final Duration callTimeout;

  /// ถ้าสั่งพูดแล้วเครื่องไม่เริ่มพูดภายในเวลานี้ ถือว่าล้มเหลว
  final Duration startTimeout;

  /// ภาษาที่ตรวจแล้วว่าพูดได้ (จำเฉพาะผลบวก ผลลบตรวจใหม่ทุกครั้ง
  /// เพราะผู้ใช้อาจติดตั้งเสียงระหว่างที่แอปเปิดอยู่)
  final Set<String> _ready = {};

  /// ภาษาที่ engine บอกว่ารองรับแต่ยังไม่ได้ติดตั้งข้อมูลเสียงในเครื่อง
  final Set<String> _unsure = {};
  bool _handlersSet = false;
  bool _triedGoogleEngine = false;
  String? _currentLocale;
  String? _currentVoice;
  Completer<SpeakOutcome>? _utterance;
  bool _started = false;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  /// เรียกเครื่องโดยจำกัดเวลา คืน null เมื่อเกิดข้อผิดพลาดหรือหมดเวลา
  Future<Object?> _call(Future<dynamic> Function() call) async {
    try {
      return await call().timeout(callTimeout);
    } catch (_) {
      return null;
    }
  }

  void _finish(SpeakOutcome outcome) {
    final pending = _utterance;
    if (pending != null && !pending.isCompleted) pending.complete(outcome);
  }

  Future<void> _setUp() async {
    if (_handlersSet) return;
    _handlersSet = true;
    _tts
      ..setStartHandler(() => _started = true)
      ..setCompletionHandler(() => _finish(SpeakOutcome.spoken))
      // ถูกหยุดกลางคัน (ผู้ใช้กดหยุดหรือสั่งพูดใหม่) ไม่ใช่ข้อผิดพลาด
      ..setCancelHandler(() => _finish(SpeakOutcome.spoken))
      ..setErrorHandler((_) => _finish(SpeakOutcome.failed));
    // รอผลเองผ่าน handler: ถ้าให้ plugin รอ speak() จะค้างเมื่อ engine แจ้งข้อผิดพลาด
    await _call(() => _tts.awaitSpeakCompletion(false));
    await _call(() => _tts.setVolume(1.0));
  }

  /// รายชื่อ engine ที่ติดตั้ง (Android) หรือ null ถ้าถามเครื่องไม่ได้
  Future<List<String>?> _engines() async {
    final engines = await _call(() => _tts.getEngines);
    if (engines is! List) return null;
    return [for (final e in engines) e.toString()];
  }

  Future<bool> _languageAvailable(String locale) async =>
      await _call(() => _tts.isLanguageAvailable(locale)) == true;

  /// ตรวจว่าเครื่องพูดภาษา [locale] ได้หรือไม่ คืน null ถ้าพร้อม
  Future<SpeakOutcome?> _checkVoice(String locale) async {
    if (_ready.contains(locale)) return null;
    if (_isAndroid) {
      final engines = await _engines();
      if (engines == null || engines.isEmpty) return SpeakOutcome.noEngine;
      var available = await _languageAvailable(locale);
      // engine เริ่มต้นไม่มีภาษานี้ แต่เครื่องมี Google TTS: ลองสลับไปใช้
      if (!available && !_triedGoogleEngine && engines.contains(googleEngine)) {
        _triedGoogleEngine = true;
        await _call(() => _tts.setEngine(googleEngine));
        _currentLocale = null;
        _currentVoice = null;
        available = await _languageAvailable(locale);
      }
      if (!available) return SpeakOutcome.missingVoice;
      // ภาษา "รองรับ" แต่อาจยังไม่ได้ดาวน์โหลดข้อมูลเสียง (หรือมีแค่เสียงออนไลน์)
      // ยังลองพูดดู ถ้าไม่มีเสียงออกค่อยบอกว่าขาดเสียงภาษานี้
      if (await _call(() => _tts.isLanguageInstalled(locale)) != true) {
        _unsure.add(locale);
        return null;
      }
      _unsure.remove(locale);
    } else if (!await _languageAvailable(locale)) {
      return SpeakOutcome.missingVoice;
    }
    _ready.add(locale);
    return null;
  }

  /// เวลาสูงสุดที่ยอมรอให้พูดจบ (ประมาณจากความยาวข้อความและความเร็ว)
  Duration _maxDuration(String text, double rate) {
    final speed = rate <= 0.1 ? 0.2 : rate * 2; // 0.5 = ความเร็วปกติ
    final ms = 4000 + text.length * 150 / speed;
    return Duration(milliseconds: ms.clamp(4000, 90000).round());
  }

  @override
  Future<SpeakOutcome> speak(
    String text, {
    required String languageCode,
    required double rate,
  }) async {
    final locale = ttsLocaleFor(languageCode);
    // stop() เพิ่มลำดับทันที จึงจำลำดับของคำสั่งนี้ไว้ก่อนรอเครื่อง
    final stopping = stop();
    final turn = _turn;
    // มีคำสั่งใหม่หรือสั่งหยุดระหว่างเตรียมเสียง: เลิกเงียบ ๆ ไม่พูดซ้อน
    bool replaced() => turn != _turn;
    await stopping;
    if (replaced()) return SpeakOutcome.spoken;
    await _setUp();
    if (replaced()) return SpeakOutcome.spoken;

    final problem = await _checkVoice(locale);
    if (replaced()) return SpeakOutcome.spoken;
    if (problem != null) return problem;

    if (_currentLocale != locale) {
      // ระหว่างรอ ถือว่าไม่รู้ภาษาปัจจุบัน คำสั่งที่ซ้อนเข้ามาจะตั้งภาษาเอง
      _currentLocale = null;
      final set = await _call(() => _tts.setLanguage(locale));
      // Android คืน 1 เมื่อสำเร็จ iOS คืน 1 หรือ null
      if (set == 0) {
        _ready.remove(locale);
        return SpeakOutcome.missingVoice;
      }
      _currentLocale = locale;
      _currentVoice = null;
      if (replaced()) return SpeakOutcome.spoken;
    }
    final available = await voices(languageCode);
    final wanted = preferredVoice?.call(languageCode);
    final best = TtsVoice.bestOffline(available);
    final voice = available.where((v) => v.name == wanted).firstOrNull ?? best;
    if (replaced()) return SpeakOutcome.spoken;
    await _useVoice(voice);
    if (replaced()) return SpeakOutcome.spoken;
    await _call(() => _tts.setPitch(pitch?.call() ?? 1.0));
    await _call(() => _tts.setSpeechRate(rate.clamp(0.0, 1.0)));
    // ตั้งเสียงดังสุดทุกครั้ง เผื่อ engine ถูกสร้างใหม่ (เช่น หลังสลับ engine)
    await _call(() => _tts.setVolume(1.0));

    if (replaced()) return SpeakOutcome.spoken;
    var outcome = await _utter(text, rate);
    // เสียงที่ใช้เน็ตพูดไม่ออก (เช่น ไม่มีสัญญาณ): เปลี่ยนไปใช้เสียงในเครื่อง
    if (outcome == SpeakOutcome.failed &&
        !replaced() &&
        voice != null &&
        voice.needsNetwork &&
        best != null) {
      await _call(_tts.stop);
      await _useVoice(best);
      if (replaced()) return SpeakOutcome.spoken;
      outcome = await _utter(text, rate);
    }
    // ถูกแทนที่แล้ว: สถานะและเสียงเป็นของคำสั่งใหม่
    if (replaced()) return SpeakOutcome.spoken;
    if (outcome == SpeakOutcome.failed) {
      // ให้ตรวจเครื่องใหม่ครั้งหน้า และไม่ให้คำสั่งที่ค้างพูดขึ้นมาทีหลัง
      _ready.remove(locale);
      await _call(_tts.stop);
      if (_unsure.contains(locale)) return SpeakOutcome.missingVoice;
    } else if (_started) {
      _unsure.remove(locale);
      _ready.add(locale);
    }
    return outcome;
  }

  @override
  Future<List<TtsVoice>> voices(String languageCode) async {
    final raw = await _call(() => _tts.getVoices);
    if (raw is! List) return const [];
    final all = [
      for (final v in raw)
        if (TtsVoice.tryParse(v) case final voice?
            when voice.locale.toLowerCase().replaceAll('_', '-') ==
                ttsLocaleFor(languageCode).toLowerCase())
          voice,
    ];
    // เรียงตามชื่อ ให้ "เสียงที่ 1, 2, …" เป็นเสียงเดิมทุกครั้ง
    return all..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> _useVoice(TtsVoice? voice) async {
    if (voice == null || voice.name == _currentVoice) return;
    _currentVoice = null;
    await _call(
      () => _tts.setVoice({
        'name': voice.name,
        'locale': voice.locale,
        'identifier': ?voice.identifier,
      }),
    );
    _currentVoice = voice.name;
  }

  /// ลำดับของคำสั่งพูด (เพิ่มเมื่อพูดใหม่หรือสั่งหยุด)
  int _turn = 0;

  /// สั่งพูดหนึ่งครั้งแล้วรอจนจบ
  Future<SpeakOutcome> _utter(String text, double rate) async {
    final utterance = _utterance = Completer<SpeakOutcome>();
    _started = false;
    final queued = await _call(() => _tts.speak(text));
    // จบเฉพาะคำสั่งนี้ ไม่ใช่คำสั่งใหม่ที่อาจเข้ามาแทนแล้ว
    void fail() {
      if (!utterance.isCompleted) utterance.complete(SpeakOutcome.failed);
    }

    // engine ไม่รับคำสั่ง หรือคำสั่งค้างอยู่ใน plugin
    if (queued != 1) fail();
    final startTimer = Timer(startTimeout, () {
      if (!_started) fail();
    });
    final outcome = await utterance.future.timeout(
      _maxDuration(text, rate),
      // เริ่มพูดแล้วแต่ไม่ได้รับสัญญาณจบ: ถือว่าพูดแล้ว
      onTimeout: () => _started ? SpeakOutcome.spoken : SpeakOutcome.failed,
    );
    startTimer.cancel();
    if (identical(_utterance, utterance)) _utterance = null;
    return outcome;
  }

  @override
  Future<void> stop() async {
    _turn++;
    // การพูดที่ค้างอยู่ถูกยกเลิก ไม่ใช่ข้อผิดพลาด
    _finish(SpeakOutcome.spoken);
    await _call(_tts.stop);
  }
}

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = DeviceTtsService(
    preferredVoice: (lang) => ref.read(settingsProvider).voiceFor(lang),
    pitch: () => ref.read(settingsProvider).speechPitch,
  );
  ref.onDispose(service.stop);
  return service;
});

/// เสียงที่เลือกได้ของแต่ละภาษา (ถามเครื่องใหม่ทุกครั้งที่เปิดหน้าตั้งค่า)
final ttsVoicesProvider = FutureProvider.autoDispose
    .family<List<TtsVoice>, String>(
      (ref, languageCode) => ref.watch(ttsServiceProvider).voices(languageCode),
    );

/// อ่านออกเสียงด้วยความเร็วจากการตั้งค่า
Future<SpeakOutcome> speakWithSettings(
  WidgetRef ref,
  String text, {
  required String languageCode,
}) => ref
    .read(ttsServiceProvider)
    .speak(
      text,
      languageCode: languageCode,
      rate: ref.read(settingsProvider).speechRate,
    );
