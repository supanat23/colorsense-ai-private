import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// สถานะของการฟังเสียงหนึ่งครั้ง
enum SpeechCaptureStatus {
  ok,

  /// เครื่องไม่มีบริการรู้จำเสียง (หรือบริการไม่ตอบกลับ)
  unavailable,

  /// ไม่ได้รับสิทธิ์ไมโครโฟน
  permissionDenied,

  /// ไม่ได้ยินคำพูด หรือจับคำไม่ได้
  noSpeech,

  /// บริการรู้จำเสียงต้องใช้อินเทอร์เน็ตแต่เชื่อมต่อไม่ได้
  network,

  /// บริการรู้จำเสียงของเครื่องไม่รองรับภาษาที่ขอ (และไม่มีภาษาอื่นให้ลองแทน)
  languageUnsupported,
}

/// ผลการฟังหนึ่งครั้ง [transcripts] เรียงจากที่น่าจะถูกที่สุด
class SpeechCapture {
  const SpeechCapture(
    this.status, [
    this.transcripts = const [],
    this.localeId,
    this.fellBack = false,
  ]);

  final SpeechCaptureStatus status;
  final List<String> transcripts;

  /// ภาษาที่ใช้ฟังจริง (รูปแบบของเครื่อง เช่น `th-TH` หรือ `th_TH`)
  final String? localeId;

  /// true = เครื่องไม่มีภาษาที่ต้องการ จึงฟังด้วยภาษาอื่นแทน
  final bool fellBack;

  SpeechCapture withLocale(String? localeId, {required bool fellBack}) =>
      SpeechCapture(status, transcripts, localeId, fellBack);
}

/// รับข้อความที่ได้ยินระหว่างพูด (ยังไม่ใช่ผลสุดท้าย)
typedef SpeechPartialCallback = void Function(String text);

/// รหัสภาษาที่ต้องการของการรู้จำเสียง ตามภาษาของแอป
String speechLocaleFor(String languageCode) =>
    _languageOf(languageCode) == 'th' ? 'th_TH' : 'en_US';

String _languageOf(String localeId) =>
    localeId.trim().toLowerCase().split(RegExp(r'[-_]')).first;

/// รูปแบบเดียวกันสำหรับเทียบ: ตัวพิมพ์เล็ก และใช้ขีดล่าง (`th-TH` = `th_th`)
String canonicalSpeechLocale(String localeId) =>
    localeId.trim().replaceAll('-', '_').toLowerCase();

/// ภาษาที่เลือกใช้ฟัง
class SpeechLocaleChoice {
  const SpeechLocaleChoice(this.localeId, {required this.matched});

  /// รหัสภาษาตามที่เครื่องรายงาน (ส่งให้บริการรู้จำเสียงได้ตรงตัว)
  final String localeId;

  /// false = เครื่องไม่มีภาษาที่ต้องการ ใช้ภาษาอื่นแทน
  final bool matched;

  bool get fellBack => !matched;

  @override
  String toString() => 'SpeechLocaleChoice($localeId, matched: $matched)';
}

/// เลือกภาษาที่ใช้ฟังจากรายการภาษาที่เครื่องรู้จำได้ [available]
///
/// 1. ตรงตัว (ไม่สนขีด/ขีดล่าง และตัวพิมพ์) เช่น `th_TH` = `th-th`
/// 2. ภาษาเดียวกันแต่ต่างประเทศ เช่น `th` หรือ `th-TH-u-nu-thai`
/// 3. ไม่มี: ใช้ภาษาของระบบ แล้วอังกฤษ แล้วภาษาแรกที่มี (matched = false)
///
/// ถ้าเครื่องไม่บอกรายการภาษาเลย ให้ลองภาษาที่ต้องการไปก่อน
SpeechLocaleChoice pickSpeechLocale(
  String languageCode,
  Iterable<String> available, {
  String? systemLocaleId,
}) {
  final preferred = speechLocaleFor(languageCode);
  final ids = [
    for (final id in available)
      if (id.trim().isNotEmpty) id.trim(),
  ];
  if (ids.isEmpty) return SpeechLocaleChoice(preferred, matched: true);

  final wanted = canonicalSpeechLocale(preferred);
  for (final id in ids) {
    if (canonicalSpeechLocale(id) == wanted) {
      return SpeechLocaleChoice(id, matched: true);
    }
  }
  final lang = _languageOf(preferred);
  for (final id in ids) {
    if (_languageOf(id) == lang) return SpeechLocaleChoice(id, matched: true);
  }
  final fallback = fallbackSpeechLocale(
    ids,
    systemLocaleId: systemLocaleId,
    exclude: preferred,
  );
  return SpeechLocaleChoice(fallback ?? ids.first, matched: false);
}

/// ภาษาสำรองเมื่อภาษาที่ต้องการใช้ไม่ได้: ภาษาของระบบ → อังกฤษ → ภาษาแรกที่มี
///
/// ไม่คืนภาษาเดียวกับ [exclude] (คืน null ถ้าไม่มีภาษาอื่นให้ลอง)
String? fallbackSpeechLocale(
  Iterable<String> available, {
  String? systemLocaleId,
  String? exclude,
}) {
  final ids = [
    for (final id in available)
      if (id.trim().isNotEmpty) id.trim(),
  ];
  final excluded = exclude == null ? null : _languageOf(exclude);
  bool usable(String id) => excluded == null || _languageOf(id) != excluded;

  if (systemLocaleId != null && systemLocaleId.trim().isNotEmpty) {
    final system = canonicalSpeechLocale(systemLocaleId);
    for (final id in ids) {
      if (canonicalSpeechLocale(id) == system && usable(id)) return id;
    }
    // เครื่องไม่บอกรายการภาษา แต่รู้ภาษาของระบบ
    if (ids.isEmpty && usable(systemLocaleId)) return systemLocaleId.trim();
  }
  for (final id in ids) {
    if (canonicalSpeechLocale(id) == 'en_us' && usable(id)) return id;
  }
  for (final id in ids) {
    if (_languageOf(id) == 'en' && usable(id)) return id;
  }
  for (final id in ids) {
    if (usable(id)) return id;
  }
  if (ids.isEmpty && excluded != 'en') return 'en_US';
  return null;
}

/// แปลงรหัสข้อผิดพลาดของ speech_to_text เป็นสถานะ
SpeechCaptureStatus speechErrorStatus(String errorMsg) {
  final msg = errorMsg.toLowerCase();
  if (msg.contains('permission')) return SpeechCaptureStatus.permissionDenied;
  if (msg.contains('language')) return SpeechCaptureStatus.languageUnsupported;
  if (msg.contains('network') ||
      msg.contains('server') ||
      msg.contains('too_many')) {
    return SpeechCaptureStatus.network;
  }
  return SpeechCaptureStatus.noSpeech;
}

/// บริการยังไม่พร้อม (เช่น เพิ่งยกเลิกรอบก่อน) ลองใหม่ได้ทันที
bool isRetryableSpeechError(String errorMsg) {
  final msg = errorMsg.toLowerCase();
  return msg.contains('busy') || msg.contains('client');
}

/// ฟังเสียงพูดแล้วแปลงเป็นข้อความ (แยกจาก UI เพื่อใช้ตัวปลอมในเทสต์)
abstract class SpeechInput {
  /// ฟังหนึ่งครั้ง [onPartial] รับข้อความที่ได้ยินระหว่างพูด
  Future<SpeechCapture> listenOnce({
    required String languageCode,
    SpeechPartialCallback? onPartial,
  });

  /// ระดับเสียงขณะฟัง 0.0–1.0 (ใช้วาดแถบคลื่นเสียงของ CS Orb)
  Stream<double> get soundLevels;

  /// หยุดฟัง แล้วใช้คำที่ได้ยินแล้วเป็นผล
  Future<void> stop();

  /// ยกเลิกการฟัง ไม่ใช้ผล
  Future<void> cancel();
}

/// รู้จำเสียงจริงผ่าน speech_to_text
///
/// หมายเหตุ: บางเครื่องรู้จำภาษาไทยได้เฉพาะเมื่อออนไลน์ (ใช้บริการของระบบ)
class DeviceSpeechInput implements SpeechInput {
  final SpeechToText _stt = SpeechToText();
  Completer<SpeechCapture>? _pending;
  final StreamController<double> _levels = StreamController.broadcast();
  SpeechPartialCallback? _onPartial;
  String _lastPartial = '';
  String? _lastError;
  List<String>? _localeIds;
  String? _systemLocaleId;

  // ช่วงของระดับเสียง (dB) ต่างกันตามแพลตฟอร์ม จึงปรับช่วงตามค่าที่พบจริง
  double _minLevel = -2;
  double _maxLevel = 10;

  @override
  Stream<double> get soundLevels => _levels.stream;

  void _onSoundLevel(double level) {
    if (level < _minLevel) _minLevel = level;
    if (level > _maxLevel) _maxLevel = level;
    final range = _maxLevel - _minLevel;
    _levels.add(range <= 0 ? 0 : ((level - _minLevel) / range).clamp(0.0, 1.0));
  }

  void _finish(SpeechCapture capture) {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) pending.complete(capture);
  }

  /// ปิดรอบที่ฟังอยู่ตอนนี้หลัง [delay] (ไม่กระทบรอบถัดไปที่เริ่มทีหลัง)
  void _finishLater(Duration delay) {
    final pending = _pending;
    Future<void>.delayed(delay, () {
      if (identical(pending, _pending)) {
        _finish(_heardOr(SpeechCaptureStatus.noSpeech));
      }
    });
  }

  /// ถ้าได้ยินคำบางส่วนแล้ว ใช้คำนั้นแทนการบอกว่าไม่ได้ยิน
  SpeechCapture _heardOr(SpeechCaptureStatus status) => _lastPartial.isEmpty
      ? SpeechCapture(status)
      : SpeechCapture(SpeechCaptureStatus.ok, [_lastPartial]);

  void _onResult(SpeechRecognitionResult result) {
    final texts = <String>[];
    for (final a in result.alternates) {
      final words = a.recognizedWords.trim();
      if (words.isNotEmpty && !texts.contains(words)) texts.add(words);
    }
    if (!result.finalResult) {
      if (texts.isEmpty) return;
      _lastPartial = texts.first;
      _onPartial?.call(_lastPartial);
      return;
    }
    if (texts.isEmpty) {
      _finish(_heardOr(SpeechCaptureStatus.noSpeech));
      return;
    }
    if (_lastPartial.isNotEmpty && !texts.contains(_lastPartial)) {
      texts.add(_lastPartial);
    }
    _onPartial?.call(texts.first);
    _finish(SpeechCapture(SpeechCaptureStatus.ok, texts));
  }

  void _onError(SpeechRecognitionError error) {
    _lastError = error.errorMsg;
    final status = speechErrorStatus(error.errorMsg);
    _finish(switch (status) {
      SpeechCaptureStatus.noSpeech ||
      SpeechCaptureStatus.network => _heardOr(status),
      _ => SpeechCapture(status),
    });
  }

  void _onStatus(String status) {
    if (status != SpeechToText.doneStatus) return;
    // ผลสุดท้ายมาก่อน "done" เสมอ ถ้ายังไม่มี ให้รอสั้น ๆ แล้วใช้คำที่ได้ยินแล้ว
    _finishLater(const Duration(milliseconds: 500));
  }

  /// คืน null เมื่อพร้อม หรือผลที่บอกสาเหตุเมื่อใช้ไม่ได้
  Future<SpeechCapture?> _initialize() async {
    bool ready;
    try {
      ready = await _stt
          .initialize(onError: _onError, onStatus: _onStatus)
          // บางเครื่อง (เช่น โปรแกรมจำลอง) ไม่มีบริการรู้จำเสียง แล้วไม่ตอบกลับเลย
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      ready = false;
    }
    if (ready) return null;
    var permitted = true;
    try {
      permitted = await _stt.hasPermission.timeout(const Duration(seconds: 3));
    } catch (_) {}
    return SpeechCapture(
      permitted
          ? SpeechCaptureStatus.unavailable
          : SpeechCaptureStatus.permissionDenied,
    );
  }

  Future<List<String>> _availableLocales() async {
    final cached = _localeIds;
    if (cached != null) return cached;
    try {
      final locales = await _stt.locales().timeout(const Duration(seconds: 4));
      final ids = [for (final l in locales) l.localeId];
      _systemLocaleId = (await _stt.systemLocale())?.localeId;
      // จำไว้เฉพาะเมื่อได้รายการจริง (บางครั้งบริการยังไม่พร้อมแล้วคืนว่าง)
      if (ids.isNotEmpty) _localeIds = ids;
      return ids;
    } catch (_) {
      return const [];
    }
  }

  Future<SpeechCapture> _listenWith(String localeId) async {
    final pending = _pending = Completer<SpeechCapture>();
    _lastPartial = '';
    _lastError = null;
    try {
      await _stt.listen(
        onResult: _onResult,
        onSoundLevelChange: _onSoundLevel,
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 10),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
      );
    } catch (_) {
      _finish(const SpeechCapture(SpeechCaptureStatus.unavailable));
    }
    return pending.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        unawaited(_safeCancel());
        return _heardOr(SpeechCaptureStatus.noSpeech);
      },
    );
  }

  @override
  Future<SpeechCapture> listenOnce({
    required String languageCode,
    SpeechPartialCallback? onPartial,
  }) async {
    await cancel();
    _onPartial = onPartial;
    try {
      final failure = await _initialize();
      if (failure != null) return failure;

      final available = await _availableLocales();
      final choice = pickSpeechLocale(
        languageCode,
        available,
        systemLocaleId: _systemLocaleId,
      );
      var localeId = choice.localeId;
      var fellBack = choice.fellBack;
      var capture = await _listenWith(localeId);

      // บริการยังไม่พร้อม (ยกเลิกรอบก่อนเร็วเกินไป) ลองอีกครั้งเดียว
      final error = _lastError;
      if (capture.status != SpeechCaptureStatus.ok &&
          error != null &&
          isRetryableSpeechError(error)) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        capture = await _listenWith(localeId);
      }

      // บริการไม่รองรับภาษานี้ ทั้งที่รายการบอกว่ามี: ลองภาษาสำรองครั้งเดียว
      if (capture.status == SpeechCaptureStatus.languageUnsupported) {
        final fallback = fallbackSpeechLocale(
          available,
          systemLocaleId: _systemLocaleId,
          exclude: localeId,
        );
        if (fallback != null) {
          localeId = fallback;
          fellBack = true;
          capture = await _listenWith(fallback);
        }
      }
      return capture.withLocale(localeId, fellBack: fellBack);
    } finally {
      _onPartial = null;
    }
  }

  Future<void> _safeCancel() async {
    try {
      if (_stt.isListening) await _stt.cancel();
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      // stop() ทำให้บริการส่งผลสุดท้ายของคำที่พูดไปแล้ว
      if (_stt.isListening) await _stt.stop();
    } catch (_) {}
    // บางเครื่องไม่ส่งผลสุดท้ายหลังหยุด ใช้คำที่ได้ยินแล้ว
    _finishLater(const Duration(milliseconds: 1500));
  }

  @override
  Future<void> cancel() async {
    _finish(const SpeechCapture(SpeechCaptureStatus.noSpeech));
    await _safeCancel();
  }
}

final speechInputProvider = Provider<SpeechInput>((ref) {
  final input = DeviceSpeechInput();
  ref.onDispose(input.cancel);
  return input;
});
