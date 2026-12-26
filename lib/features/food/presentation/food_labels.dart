import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/ripeness_rules.dart';

String stageName(AppLocalizations l10n, RipenessStage s) => switch (s) {
  RipenessStage.unripe => l10n.foodStageUnripe,
  RipenessStage.ripening => l10n.foodStageRipening,
  RipenessStage.ripe => l10n.foodStageRipe,
  RipenessStage.overripe => l10n.foodStageOverripe,
  RipenessStage.unknown => l10n.foodStageUnknown,
};

IconData stageIcon(RipenessStage s) => switch (s) {
  RipenessStage.unripe => Icons.eco_outlined,
  RipenessStage.ripening => Icons.hourglass_bottom,
  RipenessStage.ripe => Icons.check_circle_outline,
  RipenessStage.overripe => Icons.warning_amber_rounded,
  RipenessStage.unknown => Icons.help_outline,
};

/// ภาพของอาหารบนการ์ดเลือกชนิด (ตกแต่ง มีชื่อกำกับเสมอ)
String foodEmoji(FoodType f) => switch (f.id) {
  'pork' => '🥩',
  'beef' => '🐄',
  'banana' => '🍌',
  _ => '🥭',
};

IconData foodIcon(FoodType f) => switch (f.id) {
  'pork' => Icons.set_meal_outlined,
  'beef' => Icons.lunch_dining_outlined,
  'banana' => Icons.spa_outlined,
  _ => Icons.apple,
};
