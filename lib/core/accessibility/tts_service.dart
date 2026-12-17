import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../storage/settings_store.dart';

/// ผลของการสั่งอ่านออกเสียง
enum SpeakOutcome {
  spoken,

  /// เครื่องไม่มีเสียงอ่านของภาษานี้ (ให้แสดงวิธีติดตั้ง)
  missingVoice,
  failed,
}

/// รหัสภาษาของเสียงอ่าน: th → th-TH, อื่น ๆ → en-US
String ttsLocaleFor(String languageCode) =>
    languageCode == 'th' ? 'th-TH' : 'en-US';

/// เสียงอ่านข้อความ (แยกจาก UI เพื่อเปลี่ยนเป็นตัวปลอมในเทสต์ได้)
abstract class TtsService {
  /// อ่าน [text] ด้วยภาษา [languageCode] และความเร็ว [rate] (0..1, 0.5 = ปกติ)
  ///
  /// หยุดเสียงที่กำลังอ่านอยู่ก่อนเสมอ
  Future<SpeakOutcome> speak(
    String text, {
    required String languageCode,
    required double rate,
  });

  Future<void> stop();
}

/// เสียงอ่านจริงของเครื่องผ่าน flutter_tts (ทำงานในเครื่อง ไม่ส่งข้อความออก)
class DeviceTtsService implements TtsService {
  final FlutterTts _tts = FlutterTts();
  final Map<String, bool> _available = {};
  String? _currentLocale;

  Future<bool> _isAvailable(String locale) async {
    try {
      if (await _tts.isLanguageAvailable(locale) != true) return false;
      if (defaultTargetPlatform == TargetPlatform.android) {
        // Android: ภาษาอาจ "รองรับ" แต่ยังไม่ได้ดาวน์โหลดข้อมูลเสียง
        return await _tts.isLanguageInstalled(locale) == true;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<SpeakOutcome> speak(
    String text, {
    required String languageCode,
    required double rate,
  }) async {
    final locale = ttsLocaleFor(languageCode);
    final available = _available[locale] ??= await _isAvailable(locale);
    if (!available) return SpeakOutcome.missingVoice;
    try {
      await _tts.stop();
      if (_currentLocale != locale) {
        await _tts.setLanguage(locale);
        _currentLocale = locale;
      }
      await _tts.setSpeechRate(rate.clamp(0.0, 1.0));
      // ให้ speak() จบเมื่อพูดเสร็จ (CS Orb ใช้แสดงสถานะ "กำลังพูด")
      await _tts.awaitSpeakCompletion(true);
      final result = await _tts.speak(text);
      return result == 1 ? SpeakOutcome.spoken : SpeakOutcome.failed;
    } catch (_) {
      return SpeakOutcome.failed;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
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
