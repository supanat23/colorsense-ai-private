import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'presentation/game_confirm_dialog.dart';
import 'presentation/game_page.dart';

/// โหมดเกม: `/game` ถามยืนยันก่อน แล้วจึงเปิดหน้าเกมจริงที่ `/game/play`
///
/// ทุกทางเข้า (หน้าหลัก แชท คำสั่งเสียง) เปิด `/game` จึงผ่านการยืนยันเสมอ
class GameModule extends FeatureModule {
  const GameModule();

  static const String moduleId = 'game';
  static const String playLocation = '/game/play';

  /// แนบไปกับ route เพื่อบอกว่ายืนยันแล้ว
  static const Object _confirmed = 'confirmed';

  @override
  String get id => moduleId;

  @override
  String title(AppLocalizations l10n) => l10n.screenGame;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleGame;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideGame;

  @override
  IconData get icon => Icons.sports_esports_outlined;

  @override
  FeatureGroup get group => FeatureGroup.learning;

  @override
  String get location => '/game';

  @override
  bool get showOnDashboard => true;

  @override
  bool get showOrb => false;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      pageBuilder: (context, state) => _EnterDialogPage(key: state.pageKey),
    ),
    GoRoute(
      path: playLocation,
      redirect: (context, state) => state.extra == _confirmed ? null : location,
      // pageBuilder: ไม่ให้ router ครอบด้วย HomeOnBack ซึ่งจะพากลับหน้าหลัก
      // ทันทีที่กดย้อน (หน้าเกมถามยืนยันก่อนเอง)
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const GamePage()),
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_game',
      location: '/game',
      keywordsTh: ['โหมดเกม', 'เล่นเกม', 'มินิเกม'],
      keywordsEn: ['game mode', 'play game', 'games', 'mini games'],
    ),
  ];
}

/// กล่องยืนยันก่อนเข้าเกม ลอยอยู่เหนือหน้าที่กดมา
class _EnterDialogPage extends Page<void> {
  const _EnterDialogPage({super.key});

  @override
  Route<void> createRoute(BuildContext context) => DialogRoute<void>(
    context: context,
    settings: this,
    builder: (context) => GameConfirmDialog.enter(
      AppLocalizations.of(context),
      onConfirm: () => GoRouter.of(
        context,
      ).pushReplacement(GameModule.playLocation, extra: GameModule._confirmed),
      onCancel: () {
        final router = GoRouter.of(context);
        router.canPop() ? router.pop() : router.go('/');
      },
    ),
  );
}
