import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/widgets/aim_box.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../l10n/app_localizations.dart';
import '../smart_analysis/presentation/capture_page.dart';
import 'application/ripeness_rules.dart';
import 'presentation/food_picker_page.dart';
import 'presentation/food_result_view.dart';

/// Screen 06 ความสุกของผลไม้และความสดของเนื้อสัตว์
class FoodModule extends FeatureModule {
  const FoodModule();

  @override
  String get id => 'food';

  @override
  String title(AppLocalizations l10n) => l10n.screenFood;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideFood;

  @override
  IconData get icon => Icons.restaurant_outlined;

  @override
  FeatureGroup get group => FeatureGroup.dailyLife;

  @override
  String get location => '/food';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleFood;

  @override
  OfflineSupport get offlineSupport =>
      OfflineSupport.partial((l10n) => l10n.offlineFoodLimitation);

  /// หน้าเลือกชนิดและหน้ากล้องเต็มจอ ไม่แสดง CS Orb
  @override
  bool get showOrb => false;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const FoodPickerPage(),
      routes: [
        GoRoute(
          path: ':type',
          builder: (context, state) =>
              _FoodCapture(typeId: state.pathParameters['type']!),
        ),
      ],
    ),
  ];

  @override
  List<CameraChoice> get cameraChoices => const [
    CameraChoice(
      icon: Icons.apple,
      label: _mangoLabel,
      location: '/food/mango',
    ),
    CameraChoice(
      icon: Icons.spa_outlined,
      label: _bananaLabel,
      location: '/food/banana',
    ),
    CameraChoice(
      icon: Icons.set_meal_outlined,
      label: _porkLabel,
      location: '/food/pork',
    ),
    CameraChoice(
      icon: Icons.lunch_dining_outlined,
      label: _beefLabel,
      location: '/food/beef',
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'food_ripeness',
      location: '/food',
      keywordsTh: [
        'ความสุก',
        'ผลไม้สุก',
        'อาหาร',
        'มะม่วง',
        'กล้วย',
        'ผลไม้',
        'ของกิน',
        'สุกหรือยัง',
        'เนื้อสัตว์',
      ],
      keywordsEn: [
        'ripeness',
        'ripe',
        'food',
        'mango',
        'banana',
        'fruit',
        'meat',
      ],
    ),
    // แต่ละชนิดเนื้อเปิดหน้าของตัวเองตรง ๆ (ใช้โมเดลของชนิดนั้น)
    OrbCommand(
      id: 'food_pork_chicken',
      location: '/food/pork',
      keywordsTh: ['เนื้อหมู', 'หมู', 'เนื้อไก่', 'ไก่'],
      keywordsEn: ['pork', 'chicken'],
    ),
    OrbCommand(
      id: 'food_beef',
      location: '/food/beef',
      keywordsTh: ['เนื้อวัว', 'วัว'],
      keywordsEn: ['beef'],
    ),
  ];
}

class _FoodCapture extends ConsumerWidget {
  const _FoodCapture({required this.typeId});

  final String typeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final food = ref.watch(ripenessRulesProvider).byId(typeId);
    if (food == null) return const FoodPickerPage();
    return CapturePage(
      title: (l10n) => food.name(l10n.localeName),
      hint: (l10n) => l10n.foodHint(food.name(l10n.localeName)),
      aim: (context) => AimBox(
        key: const Key('foodAimBox'),
        fraction: food.aim,
        label: AppLocalizations.of(context).foodAim,
      ),
      banner: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: DisclaimerBanner(
            key: const Key('foodDisclaimer'),
            message: AppLocalizations.of(context).disclaimerFood,
            icon: Icons.warning_amber_rounded,
          ),
        ),
      ),
      resultBuilder: (bytes, image, onRetake, onPickAnother) => FoodResultView(
        food: food,
        bytes: bytes,
        image: image,
        onRetake: onRetake,
        onPickAnother: onPickAnother,
      ),
    );
  }
}

String _mangoLabel(AppLocalizations l10n) => l10n.cameraMenuMango;
String _bananaLabel(AppLocalizations l10n) => l10n.cameraMenuBanana;
String _porkLabel(AppLocalizations l10n) => l10n.cameraMenuPork;
String _beefLabel(AppLocalizations l10n) => l10n.cameraMenuBeef;
