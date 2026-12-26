import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../ai/ai_mode.dart';
import '../ai/offline/live_target.dart';
import '../theme/vision_profile.dart';
import '../vision/simulation_matrices.dart';

/// ขนาดตัวอักษรที่เลือกได้
const List<double> fontScaleOptions = [1.0, 1.3, 1.6];

/// ปุ่มลัดเริ่มต้นบนหน้าหลัก (id ของ FeatureModule) จำนวนนี้คือจำนวนช่อง
const List<String> defaultHomeShortcuts = ['food', 'fashion', 'traffic'];

/// ช่วงโทนเสียงอ่านที่ปรับได้
const double minSpeechPitch = 0.7;
const double maxSpeechPitch = 1.3;

/// โมเดลประเมินความสดเนื้อสัตว์ (หน้าเนื้อหมู/ไก่ ใช้ chickenPork, หน้าเนื้อวัว ใช้ beef)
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
    this.speechPitch = 1.0,
    this.voiceTh,
    this.voiceEn,
    this.autoSpeak = true,
    this.orbVisible = true,
    this.orbLeft = false,
    this.orbLift = 0,
    this.homeShortcuts = defaultHomeShortcuts,
    this.cameraHintSeen = false,
    this.simulateVision = false,
    this.simulatedVision = VisionProfile.deuteranopia,
    this.simulationSeverity = maxSimulationSeverity,
    this.liveColor = true,
    this.liveSampleSize = LiveSampleSize.medium,
    this.liveTrafficLock = false,
    this.liveTrafficLockVoice = true,
    this.mangoRipenessModel = true,
    this.bananaRipenessModel = true,
    this.meatFreshnessModel = true,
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

  /// โทนเสียงอ่าน [minSpeechPitch] (ทุ้ม) ถึง [maxSpeechPitch] (แหลม) 1.0 = ปกติ
  final double speechPitch;

  /// ชื่อเสียงที่ผู้ใช้เลือกของแต่ละภาษา (null = เลือกให้อัตโนมัติ)
  final String? voiceTh;
  final String? voiceEn;

  String? voiceFor(String languageCode) =>
      languageCode == 'th' ? voiceTh : voiceEn;

  /// อ่านผลวิเคราะห์ออกเสียงอัตโนมัติ
  final bool autoSpeak;

  /// แสดงน้องหมึก (CS Orb) ลอยบนหน้าจอ
  final bool orbVisible;

  /// ตำแหน่งที่ลากน้องหมึกไปวาง: ขอบซ้าย และความสูงจากตำแหน่งปกติ (dp)
  final bool orbLeft;
  final double orbLift;

  /// ปุ่มลัดบนหน้าหลักที่ผู้ใช้เลือก เรียงตามช่อง
  final List<String> homeShortcuts;

  /// เห็นคำแนะนำ "กดค้างที่ปุ่มกล้อง" แล้ว (แสดงครั้งแรกครั้งเดียว)
  final bool cameraHintSeen;

  /// จำลองมุมมองตาบอดสีบนภาพกล้องและรูปถ่าย (เฉพาะการแสดงผล
  /// ไม่มีผลกับค่าสี ชื่อสี หรือโมเดล และแยกจากชุดสีของ [visionProfile])
  final bool simulateVision;

  /// ประเภทที่จำลอง (หนึ่งใน [simulatedVisionTypes])
  final VisionProfile simulatedVision;

  /// ความรุนแรงที่จำลอง [minSimulationSeverity] ถึง [maxSimulationSeverity]
  final int simulationSeverity;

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
    double? speechPitch,
    Object? voiceTh = _keep,
    Object? voiceEn = _keep,
    bool? autoSpeak,
    bool? orbVisible,
    bool? orbLeft,
    double? orbLift,
    List<String>? homeShortcuts,
    bool? cameraHintSeen,
    bool? simulateVision,
    VisionProfile? simulatedVision,
    int? simulationSeverity,
    bool? liveColor,
    LiveSampleSize? liveSampleSize,
    bool? liveTrafficLock,
    bool? liveTrafficLockVoice,
    bool? mangoRipenessModel,
    bool? bananaRipenessModel,
    bool? meatFreshnessModel,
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
      speechPitch: speechPitch ?? this.speechPitch,
      voiceTh: identical(voiceTh, _keep) ? this.voiceTh : voiceTh as String?,
      voiceEn: identical(voiceEn, _keep) ? this.voiceEn : voiceEn as String?,
      autoSpeak: autoSpeak ?? this.autoSpeak,
      orbVisible: orbVisible ?? this.orbVisible,
      orbLeft: orbLeft ?? this.orbLeft,
      orbLift: orbLift ?? this.orbLift,
      homeShortcuts: homeShortcuts ?? this.homeShortcuts,
      cameraHintSeen: cameraHintSeen ?? this.cameraHintSeen,
      simulateVision: simulateVision ?? this.simulateVision,
      simulatedVision: simulatedVision ?? this.simulatedVision,
      simulationSeverity: simulationSeverity ?? this.simulationSeverity,
      liveColor: liveColor ?? this.liveColor,
      liveSampleSize: liveSampleSize ?? this.liveSampleSize,
      liveTrafficLock: liveTrafficLock ?? this.liveTrafficLock,
      liveTrafficLockVoice: liveTrafficLockVoice ?? this.liveTrafficLockVoice,
      mangoRipenessModel: mangoRipenessModel ?? this.mangoRipenessModel,
      bananaRipenessModel: bananaRipenessModel ?? this.bananaRipenessModel,
      meatFreshnessModel: meatFreshnessModel ?? this.meatFreshnessModel,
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
      other.speechPitch == speechPitch &&
      other.voiceTh == voiceTh &&
      other.voiceEn == voiceEn &&
      other.autoSpeak == autoSpeak &&
      other.orbVisible == orbVisible &&
      other.orbLeft == orbLeft &&
      other.orbLift == orbLift &&
      listEquals(other.homeShortcuts, homeShortcuts) &&
      other.cameraHintSeen == cameraHintSeen &&
      other.simulateVision == simulateVision &&
      other.simulatedVision == simulatedVision &&
      other.simulationSeverity == simulationSeverity &&
      other.liveColor == liveColor &&
      other.liveSampleSize == liveSampleSize &&
      other.liveTrafficLock == liveTrafficLock &&
      other.liveTrafficLockVoice == liveTrafficLockVoice &&
      other.mangoRipenessModel == mangoRipenessModel &&
      other.bananaRipenessModel == bananaRipenessModel &&
      other.meatFreshnessModel == meatFreshnessModel &&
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
    speechPitch,
    voiceTh,
    voiceEn,
    autoSpeak,
    orbVisible,
    orbLeft,
    orbLift,
    Object.hashAll(homeShortcuts),
    cameraHintSeen,
    simulateVision,
    simulatedVision,
    simulationSeverity,
    liveColor,
    liveSampleSize,
    liveTrafficLock,
    liveTrafficLockVoice,
    mangoRipenessModel,
    bananaRipenessModel,
    meatFreshnessModel,
    aiMode,
    metricsEnabled,
    metricsConsentAsked,
    onlineImageConsent,
    onboardingDone,
  ]);
}
