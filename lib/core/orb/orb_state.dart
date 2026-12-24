import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../accessibility/tts_service.dart';
import '../device/network_status.dart';
import '../storage/settings_store.dart';

/// สถานะที่ CS Orb แสดง
enum OrbState { idle, listening, processing, speaking, offline, error }

/// งานที่ Orb กำลังทำ (สถานะชั่วคราว) พร้อมข้อความที่แสดงข้าง Orb
@immutable
class OrbActivity {
  const OrbActivity([this.state, this.message]);

  /// null = ไม่มีงาน (แสดง idle หรือ offline ตามเครือข่าย)
  final OrbState? state;
  final String? message;
}

class OrbActivityNotifier extends Notifier<OrbActivity> {
  Timer? _reset;

  @override
  OrbActivity build() {
    ref.onDispose(() => _reset?.cancel());
    return const OrbActivity();
  }

  /// ตั้งสถานะไว้จนกว่าจะเปลี่ยน
  void set(OrbState? state, {String? message}) {
    _reset?.cancel();
    this.state = OrbActivity(state, message);
  }

  /// แสดงสถานะ/ข้อความชั่วครู่ แล้วกลับเป็นปกติ
  void flash(
    OrbState? state,
    String message, {
    Duration duration = const Duration(seconds: 6),
  }) {
    set(state, message: message);
    _reset = Timer(duration, clear);
  }

  void clear() => set(null);
}

final orbActivityProvider = NotifierProvider<OrbActivityNotifier, OrbActivity>(
  OrbActivityNotifier.new,
);

/// สถานะที่ Orb แสดงจริง: งานชั่วคราวมาก่อน ไม่มีงานแล้วไม่มีเครือข่าย = offline
OrbState resolveOrbState({required OrbState? activity, required bool online}) =>
    activity ?? (online ? OrbState.idle : OrbState.offline);

final orbStateProvider = Provider<OrbState>((ref) {
  final activity = ref.watch(orbActivityProvider).state;
  // ระหว่างตรวจเครือข่าย ถือว่าออนไลน์ เพื่อไม่ให้แสดง offline ผิด
  final online = ref.watch(isOnlineProvider).value ?? true;
  return resolveOrbState(activity: activity, online: online);
});

/// ลำดับคำสั่งพูดล่าสุด (คำสั่งเก่าที่ถูกแทนที่ต้องไม่ล้างสถานะของคำสั่งใหม่)
int _speakTurn = 0;

/// พูดข้อความพร้อมแสดงสถานะ "กำลังพูด" บน Orb
Future<SpeakOutcome> orbSpeak(
  WidgetRef ref,
  String text, {
  required String languageCode,
}) async {
  final orb = ref.read(orbActivityProvider.notifier);
  final turn = ++_speakTurn;
  orb.set(OrbState.speaking);
  try {
    return await ref
        .read(ttsServiceProvider)
        .speak(
          text,
          languageCode: languageCode,
          rate: ref.read(settingsProvider).speechRate,
        );
  } finally {
    if (turn == _speakTurn &&
        ref.read(orbActivityProvider).state == OrbState.speaking) {
      orb.clear();
    }
  }
}
