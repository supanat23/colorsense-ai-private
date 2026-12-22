import 'package:material_ui/material_ui.dart';

import '../ai/ai_mode.dart';
import '../ai/offline/live_target.dart';
import '../theme/vision_profile.dart';

/// ขนาดตัวอักษรที่เลือกได้
const List<double> fontScaleOptions = [1.0, 1.3, 1.6];

/// โมเดลประเมินความสดเนื้อสัตว์ที่ผู้ใช้เลือกในการ์ดหน้าผลเนื้อสัตว์
enum MeatModelKind { beef, chickenPork }

/// ค่าการตั้งค่าทั้งหมดของแอป (เก็บด้วย SettingsStore)
@immutable
class AppSettings {
  const AppSettings({
    this.language,
    this.themeMode = AppThemeMode.system,
    this.visionProfile = VisionProfile.normal,
    this.accent = NormalAccent.purple,
    this.gradientTheme = false,
    this.fontScale = 1.0,
    this.speechRate = 0.5,
    this.autoSpeak = true,
    this.liveColor = true,
    this.liveSampleSize = LiveSampleSize.medium,
    this.liveTrafficLock = false,
    this.liveTrafficLockVoice = true,
    this.mangoRipenessModel = true,
    this.bananaRipenessModel = true,
    this.meatFreshnessModel = true,
    this.meatModelKind = MeatModelKind.chickenPork,
    this.aiMode = AiMode.offline,
    this.metricsEnabled = false,
    this.metricsConsentAsked = false,
    this.onlineImageConsent = false,
    this.onboardingDone = false,
  });

  /// รหัสภาษา `th` หรือ `en` (null = ตามภาษาของเครื่อง)
  final String? language;
  final AppThemeMode themeMode;
  final VisionProfile visionProfile;
  final NormalAccent accent;

  /// ธีมทดลองไล่สี (สีไล่ตาม Vision Profile และโหมดสว่าง/มืด)
  final bool gradientTheme;
  final double fontScale;

  /// ความเร็วเสียงอ่าน 0.0 ถึง 1.0
  final double speechRate;

  /// อ่านผลวิเคราะห์ออกเสียงอัตโนมัติ
  final bool autoSpeak;

  /// โหมดสีสด: บอกชื่อสีและ ColorSym ของจุดเล็งบนหน้ากล้องโดยไม่ต้องถ่าย
  final bool liveColor;

  /// ขนาดกรอบวัดสีของโหมดสีสด (เล็ก/กลาง/ใหญ่)
  final LiveSampleSize liveSampleSize;

  /// ฟีเจอร์ทดลอง: ล็อกไฟจราจรที่กำลังติดบนภาพสดของหน้าจราจรโดยไม่ต้องถ่าย
  /// (ค่าเริ่มต้นปิด)
  final bool liveTrafficLock;

  /// ประกาศไฟที่ล็อกได้ด้วยเสียง (สวิตช์ย่อยของ [liveTrafficLock])
  final bool liveTrafficLockVoice;

  /// ฟีเจอร์ทดลอง: การ์ดประเมินความสุกมะม่วงด้วยโมเดล AI ในหน้าผลมะม่วง
  /// (ค่าเริ่มต้นเปิด)
  final bool mangoRipenessModel;

  /// ฟีเจอร์ทดลอง: ใช้โมเดล AI เป็นผลหลักของหน้าผลกล้วย (ปิด = ใช้กฎสีเดิม)
  /// (ค่าเริ่มต้นเปิด เหมือนการ์ดมะม่วง)
  final bool bananaRipenessModel;

  /// ฟีเจอร์ทดลอง: การ์ดประเมินความสดเนื้อสัตว์ด้วยโมเดล AI ในหน้าผลเนื้อสัตว์
  /// (ค่าเริ่มต้นเปิด เหมือนการ์ดมะม่วง)
  final bool meatFreshnessModel;

  /// โมเดลที่เลือกล่าสุดในการ์ดเนื้อสัตว์ (เนื้อวัว หรือ เนื้อไก่/หมู)
  /// ค่าเริ่มต้น เนื้อไก่/หมู เพราะหน้าผลเนื้อสัตว์ตอนนี้มีเฉพาะเนื้อหมู
  final MeatModelKind meatModelKind;
  final AiMode aiMode;
  final bool metricsEnabled;

  /// ถามความยินยอมเก็บสถิติแล้วหรือยัง (ถามครั้งแรกครั้งเดียว)
  final bool metricsConsentAsked;

  /// ผู้ใช้อนุญาตให้ส่งภาพไปวิเคราะห์ออนไลน์แล้ว (ถามตอนจะส่งภาพครั้งแรก)
  final bool onlineImageConsent;
  final bool onboardingDone;

  static const Object _keep = Object();

  AppSettings copyWith({
    Object? language = _keep,
    AppThemeMode? themeMode,
    VisionProfile? visionProfile,
    NormalAccent? accent,
    bool? gradientTheme,
    double? fontScale,
    double? speechRate,
    bool? autoSpeak,
    bool? liveColor,
    LiveSampleSize? liveSampleSize,
    bool? liveTrafficLock,
    bool? liveTrafficLockVoice,
    bool? mangoRipenessModel,
    bool? bananaRipenessModel,
    bool? meatFreshnessModel,
    MeatModelKind? meatModelKind,
    AiMode? aiMode,
    bool? metricsEnabled,
    bool? metricsConsentAsked,
    bool? onlineImageConsent,
    bool? onboardingDone,
  }) {
    return AppSettings(
      language: identical(language, _keep)
          ? this.language
          : language as String?,
      themeMode: themeMode ?? this.themeMode,
      visionProfile: visionProfile ?? this.visionProfile,
      accent: accent ?? this.accent,
      gradientTheme: gradientTheme ?? this.gradientTheme,
      fontScale: fontScale ?? this.fontScale,
      speechRate: speechRate ?? this.speechRate,
      autoSpeak: autoSpeak ?? this.autoSpeak,
      liveColor: liveColor ?? this.liveColor,
      liveSampleSize: liveSampleSize ?? this.liveSampleSize,
      liveTrafficLock: liveTrafficLock ?? this.liveTrafficLock,
      liveTrafficLockVoice: liveTrafficLockVoice ?? this.liveTrafficLockVoice,
      mangoRipenessModel: mangoRipenessModel ?? this.mangoRipenessModel,
      bananaRipenessModel: bananaRipenessModel ?? this.bananaRipenessModel,
      meatFreshnessModel: meatFreshnessModel ?? this.meatFreshnessModel,
      meatModelKind: meatModelKind ?? this.meatModelKind,
      aiMode: aiMode ?? this.aiMode,
      metricsEnabled: metricsEnabled ?? this.metricsEnabled,
      metricsConsentAsked: metricsConsentAsked ?? this.metricsConsentAsked,
      onlineImageConsent: onlineImageConsent ?? this.onlineImageConsent,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.visionProfile == visionProfile &&
      other.accent == accent &&
      other.gradientTheme == gradientTheme &&
      other.fontScale == fontScale &&
      other.speechRate == speechRate &&
      other.autoSpeak == autoSpeak &&
      other.liveColor == liveColor &&
      other.liveSampleSize == liveSampleSize &&
      other.liveTrafficLock == liveTrafficLock &&
      other.liveTrafficLockVoice == liveTrafficLockVoice &&
      other.mangoRipenessModel == mangoRipenessModel &&
      other.bananaRipenessModel == bananaRipenessModel &&
      other.meatFreshnessModel == meatFreshnessModel &&
      other.meatModelKind == meatModelKind &&
      other.aiMode == aiMode &&
      other.metricsEnabled == metricsEnabled &&
      other.metricsConsentAsked == metricsConsentAsked &&
      other.onlineImageConsent == onlineImageConsent &&
      other.onboardingDone == onboardingDone;

  @override
  int get hashCode => Object.hashAll([
    language,
    themeMode,
    visionProfile,
    accent,
    gradientTheme,
    fontScale,
    speechRate,
    autoSpeak,
    liveColor,
    liveSampleSize,
    liveTrafficLock,
    liveTrafficLockVoice,
    mangoRipenessModel,
    bananaRipenessModel,
    meatFreshnessModel,
    meatModelKind,
    aiMode,
    metricsEnabled,
    metricsConsentAsked,
    onlineImageConsent,
    onboardingDone,
  ]);
}
