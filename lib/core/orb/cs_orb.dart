import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../accessibility/tts_service.dart';
import '../device/speech_input.dart';
import '../metrics/metrics_service.dart';
import '../navigation/feature_module.dart';
import '../navigation/feature_registry.dart';
import '../theme/color_tokens.dart';
import '../theme/gradient_shapes.dart';
import '../theme/style_tokens.dart';
import '../ui/motion.dart';
import 'orb_state.dart';
import 'voice_command_router.dart';

/// ขนาดของ Orb (dp)
const double orbSize = 64;

/// ข้อความสถานะของ Orb (ใช้ทั้งบนจอและใน semantics)
String orbStateLabel(AppLocalizations l10n, OrbState s) => switch (s) {
  OrbState.idle => l10n.orbStateIdle,
  OrbState.listening => l10n.orbStateListening,
  OrbState.processing => l10n.orbStateProcessing,
  OrbState.speaking => l10n.orbStateSpeaking,
  OrbState.offline => l10n.orbStateOffline,
  OrbState.error => l10n.orbStateError,
};

/// ไอคอนของแต่ละสถานะ (ไม่สื่อสถานะด้วยสีอย่างเดียว)
IconData orbStateIcon(OrbState s) => switch (s) {
  OrbState.idle => Icons.auto_awesome,
  OrbState.listening => Icons.mic,
  OrbState.processing => Icons.hourglass_top,
  OrbState.speaking => Icons.volume_up,
  OrbState.offline => Icons.cloud_off,
  OrbState.error => Icons.error_outline,
};

/// หน้าหลักที่มี CS Orb มุมขวาล่าง (ใช้เป็น builder ของ ShellRoute)
class OrbShell extends StatelessWidget {
  const OrbShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          right: 16 + padding.right,
          bottom: 16 + padding.bottom,
          child: const CsOrb(),
        ),
      ],
    );
  }
}

/// CS Orb: แตะ = แผงปุ่มลัด 2x2, กดค้าง = ฟังคำสั่งเสียง
class CsOrb extends ConsumerStatefulWidget {
  const CsOrb({super.key});

  @override
  ConsumerState<CsOrb> createState() => _CsOrbState();
}

class _CsOrbState extends ConsumerState<CsOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this);
  StreamSubscription<double>? _levelSub;
  final List<double> _levels = List.filled(7, 0.0, growable: true);
  bool _focused = false;
  bool _reduceMotion = false;

  /// มุมสะสมของวงแหวนตอนว่าง (หมุนต่อทีละช่วงตอนประกายวิ่งผ่าน)
  double _ringBase = 0;

  /// ตอนว่าง: ประกายวิ่งผ่านเป็นระยะ (animation จบในตัว ไม่วนไม่สิ้นสุด
  /// จอจึงหยุดวาดเมื่อไม่มีอะไรเปลี่ยน ประหยัดแบตเตอรี่)
  Timer? _shimmerTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = Motion.reduced(context);
    _syncAnimation(ref.read(orbStateProvider));
  }

  @override
  void dispose() {
    _shimmerTimer?.cancel();
    _levelSub?.cancel();
    _anim.dispose();
    super.dispose();
  }

  /// แต่ละสถานะมี animation ต่างกัน; ลดการเคลื่อนไหว = นิ่งทุกสถานะ
  void _syncAnimation(OrbState state) {
    _shimmerTimer?.cancel();
    _shimmerTimer = null;
    _anim.stop();
    _anim.value = 0;
    if (_reduceMotion) return;
    switch (state) {
      case OrbState.listening:
        _anim.duration = const Duration(milliseconds: 1200);
        _anim.repeat();
      case OrbState.processing:
        _anim.duration = const Duration(milliseconds: 1400);
        _anim.repeat();
      case OrbState.speaking:
        _anim.duration = const Duration(milliseconds: 900);
        _anim.repeat();
      case OrbState.error:
        _anim.duration = const Duration(milliseconds: 600);
        _anim.forward();
      case OrbState.idle:
        _scheduleShimmer();
      case OrbState.offline:
        break;
    }
  }

  /// ตอนว่าง: ทุก ๆ 7 วินาที แสงหายใจหนึ่งครั้งและวงแหวนหมุนต่อ 60 องศา
  void _scheduleShimmer() {
    _shimmerTimer = Timer(orbShimmerInterval, () {
      if (!mounted || ref.read(orbStateProvider) != OrbState.idle) return;
      _anim.duration = orbShimmerDuration;
      _anim.forward(from: 0).then((_) {
        if (!mounted || ref.read(orbStateProvider) != OrbState.idle) return;
        _ringBase += math.pi / 3;
        _anim.value = 0;
        _scheduleShimmer();
      });
    });
  }

  double get _level {
    var sum = 0.0;
    for (final l in _levels) {
      sum += l;
    }
    return _levels.isEmpty ? 0 : sum / _levels.length;
  }

  void _syncLevels(OrbState state) {
    if (state == OrbState.listening) {
      _levelSub ??= ref.read(speechInputProvider).soundLevels.listen((level) {
        if (!mounted) return;
        setState(() {
          _levels.removeAt(0);
          _levels.add(level);
        });
      });
    } else {
      _levelSub?.cancel();
      _levelSub = null;
      _levels.fillRange(0, _levels.length, 0);
    }
  }

  /// เปิดแผงปุ่มลัด แล้วทำงานของปุ่มที่เลือกด้วย context ของ Orb
  /// (แผงปิดไปแล้ว ใช้ context ของแผงต่อไม่ได้)
  Future<void> _openShortcuts() async {
    final router = GoRouter.of(context);
    final metrics = ref.read(metricsServiceProvider);
    unawaited(metrics.logEvent(MetricsEvent.orbTap));
    final shortcut = await showOrbShortcuts(context);
    if (shortcut == null || !mounted) return;
    unawaited(metrics.logEvent(MetricsEvent.orbShortcut, feature: shortcut.id));
    if (shortcut.location case final location?) {
      router.push(location);
    } else {
      await shortcut.action!(context, ref);
    }
  }

  /// แตะ: ถ้ากำลังฟังอยู่ = หยุดฟังแล้วใช้คำที่ได้ยิน ไม่เช่นนั้นเปิดปุ่มลัด
  Future<void> _onTap() async {
    if (ref.read(orbStateProvider) == OrbState.listening) {
      await ref.read(voiceCommandRouterProvider).stop();
      return;
    }
    await _openShortcuts();
  }

  /// กดค้าง: เริ่มฟัง หรือหยุดฟังถ้ากำลังฟังอยู่
  Future<void> _onLongPress() async {
    final current = ref.read(orbStateProvider);
    if (current == OrbState.listening) {
      await ref.read(voiceCommandRouterProvider).stop();
      return;
    }
    if (current == OrbState.processing) return;
    await _listen();
  }

  Future<void> _listen() async {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final router = GoRouter.of(context);
    final orb = ref.read(orbActivityProvider.notifier);
    final voice = ref.read(voiceCommandRouterProvider);
    final metrics = ref.read(metricsServiceProvider);
    unawaited(metrics.logEvent(MetricsEvent.orbVoice));

    await ref.read(ttsServiceProvider).stop();
    orb.set(OrbState.listening, message: l10n.orbListening);
    final VoiceCommandResult result;
    try {
      result = await voice.listen(
        languageCode: lang,
        // แสดงคำที่ได้ยินระหว่างพูด (bubble เป็น live region ให้โปรแกรมอ่านจอ)
        onPartial: (text) {
          if (!mounted) return;
          if (ref.read(orbStateProvider) != OrbState.listening) return;
          orb.set(OrbState.listening, message: l10n.voiceHeard(text));
        },
      );
    } catch (_) {
      if (mounted) orb.flash(OrbState.error, l10n.orbVoiceNoService);
      return;
    }
    if (!mounted) return;
    orb.set(OrbState.processing);
    // บันทึกเฉพาะผลและ id ของคำสั่ง ไม่เก็บข้อความที่พูด
    unawaited(
      metrics.logEvent(
        MetricsEvent.voiceCommand,
        feature: result.match?.command.id,
        value: result.outcome == VoiceOutcome.matched ? 1 : 0,
      ),
    );
    // ฟังด้วยภาษาสำรอง: บอกผู้ใช้ว่าเครื่องไม่มีภาษาไทย พร้อมวิธีเพิ่ม
    final fallbackNote = result.localeFallback && result.localeId != null
        ? l10n.orbVoiceFallback(result.localeId!)
        : null;
    String withNote(String text) =>
        fallbackNote == null ? text : '$text\n$fallbackNote';
    const longFlash = Duration(seconds: 10);

    switch (result.outcome) {
      case VoiceOutcome.matched:
        if (fallbackNote != null) {
          orb.flash(null, fallbackNote, duration: longFlash);
        } else {
          orb.clear();
        }
        router.push(result.match!.command.location);
      case VoiceOutcome.notUnderstood:
        final examples = voice.matcher
            .examples(lang)
            .take(4)
            .map((e) => '“$e”')
            .join(', ');
        await orbSpeak(ref, l10n.voiceNotUnderstood, languageCode: lang);
        if (!mounted) return;
        final heard = result.transcript;
        orb.flash(
          null,
          withNote(
            heard == null
                ? l10n.orbNotUnderstood(examples)
                : l10n.orbHeardNotUnderstood(heard, examples),
          ),
          duration: longFlash,
        );
      case VoiceOutcome.noSpeech:
        orb.flash(null, withNote(l10n.orbVoiceNoSpeech));
      case VoiceOutcome.unavailable:
        orb.flash(OrbState.error, l10n.orbVoiceNoService, duration: longFlash);
      case VoiceOutcome.permissionDenied:
        orb.flash(
          OrbState.error,
          l10n.orbVoiceNoPermission,
          duration: longFlash,
        );
      case VoiceOutcome.network:
        orb.flash(OrbState.error, l10n.orbVoiceNetwork, duration: longFlash);
      case VoiceOutcome.languageUnsupported:
        orb.flash(
          OrbState.error,
          l10n.orbVoiceLanguageMissing,
          duration: longFlash,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final state = ref.watch(orbStateProvider);
    final message = ref.watch(orbActivityProvider).message;
    ref.listen(orbStateProvider, (prev, next) {
      _syncAnimation(next);
      _syncLevels(next);
    });

    final label = orbStateLabel(l10n, state);
    final bubble =
        message ??
        switch (state) {
          OrbState.idle => null,
          OrbState.offline => l10n.orbStateOffline,
          _ => label,
        };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (bubble != null) ...[
          _OrbBubble(
            key: const Key('orbBubble'),
            icon: orbStateIcon(state),
            text: bubble,
          ),
          const SizedBox(height: 8),
        ],
        Semantics(
          key: const Key('orbSemantics'),
          container: true,
          button: true,
          liveRegion: true,
          label: l10n.orbSemantics(label),
          hint: l10n.orbHint,
          onTap: _onTap,
          onLongPress: _onLongPress,
          excludeSemantics: true,
          child: Focus(
            onFocusChange: (f) => setState(() => _focused = f),
            child: GestureDetector(
              key: const Key('csOrb'),
              onTap: _onTap,
              onLongPress: _onLongPress,
              child: AnimatedBuilder(
                animation: _anim,
                builder: (context, _) => _OrbBody(
                  state: state,
                  progress: _anim.value,
                  ringBase: _ringBase,
                  level: _reduceMotion ? 0 : _level,
                  focused: _focused,
                  tokens: t,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: SizedBox(
            width: orbSize,
            height: 14,
            child: CustomPaint(
              key: const Key('orbSpectrum'),
              painter: _SpectrumPainter(
                levels: state == OrbState.listening && _reduceMotion
                    ? List.filled(_levels.length, 0.5)
                    : List.of(_levels),
                active: state == OrbState.listening,
                color: t.accent,
                idleColor: t.border,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// ลูกแก้วพลังงานเรืองแสง: แกนกลางไล่แสงแบบรัศมี ไฮไลต์สะท้อน แสงเรืองรอบนอก
/// และวงแหวนบางหมุนรอบ แต่ละสถานะต่างกันที่ไอคอนกลาง รูปทรงและการเคลื่อนไหว
/// (ไม่สื่อสถานะด้วยสีอย่างเดียว)
class _OrbBody extends StatelessWidget {
  const _OrbBody({
    required this.state,
    required this.progress,
    required this.ringBase,
    required this.level,
    required this.focused,
    required this.tokens,
  });

  final OrbState state;
  final double progress;
  final double ringBase;
  final double level;
  final bool focused;
  final ColorTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    // speaking: เต้นตามจังหวะ, listening: ขยายตามเสียง, error: สั่นซ้าย-ขวาครั้งเดียว
    final scale = switch (state) {
      OrbState.listening =>
        1 + 0.03 * math.sin(math.pi * progress) + 0.05 * level,
      OrbState.processing => 1 + 0.03 * math.sin(2 * math.pi * progress),
      OrbState.speaking => 1 + 0.05 * math.sin(2 * math.pi * progress).abs(),
      _ => 1.0,
    };
    final shake = state == OrbState.error
        ? math.sin(progress * math.pi * 6) * 6 * (1 - progress)
        : 0.0;
    // แสงสะท้อนใช้สีที่สว่างกว่าระหว่าง surface กับ textPrimary (สว่างทั้งธีมสว่างและมืด)
    final light =
        t.surface.computeLuminance() > t.textPrimary.computeLuminance()
        ? t.surface
        : t.textPrimary;
    final gradient =
        context.appStyle.accentGradient ??
        RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 0.95,
          colors: [
            t.accent,
            t.accent,
            Color.lerp(t.accent, t.textPrimary, 0.3)!,
          ],
          stops: const [0, 0.6, 1],
        );
    return RepaintBoundary(
      child: SizedBox(
        width: orbSize + 24,
        height: orbSize + 24,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                key: const Key('orbAura'),
                painter: OrbAuraPainter(
                  state: state,
                  progress: progress,
                  ringBase: ringBase,
                  level: level,
                  shake: shake,
                  color: t.accent,
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(shake, 0),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  key: const Key('orbBody'),
                  width: orbSize,
                  height: orbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.accent,
                    gradient: gradient,
                    border: Border.all(
                      color: focused
                          ? t.focus
                          : Color.lerp(t.accent, light, 0.45)!,
                      width: focused ? 4 : 1.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // ไฮไลต์สะท้อนแบบแก้ว (มุมซ้ายบน ไม่ทับไอคอน)
                      Positioned(
                        left: 11,
                        top: 9,
                        child: ExcludeSemantics(
                          child: Container(
                            width: 16,
                            height: 9,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  light.withValues(alpha: 0.7),
                                  light.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        orbStateIcon(state),
                        key: Key('orbIcon_${state.name}'),
                        size: 30,
                        color: t.background,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // offline: เครื่องหมายไม่มีเน็ต (ไม่ใช้สีอย่างเดียว)
            if (state == OrbState.offline)
              Positioned(
                right: 8,
                top: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(Icons.wifi_off, size: 16, color: t.textPrimary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// ระยะห่างระหว่างประกายตอนว่าง และความยาวของประกายแต่ละครั้ง
const Duration orbShimmerInterval = Duration(seconds: 7);
const Duration orbShimmerDuration = Duration(milliseconds: 1800);

/// วาดแสงเรืองรอบนอก วงแหวน และเอฟเฟกต์ของแต่ละสถานะ รอบแกนของ Orb
///
/// - idle: แสงหายใจช้า ๆ วงแหวนหมุนต่อทีละช่วง
/// - listening: วงแหวนหมุนเร็ว วงคลื่นขยายออก แสงเรืองตามระดับเสียง
/// - processing: ส่วนโค้งกวาดรอบ พร้อมจุด 3 จุดโคจร
/// - speaking: คลื่นวงกลมกระจายออกเป็นจังหวะ
/// - error: วงแหวนกระตุก (glitch) แล้วนิ่ง
/// - offline: แสงดับ วงแหวนเป็นเส้นประขาดเป็นช่วง
class OrbAuraPainter extends CustomPainter {
  OrbAuraPainter({
    required this.state,
    required this.progress,
    required this.ringBase,
    required this.level,
    required this.shake,
    required this.color,
  });

  final OrbState state;
  final double progress;
  final double ringBase;
  final double level;
  final double shake;
  final Color color;

  static const double _core = orbSize / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero) + Offset(shake, 0);
    final wave = math.sin(math.pi * progress);

    // แสงเรืองรอบนอก
    final glow = switch (state) {
      OrbState.idle => 0.28 + 0.22 * wave,
      OrbState.listening => 0.4 + 0.4 * level.clamp(0.0, 1.0),
      OrbState.processing => 0.35 + 0.1 * math.sin(2 * math.pi * progress),
      OrbState.speaking => 0.45,
      OrbState.error => 0.3,
      OrbState.offline => 0.0,
    };
    if (glow > 0) {
      final r = _core + 12;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: glow),
              color.withValues(alpha: 0),
            ],
            stops: const [0.62, 1],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    final r1 = _core + 5;
    final r2 = _core + 9;

    void arc(
      double radius,
      double start,
      double sweep,
      double width, [
      double alpha = 1,
    ]) {
      ring
        ..strokeWidth = width
        ..color = color.withValues(alpha: alpha);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: radius),
        start,
        sweep,
        false,
        ring,
      );
    }

    switch (state) {
      case OrbState.idle:
        final a = ringBase + progress * math.pi / 3;
        arc(r1, a, math.pi * 1.5, 2);
        arc(r2, -a * 1.5, math.pi / 3.5, 1.5, 0.7);
        arc(r2, -a * 1.5 + math.pi, math.pi / 3.5, 1.5, 0.7);
      case OrbState.listening:
        final a = progress * 2 * math.pi;
        arc(r1, a, math.pi * 1.5, 2.5);
        arc(r2, -a * 1.4, math.pi / 3, 2, 0.8);
        arc(r2, -a * 1.4 + math.pi, math.pi / 3, 2, 0.8);
        // วงคลื่นขยายออก
        ring
          ..strokeWidth = 2
          ..color = color.withValues(alpha: (1 - progress) * 0.8);
        canvas.drawCircle(c, _core + 2 + 10 * progress, ring);
      case OrbState.processing:
        final a = progress * 2 * math.pi;
        arc(r1, a, math.pi / 2, 3);
        arc(r1, a + math.pi, math.pi / 6, 1.5, 0.5);
        final dot = Paint()..color = color;
        for (var i = 0; i < 3; i++) {
          final t = -a * 1.2 + i * 0.45;
          canvas.drawCircle(
            c + Offset(math.cos(t), math.sin(t)) * r2,
            2.6 - i * 0.5,
            dot,
          );
        }
      case OrbState.speaking:
        arc(r1, progress * math.pi, math.pi * 1.5, 2);
        for (var k = 0; k < 2; k++) {
          final p = (progress + k / 2) % 1;
          ring
            ..strokeWidth = 2
            ..color = color.withValues(alpha: (1 - p) * 0.8);
          canvas.drawCircle(c, _core + 2 + 11 * p, ring);
        }
      case OrbState.error:
        // glitch: วงแหวนขาดเป็นท่อน แต่ละท่อนเหลื่อมกัน แล้วกลับมานิ่ง
        final jitter = (1 - progress) * 4;
        for (var i = 0; i < 6; i++) {
          final off = math.sin(i * 2.3 + progress * 20) * jitter;
          arc(r1 + off, i * math.pi / 3, math.pi / 4, 2);
        }
      case OrbState.offline:
        for (var i = 0; i < 12; i++) {
          arc(r1, i * math.pi / 6, math.pi / 14, 1.5, 0.6);
        }
    }
  }

  @override
  bool shouldRepaint(OrbAuraPainter old) =>
      old.state != state ||
      old.progress != progress ||
      old.ringBase != ringBase ||
      old.level != level ||
      old.shake != shake ||
      old.color != color;
}

class _OrbBubble extends StatelessWidget {
  const _OrbBubble({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Material(
          color: t.surface,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
            side: BorderSide(color: t.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: t.textPrimary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpectrumPainter extends CustomPainter {
  _SpectrumPainter({
    required this.levels,
    required this.active,
    required this.color,
    required this.idleColor,
  });

  final List<double> levels;
  final bool active;
  final Color color;
  final Color idleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final n = levels.length;
    final gap = 3.0;
    final w = (size.width - gap * (n - 1)) / n;
    final paint = Paint()..color = active ? color : idleColor;
    for (var i = 0; i < n; i++) {
      // แถบกลางสูงกว่าขอบเล็กน้อย ให้ดูเป็นคลื่น
      final weight = 1 - (i - (n - 1) / 2).abs() / n;
      final h = 2 + (size.height - 2) * (active ? levels[i] * weight : 0);
      final x = i * (w + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, (size.height - h) / 2, w, h),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SpectrumPainter old) => true;
}

/// แผงปุ่มลัด 2x2 จาก FeatureRegistry คืนปุ่มที่ผู้ใช้เลือก
Future<OrbShortcut?> showOrbShortcuts(BuildContext context) =>
    showModalBottomSheet<OrbShortcut>(
      context: context,
      showDragHandle: true,
      builder: (_) => const OrbShortcutPanel(),
    );

class OrbShortcutPanel extends ConsumerWidget {
  const OrbShortcutPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final shortcuts = ref
        .watch(featureRegistryProvider)
        .orbShortcuts
        .take(FeatureRegistry.orbShortcutSlots)
        .toList();
    final rows = [
      for (var i = 0; i < shortcuts.length; i += 2)
        shortcuts.sublist(i, math.min(i + 2, shortcuts.length)),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('orbShortcutPanel'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.orbShortcutsTitle, style: text.titleMedium),
            ),
            const SizedBox(height: 12),
            for (final row in rows) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < 2; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: i < row.length
                            ? _ShortcutButton(shortcut: row[i])
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 18,
                  color: t.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.orbShortcutVoice,
                    style: text.bodySmall?.copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutButton extends StatelessWidget {
  const _ShortcutButton({required this.shortcut});

  final OrbShortcut shortcut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final style = context.appStyle;
    final radius = style.largePanelRadius;
    final outline = style.accentGradient;
    return OutlinedButton(
      key: Key('orbShortcut_${shortcut.id}'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 96),
        padding: const EdgeInsets.all(12),
        side: outline == null
            ? BorderSide(color: t.border, width: 2)
            : BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        // ธีมทดลอง: ขอบไล่สีตามมุมของปุ่มนี้
        backgroundBuilder: outline == null
            ? null
            : (context, states, child) => CustomPaint(
                painter: GradientOutlinePainter(
                  gradient: outline,
                  radius: radius,
                ),
                child: child,
              ),
      ),
      onPressed: () => Navigator.of(context).pop(shortcut),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(shortcut.icon, size: 32, color: t.textPrimary),
          const SizedBox(height: 8),
          Text(
            shortcut.label(l10n),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
