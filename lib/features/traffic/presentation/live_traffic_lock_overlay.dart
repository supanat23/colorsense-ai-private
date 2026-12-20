import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/colorsym_symbol.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/storage/settings_store.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../core/ui/motion.dart';
import '../../../l10n/app_localizations.dart';
import '../application/live_traffic_lock_controller.dart';
import '../application/traffic_signal_classifier.dart';
import 'signal_shape.dart';
import 'traffic_result_view.dart';

/// id ของสีอ้างอิง (ชื่อสีต้องแสดงคู่กับ ColorSym)
const _signalColorId = {
  TrafficSignal.red: 'red',
  TrafficSignal.yellow: 'yellow',
  TrafficSignal.green: 'green',
};

/// วาดทับภาพสดของหน้าจราจรเมื่อเปิดล็อกไฟจราจรแบบสด (ฟีเจอร์ทดลอง)
///
/// - กรอบล็อกรอบกรอบเล็ง + การ์ดบอกชื่อไฟ คำสั่ง รูปทรง และไอคอน (ไม่สื่อด้วยสีอย่างเดียว)
/// - ล็อกใหม่: สั่นเบา ๆ และ (ถ้าไม่ได้ลดการเคลื่อนไหว) กรอบหดเข้าหาเป้าครั้งเดียว
/// - ประกาศด้วยเสียงเฉพาะเมื่อตัวล็อกสั่ง (เป้าเปลี่ยน + แน่ใจ) และผู้ใช้เปิดเสียงไว้
class LiveTrafficLockOverlay extends ConsumerStatefulWidget {
  const LiveTrafficLockOverlay({
    super.key,
    required this.controller,
    this.aimFraction = TrafficSignalClassifier.aimFraction,
  });

  final LiveTrafficLockController controller;

  /// ขนาดกรอบเล็งของหน้า (สัดส่วนของด้านสั้นของจอ) กรอบล็อกวาดล้อมรอบ
  final double aimFraction;

  @override
  ConsumerState<LiveTrafficLockOverlay> createState() =>
      _LiveTrafficLockOverlayState();
}

class _LiveTrafficLockOverlayState extends ConsumerState<LiveTrafficLockOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lockIn = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );
  late int _lockCount;
  late int _announceCount;

  @override
  void initState() {
    super.initState();
    _lockCount = widget.controller.value.lockCount;
    _announceCount = widget.controller.value.announceCount;
    widget.controller.addListener(_onChange);
  }

  @override
  void didUpdateWidget(LiveTrafficLockOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_onChange);
      widget.controller.addListener(_onChange);
      _lockCount = widget.controller.value.lockCount;
      _announceCount = widget.controller.value.announceCount;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _lockIn.dispose();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    final v = widget.controller.value;
    if (v.lockCount > _lockCount) {
      HapticFeedback.lightImpact();
      if (!Motion.reduced(context)) _lockIn.forward(from: 0);
    }
    _lockCount = v.lockCount;
    if (v.announceCount > _announceCount) _announce(v);
    _announceCount = v.announceCount;
  }

  /// พูดเฉพาะเมื่อยังล็อกสีนั้นอยู่และแน่ใจ (ตัวล็อกตรวจแล้ว ตรวจซ้ำกันพลาด)
  void _announce(LiveTrafficLockState v) {
    final signal = v.announced;
    if (signal == null ||
        v.lock.signal != signal ||
        !v.lock.confirmed ||
        !ref.read(settingsProvider).liveTrafficLockVoice) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    speakWithSettings(
      ref,
      spokenSignal(l10n, signal),
      languageCode: l10n.localeName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LiveTrafficLockState>(
      valueListenable: widget.controller,
      builder: (context, state, _) => Stack(
        key: const Key('trafficLockOverlay'),
        children: [
          if (state.lock.signal case final signal?)
            Center(child: _ring(context, signal, state.lock.confirmed)),
          Align(
            alignment: const Alignment(0, 0.42),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _card(context, state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring(BuildContext context, TrafficSignal signal, bool confirmed) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final aim = MediaQuery.sizeOf(context).shortestSide * widget.aimFraction;
    final size = aim + 40;
    final ring = Semantics(
      label: l10n.trafficLockFrame,
      child: SizedBox.square(
        key: const Key('trafficLockRing'),
        dimension: size + 28,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ขอบสองชั้น (สีพื้น + สีตัวอักษร) มองเห็นได้บนทุกพื้นหลัง
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: t.surface, width: 8),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: t.textPrimary,
                    width: confirmed ? 4 : 2,
                  ),
                ),
              ),
            ),
            // ป้ายสถานะบนกรอบ: แม่กุญแจ = ล็อกแล้ว, เครื่องหมายคำถาม = ไม่แน่ใจ
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.textPrimary, width: 2),
                ),
                child: Icon(
                  confirmed ? Icons.lock : Icons.help_outline,
                  key: Key(
                    confirmed ? 'trafficLockBadge' : 'trafficUnsureBadge',
                  ),
                  size: 20,
                  color: t.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (Motion.reduced(context)) return ring;
    // ล็อกใหม่: กรอบหดเข้าหาเป้าครั้งเดียว (ไม่กะพริบ ไม่วนซ้ำ)
    return ScaleTransition(
      key: const Key('trafficLockRingAnimated'),
      scale: Tween(
        begin: 1.35,
        end: 1.0,
      ).chain(CurveTween(curve: Motion.enter)).animate(_lockIn),
      child: ring,
    );
  }

  Widget _card(BuildContext context, LiveTrafficLockState state) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final signal = state.lock.signal;

    final Widget body;
    final String semantics;
    if (state.status == LiveTrafficLockStatus.unavailable) {
      semantics = l10n.trafficLockUnavailable;
      body = _row(
        context,
        leading: Icon(Icons.videocam_off_outlined, color: t.textPrimary),
        child: Text(
          l10n.trafficLockUnavailable,
          key: const Key('trafficLockUnavailable'),
          style: text.bodyLarge,
        ),
      );
    } else if (signal == null) {
      semantics = l10n.trafficLockSearching;
      body = _row(
        context,
        leading: Icon(Icons.center_focus_weak, color: t.textPrimary),
        child: Text(
          l10n.trafficLockSearching,
          key: const Key('trafficLockSearching'),
          style: text.bodyLarge,
        ),
      );
    } else {
      final confirmed = state.lock.confirmed;
      final light = signalLightName(l10n, signal);
      final action = signalAction(l10n, signal);
      semantics = confirmed
          ? l10n.trafficLockSemantics(light, action)
          : l10n.trafficLockUnsureSemantics(light);
      body = _lockedBody(context, signal, confirmed, light, action);
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label: '${l10n.trafficLockTitle}. $semantics',
      excludeSemantics: true,
      child: Container(
        key: const Key('trafficLockCard'),
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border.all(color: t.textPrimary, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science_outlined, size: 18, color: t.textSecondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.trafficLockTitle,
                    style: text.labelLarge?.copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            body,
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required Widget leading,
    required Widget child,
  }) => Row(
    children: [
      leading,
      const SizedBox(width: 10),
      Expanded(child: child),
    ],
  );

  Widget _lockedBody(
    BuildContext context,
    TrafficSignal signal,
    bool confirmed,
    String light,
    String action,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final shown = confirmed ? signal : TrafficSignal.unknown;
    final fill = switch (shown) {
      TrafficSignal.red => t.error,
      TrafficSignal.yellow => t.warning,
      TrafficSignal.green => t.success,
      TrafficSignal.unknown => t.surfaceVariant,
    };
    final icon = switch (shown) {
      TrafficSignal.red => Icons.front_hand_outlined,
      TrafficSignal.yellow => Icons.warning_amber_rounded,
      TrafficSignal.green => Icons.directions_walk,
      TrafficSignal.unknown => Icons.question_mark,
    };
    final colorRef = _colorRef(signal);
    return Row(
      children: [
        SizedBox.square(
          dimension: 64,
          child: CustomPaint(
            key: Key('trafficLockShape_${shown.name}'),
            painter: SignalShapePainter(
              signal: shown,
              fill: fill,
              outline: t.textPrimary,
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.textPrimary, width: 2),
                ),
                child: Icon(
                  icon,
                  key: Key('trafficLockIcon_${shown.name}'),
                  size: 22,
                  color: t.textPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (confirmed)
                Text(
                  action,
                  key: const Key('trafficLockAction'),
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: t.textPrimary,
                  ),
                ),
              Row(
                children: [
                  if (colorRef != null) ...[
                    ColorSymSymbol(code: colorRef.colorSymCode, size: 24),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      confirmed
                          ? l10n.trafficLockLocked(light)
                          : l10n.trafficLockMaybe(light),
                      key: const Key('trafficLockText'),
                      style: text.titleMedium,
                    ),
                  ),
                ],
              ),
              if (!confirmed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.trafficLockUnsure,
                    key: const Key('trafficLockUnsure'),
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: t.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  ColorReference? _colorRef(TrafficSignal signal) {
    final id = _signalColorId[signal];
    if (id == null) return null;
    for (final r in ref.read(colorClassifierProvider).references) {
      if (r.id == id) return r;
    }
    return null;
  }
}
