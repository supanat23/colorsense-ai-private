import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai/ai_mode.dart';
import '../ai/offline/live_target.dart';
import '../theme/vision_profile.dart';
import '../vision/simulation_matrices.dart';
import '../metrics/metrics_service.dart';
import 'app_settings.dart';

/// อ่าน/เขียนการตั้งค่าลงเครื่องด้วย shared_preferences
///
/// ข้อมูลลับ (เช่น token) ห้ามเก็บที่นี่ ให้ใช้ secure storage
class SettingsStore {
  SettingsStore(this._prefs);

  static Future<SettingsStore> create() async =>
      SettingsStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _language = 'settings.language';
  static const _themeMode = 'settings.themeMode';
  static const _visionProfile = 'settings.visionProfile';
  static const _accent = 'settings.accent';
  static const _gradientTheme = 'settings.gradientTheme';
  static const _fontScale = 'settings.fontScale';
  static const _speechRate = 'settings.speechRate';
  static const _speechPitch = 'settings.speechPitch';
  static const _voiceTh = 'settings.voiceTh';
  static const _voiceEn = 'settings.voiceEn';
  static const _autoSpeak = 'settings.autoSpeak';
  static const _orbVisible = 'settings.orbVisible';
  static const _orbLeft = 'settings.orbLeft';
  static const _orbLift = 'settings.orbLift';
  static const _homeShortcuts = 'settings.homeShortcuts';
  static const _cameraHintSeen = 'settings.cameraHintSeen';
  static const _simulateVision = 'settings.simulateVision';
  static const _simulatedVision = 'settings.simulatedVision';
  static const _simulationSeverity = 'settings.simulationSeverity';
  static const _liveColor = 'settings.liveColor';
  static const _liveSampleSize = 'settings.liveSampleSize';
  static const _liveTrafficLock = 'settings.liveTrafficLock';
  static const _liveTrafficLockVoice = 'settings.liveTrafficLockVoice';
  static const _mangoRipenessModel = 'settings.mangoRipenessModel';
  static const _bananaRipenessModel = 'settings.bananaRipenessModel';
  static const _meatFreshnessModel = 'settings.meatFreshnessModel';
  static const _aiMode = 'settings.aiMode';
  static const _metricsEnabled = 'settings.metricsEnabled';
  static const _metricsConsentAsked = 'settings.metricsConsentAsked';
  static const _onlineImageConsent = 'settings.onlineImageConsent';
  static const _onboardingDone = 'settings.onboardingDone';
  static const _metricsDevice = 'metrics.device';

  static const supportedLanguages = ['th', 'en'];

  static T _enum<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  /// โหลดค่าทั้งหมด ค่าที่ไม่มีหรือผิดรูปแบบใช้ค่าเริ่มต้น
  AppSettings load() {
    const d = AppSettings();
    final lang = _prefs.getString(_language);
    final scale = _prefs.getDouble(_fontScale);
    return AppSettings(
      language: supportedLanguages.contains(lang) ? lang : null,
      themeMode: _enum(
        AppThemeMode.values,
        _prefs.getString(_themeMode),
        d.themeMode,
      ),
      visionProfile: _enum(
        VisionProfile.values,
        _prefs.getString(_visionProfile),
        d.visionProfile,
      ),
      accent: _enum(NormalAccent.values, _prefs.getString(_accent), d.accent),
      gradientTheme: _prefs.getBool(_gradientTheme) ?? d.gradientTheme,
      fontScale: fontScaleOptions.contains(scale) ? scale! : d.fontScale,
      speechRate: (_prefs.getDouble(_speechRate) ?? d.speechRate).clamp(
        0.0,
        1.0,
      ),
      speechPitch: (_prefs.getDouble(_speechPitch) ?? d.speechPitch).clamp(
        minSpeechPitch,
        maxSpeechPitch,
      ),
      voiceTh: _prefs.getString(_voiceTh),
      voiceEn: _prefs.getString(_voiceEn),
      autoSpeak: _prefs.getBool(_autoSpeak) ?? d.autoSpeak,
      orbVisible: _prefs.getBool(_orbVisible) ?? d.orbVisible,
      orbLeft: _prefs.getBool(_orbLeft) ?? d.orbLeft,
      orbLift: _prefs.getDouble(_orbLift) ?? d.orbLift,
      homeShortcuts: _prefs.getStringList(_homeShortcuts) ?? d.homeShortcuts,
      cameraHintSeen: _prefs.getBool(_cameraHintSeen) ?? d.cameraHintSeen,
      simulateVision: _prefs.getBool(_simulateVision) ?? d.simulateVision,
      simulatedVision: _enum(
        simulatedVisionTypes,
        _prefs.getString(_simulatedVision),
        d.simulatedVision,
      ),
      simulationSeverity:
          (_prefs.getInt(_simulationSeverity) ?? d.simulationSeverity).clamp(
            minSimulationSeverity,
            maxSimulationSeverity,
          ),
      liveColor: _prefs.getBool(_liveColor) ?? d.liveColor,
      liveSampleSize: _enum(
        LiveSampleSize.values,
        _prefs.getString(_liveSampleSize),
        d.liveSampleSize,
      ),
      liveTrafficLock: _prefs.getBool(_liveTrafficLock) ?? d.liveTrafficLock,
      liveTrafficLockVoice:
          _prefs.getBool(_liveTrafficLockVoice) ?? d.liveTrafficLockVoice,
      mangoRipenessModel:
          _prefs.getBool(_mangoRipenessModel) ?? d.mangoRipenessModel,
      bananaRipenessModel:
          _prefs.getBool(_bananaRipenessModel) ?? d.bananaRipenessModel,
      meatFreshnessModel:
          _prefs.getBool(_meatFreshnessModel) ?? d.meatFreshnessModel,
      aiMode: _enum(AiMode.values, _prefs.getString(_aiMode), d.aiMode),
      metricsEnabled: _prefs.getBool(_metricsEnabled) ?? d.metricsEnabled,
      metricsConsentAsked:
          _prefs.getBool(_metricsConsentAsked) ?? d.metricsConsentAsked,
      onlineImageConsent:
          _prefs.getBool(_onlineImageConsent) ?? d.onlineImageConsent,
      onboardingDone: _prefs.getBool(_onboardingDone) ?? d.onboardingDone,
    );
  }

  /// ข้อมูลอุปกรณ์แบบหยาบสำหรับสถิติ (JSON) เก็บครั้งเดียว
  String? get metricsDevice => _prefs.getString(_metricsDevice);
  Future<void> setMetricsDevice(String json) =>
      _prefs.setString(_metricsDevice, json);

  /// ลบค่าทั้งหมดของแอปใน key-value storage
  Future<void> clear() => _prefs.clear();

  Future<void> _setOrRemove(String key, String? value) =>
      value == null ? _prefs.remove(key) : _prefs.setString(key, value);

  /// บันทึกค่าทั้งหมด
  Future<void> save(AppSettings s) async {
    await _setOrRemove(_language, s.language);
    await _prefs.setString(_themeMode, s.themeMode.name);
    await _prefs.setString(_visionProfile, s.visionProfile.name);
    await _prefs.setString(_accent, s.accent.name);
    await _prefs.setBool(_gradientTheme, s.gradientTheme);
    await _prefs.setDouble(_fontScale, s.fontScale);
    await _prefs.setDouble(_speechRate, s.speechRate);
    await _prefs.setDouble(_speechPitch, s.speechPitch);
    await _setOrRemove(_voiceTh, s.voiceTh);
    await _setOrRemove(_voiceEn, s.voiceEn);
    await _prefs.setBool(_autoSpeak, s.autoSpeak);
    await _prefs.setBool(_orbVisible, s.orbVisible);
    await _prefs.setBool(_orbLeft, s.orbLeft);
    await _prefs.setDouble(_orbLift, s.orbLift);
    await _prefs.setStringList(_homeShortcuts, s.homeShortcuts);
    await _prefs.setBool(_cameraHintSeen, s.cameraHintSeen);
    await _prefs.setBool(_simulateVision, s.simulateVision);
    await _prefs.setString(_simulatedVision, s.simulatedVision.name);
    await _prefs.setInt(_simulationSeverity, s.simulationSeverity);
    await _prefs.setBool(_liveColor, s.liveColor);
    await _prefs.setString(_liveSampleSize, s.liveSampleSize.name);
    await _prefs.setBool(_liveTrafficLock, s.liveTrafficLock);
    await _prefs.setBool(_liveTrafficLockVoice, s.liveTrafficLockVoice);
    await _prefs.setBool(_mangoRipenessModel, s.mangoRipenessModel);
    await _prefs.setBool(_bananaRipenessModel, s.bananaRipenessModel);
    await _prefs.setBool(_meatFreshnessModel, s.meatFreshnessModel);
    await _prefs.setString(_aiMode, s.aiMode.name);
    await _prefs.setBool(_metricsEnabled, s.metricsEnabled);
    await _prefs.setBool(_metricsConsentAsked, s.metricsConsentAsked);
    await _prefs.setBool(_onlineImageConsent, s.onlineImageConsent);
    await _prefs.setBool(_onboardingDone, s.onboardingDone);
  }
}

/// ต้อง override ใน ProviderScope ด้วย SettingsStore ที่สร้างแล้ว (ดู main.dart)
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('ต้อง override settingsStoreProvider'),
);

/// การตั้งค่าปัจจุบัน ทุกการเปลี่ยนแปลงบันทึกลงเครื่องทันที
final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsStoreProvider).load();

  Future<void> update(AppSettings Function(AppSettings s) change) async {
    state = change(state);
    await ref.read(settingsStoreProvider).save(state);
  }

  /// ลบการตั้งค่าทั้งหมดในเครื่อง แล้วกลับเป็นค่าเริ่มต้น (รวมถึงต้องทำ onboarding ใหม่)
  Future<void> resetToDefaults() async {
    await ref.read(settingsStoreProvider).clear();
    state = const AppSettings();
  }

  Future<void> setLanguage(String? code) =>
      update((s) => s.copyWith(language: code));
  Future<void> setThemeMode(AppThemeMode m) =>
      update((s) => s.copyWith(themeMode: m));
  Future<void> setVisionProfile(VisionProfile p) async {
    final changed = p != state.visionProfile;
    await update((s) => s.copyWith(visionProfile: p));
    if (changed) {
      await ref
          .read(metricsServiceProvider)
          .logEvent(MetricsEvent.profileChange);
    }
  }

  Future<void> setAccent(NormalAccent a) =>
      update((s) => s.copyWith(accent: a));
  Future<void> setGradientTheme(bool v) =>
      update((s) => s.copyWith(gradientTheme: v));
  Future<void> setFontScale(double v) =>
      update((s) => s.copyWith(fontScale: v));
  Future<void> setSpeechRate(double v) =>
      update((s) => s.copyWith(speechRate: v));
  Future<void> setSpeechPitch(double v) =>
      update((s) => s.copyWith(speechPitch: v));

  /// เลือกเสียงอ่านของภาษา [languageCode] (null = อัตโนมัติ)
  Future<void> setVoice(String languageCode, String? name) => update(
    (s) => languageCode == 'th'
        ? s.copyWith(voiceTh: name)
        : s.copyWith(voiceEn: name),
  );
  Future<void> setAutoSpeak(bool v) => update((s) => s.copyWith(autoSpeak: v));
  Future<void> setOrbVisible(bool v) =>
      update((s) => s.copyWith(orbVisible: v));
  Future<void> setOrbPlace({required bool left, required double lift}) =>
      update((s) => s.copyWith(orbLeft: left, orbLift: lift));
  Future<void> setHomeShortcuts(List<String> ids) =>
      update((s) => s.copyWith(homeShortcuts: List.unmodifiable(ids)));
  Future<void> setCameraHintSeen() =>
      update((s) => s.copyWith(cameraHintSeen: true));
  Future<void> setSimulateVision(bool v) =>
      update((s) => s.copyWith(simulateVision: v));
  Future<void> setSimulatedVision(VisionProfile v) =>
      update((s) => s.copyWith(simulatedVision: v));
  Future<void> setSimulationSeverity(int v) =>
      update((s) => s.copyWith(simulationSeverity: v));
  Future<void> setLiveColor(bool v) => update((s) => s.copyWith(liveColor: v));
  Future<void> setLiveSampleSize(LiveSampleSize v) =>
      update((s) => s.copyWith(liveSampleSize: v));
  Future<void> setLiveTrafficLock(bool v) =>
      update((s) => s.copyWith(liveTrafficLock: v));
  Future<void> setLiveTrafficLockVoice(bool v) =>
      update((s) => s.copyWith(liveTrafficLockVoice: v));
  Future<void> setMangoRipenessModel(bool v) =>
      update((s) => s.copyWith(mangoRipenessModel: v));
  Future<void> setBananaRipenessModel(bool v) =>
      update((s) => s.copyWith(bananaRipenessModel: v));
  Future<void> setMeatFreshnessModel(bool v) =>
      update((s) => s.copyWith(meatFreshnessModel: v));
  Future<void> setAiMode(AiMode m) => update((s) => s.copyWith(aiMode: m));

  /// คำตอบของหน้าขอความยินยอมส่งภาพ: ปฏิเสธ = กลับไปใช้ออฟไลน์
  /// (เลือกออนไลน์ใหม่ในตั้งค่าได้ภายหลัง แล้วจะถามอีกครั้งก่อนส่งภาพ)
  Future<void> setOnlineImageConsent(bool allow) => update(
    (s) => allow
        ? s.copyWith(onlineImageConsent: true)
        : s.copyWith(onlineImageConsent: false, aiMode: AiMode.offline),
  );
  Future<void> setMetricsEnabled(bool v) =>
      update((s) => s.copyWith(metricsEnabled: v, metricsConsentAsked: true));
  Future<void> setOnboardingDone(bool v) =>
      update((s) => s.copyWith(onboardingDone: v));
}
