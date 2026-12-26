import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'presentation/capture_page.dart';
import 'application/last_result.dart';

/// Screen 05 วิเคราะห์สี
class SmartAnalysisModule extends FeatureModule {
  const SmartAnalysisModule();

  @override
  String get id => 'smart_analysis';

  @override
  String title(AppLocalizations l10n) => l10n.screenAnalyze;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideAnalyze;

  @override
  IconData get icon => Icons.camera_alt_outlined;

  @override
  FeatureGroup get group => FeatureGroup.analyze;

  @override
  String get location => '/analyze';

  @override
  bool get showOnDashboard => true;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const CapturePage(liveColor: true),
    ),
  ];

  @override
  bool get isPrimaryAction => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleAnalyze;

  @override
  List<CameraChoice> get cameraChoices => const [
    CameraChoice(
      icon: Icons.camera_alt_outlined,
      label: _cameraLabel,
      location: '/analyze',
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'analyze_color',
      location: '/analyze',
      keywordsTh: [
        'วิเคราะห์สี',
        'อ่านสี',
        'บอกสี',
        'ดูสี',
        'สีอะไร',
        'ตรวจสี',
        'เช็คสี',
        'เช็กสี',
        'สแกนสี',
        'สแกน',
        'ถ่ายรูป',
        'ถ่ายภาพ',
        'กล้อง',
        'วิเคราะห์',
      ],
      keywordsEn: [
        'analyze color',
        'read color',
        'analyse color',
        'what color',
        'what colour',
        'analyze colour',
        'read colour',
        'identify color',
        'check color',
        'scan',
        'camera',
        'take photo',
        'take a picture',
        'analyze',
      ],
    ),
  ];

  /// กล้องเต็มจอ ไม่แสดง CS Orb
  @override
  bool get showOrb => false;

  @override
  List<OrbShortcut> get orbShortcuts => [
    OrbShortcut(
      id: 'analyze_color',
      icon: Icons.camera_alt_outlined,
      label: (l10n) => l10n.orbShortcutAnalyze,
      location: location,
      order: 10,
    ),
    const OrbShortcut(
      id: 'speak_last',
      icon: Icons.record_voice_over_outlined,
      label: _speakLastLabel,
      action: speakLastResult,
      order: 20,
    ),
  ];
}

String _speakLastLabel(AppLocalizations l10n) => l10n.orbShortcutSpeakLast;

String _cameraLabel(AppLocalizations l10n) => l10n.screenAnalyze;
