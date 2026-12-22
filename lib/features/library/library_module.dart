import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'application/colorsym_lessons.dart';
import 'presentation/book_page.dart';
import 'presentation/library_page.dart';

/// ห้องสมุด: เรียนรู้สัญลักษณ์สี ColorSym
class LibraryModule extends FeatureModule {
  const LibraryModule();

  static const String moduleId = 'library';

  @override
  String get id => moduleId;

  @override
  String title(AppLocalizations l10n) => l10n.screenLibrary;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleLibrary;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideLibrary;

  @override
  IconData get icon => Icons.local_library_outlined;

  @override
  FeatureGroup get group => FeatureGroup.learning;

  @override
  String get location => '/library';

  @override
  bool get showOnDashboard => true;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const LibraryPage(),
      routes: [
        GoRoute(
          path: ':book',
          redirect: (context, state) =>
              LibraryBook.values.asNameMap().containsKey(
                state.pathParameters['book'],
              )
              ? null
              : location,
          builder: (context, state) => BookPage(
            book: LibraryBook.values.byName(state.pathParameters['book']!),
          ),
        ),
      ],
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_library',
      location: '/library',
      keywordsTh: ['ห้องสมุด', 'เรียนรู้', 'สัญลักษณ์', 'คัลเลอร์ซิม'],
      keywordsEn: ['library', 'learn', 'symbols', 'colorsym', 'color sym'],
    ),
  ];
}
