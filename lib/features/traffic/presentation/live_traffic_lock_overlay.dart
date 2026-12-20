import 'dart:math' as math;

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
    final duration = Motion.of(context, Motion.medium);
    return ValueListenableBuilder<LiveTrafficLockState>(
      valueListenable: widget.controller,
      builder: (context, state, _) => Stack(
        key: const Key('trafficLockOverlay'),
        children: [
          Positioned.fill(
            // ล็อก/ปลดล็อก: ไฮไลต์ค่อย ๆ ปรากฏ/จางหาย (ลดการเคลื่อนไหว = ทันที)
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: Motion.enter,
              switchOutCurve: Motion.exit,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child: switch (state.lock.signal) {
                final signal? => _Highlight(
                  key: const ValueKey('trafficLockHighlight'),
                  signal: signal,
                  confirmed: state.lock.confirmed,
                  target: state.target ?? const LiveTrafficTarget.reticle(),
                  aimFraction: widget.aimFraction,
                  lockIn: _lockIn,
                  colorRef: _colorRef(signal),
                ),
                null => const SizedBox.shrink(
                  key: ValueKey('trafficLockNoHighlight'),
                ),
              },
            ),
          ),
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
            // ค้นหา ↔ ล็อก ↔ เปลี่ยนสี: เนื้อหาเปลี่ยนแบบ fade และขนาดการ์ดยืดหดนุ่ม ๆ
            _animatedBody(context, state, body),
            if (state.zoomedIn) ...[
              const SizedBox(height: 6),
              Row(
                key: const Key('trafficLockZoomed'),
                children: [
                  Icon(Icons.zoom_in, size: 20, color: t.textPrimary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.trafficLockZoomed,
                      style: text.bodyMedium?.copyWith(color: t.textPrimary),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// ค้นหา ↔ ล็อก ↔ เปลี่ยนสี: เนื้อหาเปลี่ยนแบบ fade และขนาดการ์ดยืดหดนุ่ม ๆ
  /// (ลดการเคลื่อนไหว = เปลี่ยนทันที ไม่มี animation)
  Widget _animatedBody(
    BuildContext context,
    LiveTrafficLockState state,
    Widget body,
  ) {
    if (Motion.reduced(context)) return body;
    return AnimatedSize(
      duration: Motion.medium,
      curve: Motion.enter,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: Motion.medium,
        switchInCurve: Motion.enter,
        switchOutCurve: Motion.exit,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          children: [...previous, ?current],
        ),
        child: KeyedSubtree(
          key: ValueKey(
            '${state.status.name}/${state.lock.signal?.name}/'
            '${state.lock.confirmed}',
          ),
          child: body,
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

/// ตำแหน่งบนจอของจุด ([fx], [fy]) บนภาพกว้าง/สูง [aspect] ที่แสดงแบบ cover
/// เต็มพื้นที่ [size] (กลางภาพ = กลางจอ)
Offset coverToScreen(Size size, double aspect, double fx, double fy) {
  final scale = math.max(size.width / aspect, size.height);
  final dw = aspect * scale, dh = scale;
  return Offset(
    (size.width - dw) / 2 + fx * dw,
    (size.height - dh) / 2 + fy * dh,
  );
}

/// ไฮไลต์ไฟที่ล็อก: วงแหวนเรือง (glow) สีของไฟตามชุดสีของโปรไฟล์
/// ขอบสองชั้นตัดกับทุกพื้นหลัง ป้ายไอคอนบนวง และป้ายชื่อไฟ + ColorSym + ไอคอน
/// (ไม่สื่อด้วยสีอย่างเดียว)
///
/// - หาดวงไฟเจอ: วงล้อมดวงไฟและเลื่อนตามอย่างนุ่มนวล
/// - ไม่รู้ตำแหน่ง: วงล้อมกรอบเล็งกลางจอ (ไม่เดาตำแหน่ง)
class _Highlight extends StatelessWidget {
  const _Highlight({
    super.key,
    required this.signal,
    required this.confirmed,
    required this.target,
    required this.aimFraction,
    required this.lockIn,
    required this.colorRef,
  });

  final TrafficSignal signal;
  final bool confirmed;
  final LiveTrafficTarget target;
  final double aimFraction;
  final Animation<double> lockIn;
  final ColorReference? colorRef;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final rect = _ringRect(context, size);
        return TweenAnimationBuilder<Rect?>(
          tween: RectTween(end: rect),
          duration: Motion.of(context, Motion.medium),
          curve: Motion.enter,
          builder: (context, r, _) {
            final ring = r ?? rect;
            final labelAbove = ring.center.dy > size.height * 0.55;
            const labelWidth = 300.0;
            final left = (ring.center.dx - labelWidth / 2).clamp(
              8.0,
              math.max(8.0, size.width - labelWidth - 8),
            );
            return Stack(
              children: [
                Positioned.fromRect(rect: ring, child: _ring(context, ring)),
                Positioned(
                  left: left.toDouble(),
                  width: math.min(labelWidth, size.width - 16),
                  top: labelAbove ? null : ring.bottom + 4,
                  bottom: labelAbove ? size.height - ring.top + 4 : null,
                  child: Align(
                    alignment: labelAbove
                        ? Alignment.bottomCenter
                        : Alignment.topCenter,
                    child: _label(context),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// กรอบของวงไฮไลต์บนจอ
  Rect _ringRect(BuildContext context, Size size) {
    final aimRadius = size.shortestSide * aimFraction / 2 + 20;
    var center = size.center(Offset.zero);
    var radius = aimRadius;
    if (target.located) {
      final p = coverToScreen(size, target.aspect, target.cx, target.cy);
      final scale = math.max(size.width / target.aspect, size.height);
      final shortSide = math.min(target.aspect * scale, scale);
      final r = target.radius! * shortSide + 16;
      // อยู่ในส่วนที่เห็นบนจอเท่านั้น ถ้าไม่ ใช้กรอบเล็งแทน (ไม่วาดวงนอกจอ)
      if (p.dx >= r &&
          p.dx <= size.width - r &&
          p.dy >= r &&
          p.dy <= size.height - r) {
        center = p;
        radius = r.clamp(28.0, size.shortestSide * 0.4);
      }
    }
    // เผื่อที่ให้ป้ายไอคอนบนวง
    return Rect.fromCircle(center: center, radius: radius + 14);
  }

  Color _signalColor(ColorTokens t) => switch (signal) {
    TrafficSignal.red => t.error,
    TrafficSignal.yellow => t.warning,
    TrafficSignal.green => t.success,
    TrafficSignal.unknown => t.textPrimary,
  };

  Widget _ring(BuildContext context, Rect rect) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final glow = _signalColor(t);
    final size = rect.width - 28;
    final ring = Semantics(
      label: l10n.trafficLockFrame,
      child: SizedBox.square(
        key: const Key('trafficLockRing'),
        dimension: rect.width,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // วงเรือง: สีของไฟ (เฉพาะตอนแน่ใจ) จากชุดสีของโปรไฟล์
            Container(
              key: const Key('trafficLockGlow'),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: confirmed
                    ? [
                        BoxShadow(
                          color: glow.withValues(alpha: 0.55),
                          blurRadius: 22,
                          spreadRadius: 4,
                        ),
                      ]
                    : null,
                // ขอบสามชั้น: พื้น / ตัวอักษร / สีไฟ มองเห็นได้บนทุกพื้นหลัง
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
                child: confirmed
                    ? Padding(
                        padding: const EdgeInsets.all(4),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: glow, width: 4),
                          ),
                        ),
                      )
                    : null,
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
      ).chain(CurveTween(curve: Motion.enter)).animate(lockIn),
      child: ring,
    );
  }

  /// ป้ายชื่อไฟข้างวง: ไอคอนความหมาย + ColorSym + ชื่อไฟ (บอกด้วยว่าตำแหน่งมาจากไหน)
  Widget _label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final light = signalLightName(l10n, signal);
    final String label;
    if (!confirmed) {
      label = l10n.trafficLockMaybe(light);
    } else if (target.located) {
      label = l10n.trafficLockHere(light);
    } else {
      label = l10n.trafficLockInAim(light);
    }
    final icon = confirmed
        ? switch (signal) {
            TrafficSignal.red => Icons.front_hand_outlined,
            TrafficSignal.yellow => Icons.warning_amber_rounded,
            TrafficSignal.green => Icons.directions_walk,
            TrafficSignal.unknown => Icons.question_mark,
          }
        : Icons.question_mark;
    final ref = colorRef;
    return ExcludeSemantics(
      // การ์ดด้านล่างอ่านสถานะเต็มให้ screen reader แล้ว
      child: Container(
        key: const Key('trafficLockHighlightLabel'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: t.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border.all(color: t.textPrimary, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              key: const Key('trafficLockHighlightIcon'),
              size: 20,
              color: t.textPrimary,
            ),
            const SizedBox(width: 6),
            if (ref != null) ...[
              ColorSymSymbol(code: ref.colorSymCode, size: 20),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                key: const Key('trafficLockHighlightText'),
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
