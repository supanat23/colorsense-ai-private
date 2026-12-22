import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// กล่องถามยืนยันก่อนเข้าหรือออกจากโหมดเกม
class GameConfirmDialog extends StatelessWidget {
  const GameConfirmDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    required this.onCancel,
  });

  /// ถามก่อนเข้าโหมดเกม
  factory GameConfirmDialog.enter(
    AppLocalizations l10n, {
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) => GameConfirmDialog(
    key: const Key('gameEnterDialog'),
    icon: Icons.sports_esports,
    title: l10n.gameEnterTitle,
    body: l10n.gameEnterBody,
    confirmLabel: l10n.gameEnterConfirm,
    cancelLabel: l10n.gameEnterCancel,
    onConfirm: onConfirm,
    onCancel: onCancel,
  );

  /// ถามก่อนออกจากโหมดเกม
  factory GameConfirmDialog.exit(
    AppLocalizations l10n, {
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) => GameConfirmDialog(
    key: const Key('gameExitDialog'),
    icon: Icons.logout,
    title: l10n.gameExitTitle,
    body: l10n.gameExitBody,
    confirmLabel: l10n.gameExitConfirm,
    cancelLabel: l10n.gameExitCancel,
    onConfirm: onConfirm,
    onCancel: onCancel,
  );

  final IconData icon;
  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: Icon(icon),
    title: Text(title, textAlign: TextAlign.center),
    content: Text(body),
    scrollable: true,
    actions: [
      TextButton(
        key: const Key('gameConfirmNo'),
        onPressed: onCancel,
        child: Text(cancelLabel),
      ),
      FilledButton(
        key: const Key('gameConfirmYes'),
        onPressed: onConfirm,
        child: Text(confirmLabel),
      ),
    ],
  );
}
