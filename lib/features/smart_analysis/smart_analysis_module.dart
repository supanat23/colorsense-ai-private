import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 05 วิเคราะห์สี (หน้าชั่วคราว)
class SmartAnalysisModule extends PlaceholderFeatureModule {
  const SmartAnalysisModule();

  @override
  String get id => 'smart_analysis';

  @override
  String title(AppLocalizations l10n) => l10n.screenAnalyze;

  @override
  IconData get icon => Icons.camera_alt_outlined;

  @override
  FeatureGroup get group => FeatureGroup.analyze;

  @override
  String get location => '/analyze';

  @override
  bool get showOnDashboard => true;

  @override
  bool get isPrimaryAction => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleAnalyze;

  @override
  List<OrbCommand> get orbCommands => const [
        OrbCommand(
          id: 'analyze_color',
          location: '/analyze',
          keywordsTh: ['วิเคราะห์สี', 'อ่านสี'],
          keywordsEn: ['analyze color', 'read color'],
        ),
      ];
}
