import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// สถานะของการฟังเสียงหนึ่งครั้ง
enum SpeechCaptureStatus {
  ok,

  /// ไม่ได้รับสิทธิ์ไมโครโฟน หรือเครื่องไม่มีบริการรู้จำเสียง
  unavailable,

  /// ไม่ได้ยินคำพูด หรือจับคำไม่ได้
  noSpeech,
}

/// ผลการฟังหนึ่งครั้ง [transcripts] เรียงจากที่น่าจะถูกที่สุด
class SpeechCapture {
  const SpeechCapture(this.status, [this.transcripts = const []]);

  final SpeechCaptureStatus status;
  final List<String> transcripts;
}

/// รหัสภาษาของการรู้จำเสียง
String speechLocaleFor(String languageCode) =>
    languageCode == 'th' ? 'th_TH' : 'en_US';

/// ฟังเสียงพูดแล้วแปลงเป็นข้อความ (แยกจาก UI เพื่อใช้ตัวปลอมในเทสต์)
abstract class SpeechInput {
  Future<SpeechCapture> listenOnce({required String languageCode});

  /// ระดับเสียงขณะฟัง 0.0–1.0 (ใช้วาดแถบคลื่นเสียงของ CS Orb)
  Stream<double> get soundLevels;

  Future<void> cancel();
}

/// รู้จำเสียงจริงผ่าน speech_to_text
///
/// หมายเหตุ: บางเครื่องรู้จำภาษาไทยได้เฉพาะเมื่อออนไลน์ (ใช้บริการของระบบ)
class DeviceSpeechInput implements SpeechInput {
  final SpeechToText _stt = SpeechToText();
  Completer<SpeechCapture>? _pending;
  final StreamController<double> _levels = StreamController.broadcast();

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

  @override
  Future<SpeechCapture> listenOnce({required String languageCode}) async {
    await cancel();
    final pending = _pending = Completer<SpeechCapture>();
    bool ready;
    try {
      ready = await _stt
          .initialize(
            onError: (_) =>
                _finish(const SpeechCapture(SpeechCaptureStatus.noSpeech)),
            onStatus: (status) {
              if (status == SpeechToText.doneStatus) {
                // ถ้าจบโดยไม่มีผลสุดท้าย ถือว่าไม่ได้ยิน
                Future<void>.delayed(const Duration(milliseconds: 300), () {
                  _finish(const SpeechCapture(SpeechCaptureStatus.noSpeech));
                });
              }
            },
          )
          // บางเครื่อง (เช่น โปรแกรมจำลอง) ไม่มีบริการรู้จำเสียง แล้วไม่ตอบกลับเลย
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      ready = false;
    }
    if (!ready) return const SpeechCapture(SpeechCaptureStatus.unavailable);

    try {
      await _stt.listen(
        onResult: (result) {
          if (!result.finalResult) return;
          final texts = [
            for (final a in result.alternates)
              if (a.recognizedWords.trim().isNotEmpty) a.recognizedWords,
          ];
          _finish(
            texts.isEmpty
                ? const SpeechCapture(SpeechCaptureStatus.noSpeech)
                : SpeechCapture(SpeechCaptureStatus.ok, texts),
          );
        },
        onSoundLevelChange: _onSoundLevel,
        listenOptions: SpeechListenOptions(
          localeId: speechLocaleFor(languageCode),
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 3),
          partialResults: false,
          cancelOnError: true,
        ),
      );
    } catch (_) {
      _finish(const SpeechCapture(SpeechCaptureStatus.unavailable));
    }
    return pending.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => const SpeechCapture(SpeechCaptureStatus.noSpeech),
    );
  }

  @override
  Future<void> cancel() async {
    _finish(const SpeechCapture(SpeechCaptureStatus.noSpeech));
    try {
      if (_stt.isListening) await _stt.cancel();
    } catch (_) {}
  }
}

final speechInputProvider = Provider<SpeechInput>((ref) {
  final input = DeviceSpeechInput();
  ref.onDispose(input.cancel);
  return input;
});
