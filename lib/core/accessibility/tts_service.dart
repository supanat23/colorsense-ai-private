import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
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
}

/// เสียงอ่านจริงของเครื่องผ่าน flutter_tts (ทำงานในเครื่อง ไม่ส่งข้อความออก)
///
/// ทุกการเรียกไปยังเครื่องมีเวลาจำกัด เพราะ flutter_tts บน Android จะรอ
/// ไม่มีกำหนดเมื่อเครื่องไม่มี TTS engine หรือ engine เริ่มทำงานไม่สำเร็จ
/// และไม่ปลด `speak()` เมื่อ engine แจ้งข้อผิดพลาด จึงรอผลจาก handler เอง
class DeviceTtsService implements TtsService {
  DeviceTtsService({
    FlutterTts? tts,
    @visibleForTesting this.callTimeout = const Duration(seconds: 4),
    @visibleForTesting this.startTimeout = const Duration(seconds: 8),
  }) : _tts = tts ?? FlutterTts();

  /// engine ของ Google (Speech Services by Google) ซึ่งมีเสียงไทย
  static const googleEngine = 'com.google.android.tts';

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
    await stop();
    await _setUp();

    final problem = await _checkVoice(locale);
    if (problem != null) return problem;

    if (_currentLocale != locale) {
      final set = await _call(() => _tts.setLanguage(locale));
      // Android คืน 1 เมื่อสำเร็จ iOS คืน 1 หรือ null
      if (set == 0) {
        _ready.remove(locale);
        return SpeakOutcome.missingVoice;
      }
      _currentLocale = locale;
    }
    await _call(() => _tts.setSpeechRate(rate.clamp(0.0, 1.0)));
    // ตั้งเสียงดังสุดทุกครั้ง เผื่อ engine ถูกสร้างใหม่ (เช่น หลังสลับ engine)
    await _call(() => _tts.setVolume(1.0));

    final utterance = _utterance = Completer<SpeakOutcome>();
    _started = false;
    final queued = await _call(() => _tts.speak(text));
    if (queued != 1) {
      // engine ไม่รับคำสั่ง หรือคำสั่งค้างอยู่ใน plugin
      _finish(SpeakOutcome.failed);
    }
    final startTimer = Timer(startTimeout, () {
      if (!_started) _finish(SpeakOutcome.failed);
    });
    final outcome = await utterance.future.timeout(
      _maxDuration(text, rate),
      // เริ่มพูดแล้วแต่ไม่ได้รับสัญญาณจบ: ถือว่าพูดแล้ว
      onTimeout: () => _started ? SpeakOutcome.spoken : SpeakOutcome.failed,
    );
    startTimer.cancel();
    if (identical(_utterance, utterance)) _utterance = null;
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
  Future<void> stop() async {
    // การพูดที่ค้างอยู่ถูกยกเลิก ไม่ใช่ข้อผิดพลาด
    _finish(SpeakOutcome.spoken);
    await _call(_tts.stop);
  }
}

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = DeviceTtsService();
  ref.onDispose(service.stop);
  return service;
});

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
