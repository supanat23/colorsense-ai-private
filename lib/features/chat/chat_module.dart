import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'presentation/chat_page.dart';

/// แชทกับน้องหมึก (CS Orb) ตอบในเครื่องทั้งหมด ไม่ใช้เน็ตและไม่มีค่าใช้จ่าย
class ChatModule extends FeatureModule {
  const ChatModule();

  static const String moduleId = 'chat';

  @override
  String get id => moduleId;

  @override
  String title(AppLocalizations l10n) => l10n.screenChat;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleChat;

  @override
  IconData get icon => Icons.chat_bubble_outline;

  @override
  FeatureGroup get group => FeatureGroup.assistant;

  @override
  String get location => '/chat';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const ChatPage(),
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_chat',
      location: '/chat',
      keywordsTh: ['คุยเล่น', 'คุยกัน', 'แชท', 'น้องหมึก'],
      keywordsEn: ['chat', 'talk to inky'],
    ),
  ];

  @override
  List<OrbShortcut> get orbShortcuts => [
    OrbShortcut(
      id: 'open_chat',
      icon: icon,
      label: (l10n) => l10n.screenChat,
      location: location,
      featured: true,
    ),
  ];

  @override
  bool get showOnDashboard => true;

  /// น้องหมึกอยู่ในหน้าแชทแล้ว ไม่ต้องลอยซ้ำ
  @override
  bool get showOrb => false;
}
