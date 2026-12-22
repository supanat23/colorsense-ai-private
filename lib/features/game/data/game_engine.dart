import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'game_save_store.dart';

/// ตัวเล่นเกม: แสดงภาพเกม และหยุด/เล่นต่อได้
abstract class GameEngine {
  /// [onFailed] ถูกเรียกเมื่อเปิดเกมไม่สำเร็จ
  void start({required VoidCallback onFailed});

  Widget view();

  Future<void> setPaused(bool paused);

  void dispose();
}

/// เกมเป็นหน้าเว็บที่อยู่ในแอป (`assets/game/`) เล่นได้โดยไม่ต่อเน็ต
///
/// คุยกับหน้าเกมทางช่อง `ColorSenseGame`:
/// - `{"type":"ready"}` เกมพร้อม → ส่งข้อมูลที่บันทึกไว้กลับทาง `startGame`
/// - `{"type":"save","player":{...}}` เก็บเหรียญและของที่ปลดล็อก
class WebViewGameEngine implements GameEngine {
  WebViewGameEngine(this._store);

  static const assetPath = 'assets/game/index.html';

  final GameSaveStore _store;
  final WebViewController _controller = WebViewController();
  bool _disposed = false;
  bool _ready = false;
  bool _paused = false;

  @override
  void start({required VoidCallback onFailed}) {
    unawaited(_open(onFailed));
  }

  Future<void> _open(VoidCallback onFailed) async {
    void fail() {
      if (!_disposed && !_ready) onFailed();
    }

    try {
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _controller.addJavaScriptChannel(
        'ColorSenseGame',
        onMessageReceived: (m) => unawaited(_onMessage(m.message)),
      );
      await _controller.setNavigationDelegate(
        NavigationDelegate(
          // เปิดได้เฉพาะไฟล์เกมในแอป ไม่ออกไปเว็บอื่น
          onNavigationRequest: (r) => Uri.tryParse(r.url)?.scheme == 'file'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onWebResourceError: (e) {
            if (e.isForMainFrame ?? true) fail();
          },
        ),
      );
      await _controller.loadFlutterAsset(assetPath);
    } catch (_) {
      fail();
    }
  }

  Future<void> _onMessage(String raw) async {
    final Object? message;
    try {
      message = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (message is! Map<String, dynamic>) return;
    switch (message['type']) {
      case 'ready':
        final saved = await _store.load();
        if (_disposed) return;
        _ready = true;
        // jsonEncode ของสตริง = สตริงของ JavaScript ที่ปลอดภัย
        await _controller.runJavaScript('startGame(${jsonEncode(saved)})');
        if (_paused) await setPaused(true);
      case 'save':
        final player = message['player'];
        if (player is Map<String, dynamic>) await _store.save(player);
    }
  }

  @override
  Widget view() => WebViewWidget(controller: _controller);

  @override
  Future<void> setPaused(bool paused) async {
    _paused = paused;
    if (!_ready || _disposed) return;
    await _controller.runJavaScript('setGamePaused($paused)');
  }

  @override
  void dispose() {
    _disposed = true;
    // หน้าเว็บอาจยังอยู่ในหน่วยความจำอีกครู่ หยุดเสียงและเวลาในเกมไว้ก่อน
    if (_ready) {
      unawaited(
        _controller.runJavaScript('setGamePaused(true)').catchError((_) {}),
      );
    }
  }
}

/// สร้างตัวเล่นเกมใหม่ทุกครั้งที่เข้าโหมดเกม (เทสต์ใช้ตัวปลอม)
final gameEngineFactoryProvider = Provider<GameEngine Function()>((ref) {
  final store = ref.watch(gameSaveStoreProvider);
  return () => WebViewGameEngine(store);
});
