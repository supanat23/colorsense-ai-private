import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/color_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/game_engine.dart';
import 'game_confirm_dialog.dart';

/// โหมดเกมเต็มจอ: 3 มินิเกม ร้านค้า และเหรียญ
///
/// ออกได้ทางปุ่มมุมขวาบนหรือปุ่มย้อนของมือถือ ทั้งสองทางถามยืนยันก่อน
/// แล้วกลับหน้าหลัก ระหว่างถามเวลาในเกมหยุดเดิน
class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key});

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  late final GameEngine _engine;
  late final AppLifecycleListener _lifecycle;
  bool _asking = false;
  bool _inBackground = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // ภาพกับปุ่มของเกมวางซ้อนกันในแนวตั้ง แนวนอนจะเตี้ยเกินกว่าจะเห็นครบ
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
    _engine = ref.read(gameEngineFactoryProvider)()
      ..start(
        onFailed: () {
          if (mounted) setState(() => _failed = true);
        },
      );
    _lifecycle = AppLifecycleListener(
      onInactive: () => _setBackground(true),
      onResume: () => _setBackground(false),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _engine.dispose();
    unawaited(SystemChrome.setPreferredOrientations([]));
    super.dispose();
  }

  void _setBackground(bool value) {
    _inBackground = value;
    _syncPaused();
  }

  void _syncPaused() => unawaited(_engine.setPaused(_asking || _inBackground));

  Future<void> _askExit() async {
    if (_asking) return;
    _asking = true;
    _syncPaused();
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => GameConfirmDialog.exit(
        AppLocalizations.of(context),
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );
    if (!mounted) return;
    if (leave ?? false) {
      context.go('/');
      return;
    }
    _asking = false;
    _syncPaused();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askExit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                child: Row(
                  children: [
                    Icon(Icons.sports_esports, color: t.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.screenGame,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const Key('gameExitButton'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        foregroundColor: t.textPrimary,
                        side: BorderSide(color: t.textPrimary, width: 1.5),
                      ),
                      onPressed: _askExit,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.logout, size: 20),
                          const SizedBox(width: 8),
                          Text(l10n.gameExitButton),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _failed
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            key: const Key('gameFailed'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: t.textPrimary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.gameFailed,
                                textAlign: TextAlign.center,
                                style: text.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      )
                    : _engine.view(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
