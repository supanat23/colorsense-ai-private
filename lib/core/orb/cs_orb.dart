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
import '../navigation/app_router.dart' show topRoutePath;
import '../navigation/home_bar.dart';
import '../navigation/home_on_back.dart';
import '../navigation/feature_registry.dart';
import '../storage/settings_store.dart';
import '../theme/color_tokens.dart';
import '../theme/gradient_shapes.dart';
import '../theme/style_tokens.dart';
import '../ui/motion.dart';
import '../widgets/app_button.dart';
import 'octopus_mascot.dart';
import 'orb_state.dart';
import 'voice_command_router.dart';

/// ขนาดของ Orb (dp)
const double orbSize = 88;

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
  OrbState.idle => Icons.chat_bubble_outline,
  OrbState.listening => Icons.mic,
  OrbState.processing => Icons.hourglass_top,
  OrbState.speaking => Icons.volume_up,
  OrbState.offline => Icons.cloud_off,
  OrbState.error => Icons.error_outline,
};

/// ตำแหน่งของน้องหมึกที่ผู้ใช้ลากไปวาง (จำไว้ในการตั้งค่า)
@immutable
class OrbPlace {
  const OrbPlace({this.left = false, this.lift = 0});

  /// true = เกาะขอบซ้าย
  final bool left;

  /// ความสูงจากตำแหน่งปกติ (dp)
  final double lift;
}

final orbPlaceProvider = Provider<OrbPlace>((ref) {
  final (left, lift) = ref.watch(
    settingsProvider.select((s) => (s.orbLeft, s.orbLift)),
  );
  return OrbPlace(left: left, lift: lift);
});

/// หน้าที่มี CS Orb ลอยอยู่ (ใช้เป็น builder ของ ShellRoute)
///
/// เริ่มที่มุมขวาล่าง ลากไปวางที่อื่นได้เมื่อบังปุ่ม ปล่อยแล้วเกาะขอบซ้ายหรือขวา
class OrbShell extends ConsumerStatefulWidget {
  const OrbShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OrbShell> createState() => _OrbShellState();
}

class _OrbShellState extends ConsumerState<OrbShell> {
  static const double _margin = 16;

  /// ระยะที่ลากอยู่ตอนนี้ (null = ไม่ได้ลาก)
  Offset? _drag;

  void _drop(OrbPlace place, Size size, double maxLift) {
    final drag = _drag;
    if (drag == null) return;
    final travel = size.width - orbSize - _margin * 2;
    final fromLeft = (place.left ? 0 : travel) + drag.dx;
    ref
        .read(settingsProvider.notifier)
        .setOrbPlace(
          left: fromLeft < travel / 2,
          lift: (place.lift - drag.dy).clamp(0.0, maxLift),
        );
    setState(() => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final place = ref.watch(orbPlaceProvider);
    final visible = ref.watch(settingsProvider.select((s) => s.orbVisible));
    final drag = _drag ?? Offset.zero;
    final delegate = GoRouter.of(context).routerDelegate;
    return HomeOnBack(
      child: ListenableBuilder(
        listenable: delegate,
        builder: (context, child) => LayoutBuilder(
          builder: (context, box) {
            // หน้าหลักมีแถบหัวข้อด้านล่าง ให้ลอยเหนือแถบ
            final bar = topRoutePath(delegate.currentConfiguration) == '/'
                ? homeBarHeight(context)
                : 0.0;
            final size = box.biggest;
            // ไม่ให้ลอยไปทับแถบหัวของหน้า
            final maxLift = math.max(
              0.0,
              size.height - padding.vertical - kToolbarHeight - bar - 160,
            );
            final lift = (place.lift - drag.dy).clamp(0.0, maxLift);
            return Stack(
              children: [
                Positioned.fill(child: widget.child),
                if (visible)
                  Positioned(
                    left: place.left ? _margin + padding.left + drag.dx : null,
                    right: place.left
                        ? null
                        : _margin + padding.right - drag.dx,
                    bottom: _margin + padding.bottom + bar + lift,
                    child: GestureDetector(
                      key: const Key('orbDrag'),
                      excludeFromSemantics: true,
                      onPanStart: (_) => setState(() => _drag = Offset.zero),
                      onPanUpdate: (d) => setState(
                        () => _drag = (_drag ?? Offset.zero) + d.delta,
                      ),
                      onPanEnd: (_) => _drop(place, size, maxLift),
                      onPanCancel: () => setState(() => _drag = null),
                      child: CsOrb(alignStart: place.left),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// CS Orb: แตะ = แผงปุ่มลัด 2x2, กดค้าง = ฟังคำสั่งเสียง
class CsOrb extends ConsumerStatefulWidget {
  const CsOrb({super.key, this.alignStart = false});

  /// true = อยู่ขอบซ้าย ข้อความจึงชิดซ้าย
  final bool alignStart;

  @override
  ConsumerState<CsOrb> createState() => _CsOrbState();
}

class _CsOrbState extends ConsumerState<CsOrb> {
  StreamSubscription<double>? _levelSub;
  final List<double> _levels = List.filled(7, 0.0, growable: true);
  bool _focused = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = Motion.reduced(context);
  }

  @override
  void dispose() {
    _levelSub?.cancel();
    super.dispose();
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
    ref.listen(orbStateProvider, (prev, next) => _syncLevels(next));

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
      crossAxisAlignment: widget.alignStart
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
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
              child: _OrbBody(
                state: state,
                level: _reduceMotion ? 0 : _level,
                focused: _focused,
                tokens: t,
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
              // แสดงเฉพาะตอนฟัง ตอนอื่นใต้ตัวว่างไว้ น้องหมึกจึงดูลอย
              painter: state == OrbState.listening
                  ? _SpectrumPainter(
                      levels: _reduceMotion
                          ? List.filled(_levels.length, 0.5)
                          : List.of(_levels),
                      active: true,
                      color: t.accent,
                      idleColor: t.border,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// น้องหมึก + ป้ายไอคอนสถานะ (ไม่สื่อสถานะด้วยสีหรือท่าทางอย่างเดียว)
class _OrbBody extends StatelessWidget {
  const _OrbBody({
    required this.state,
    required this.level,
    required this.focused,
    required this.tokens,
  });

  final OrbState state;
  final double level;
  final bool focused;
  final ColorTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Container(
      key: const Key('orbBody'),
      width: orbSize,
      height: orbSize,
      foregroundDecoration: focused
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(context.appStyle.cardRadius),
              border: Border.all(color: t.focus, width: 4),
            )
          : null,
      child: Stack(
        children: [
          Positioned.fill(
            child: OctopusMascot(state: state, size: orbSize, level: level),
          ),
          Positioned(
            left: 0,
            top: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                shape: BoxShape.circle,
                border: Border.all(color: t.border, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  orbStateIcon(state),
                  key: Key('orbIcon_${state.name}'),
                  size: 16,
                  color: t.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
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

/// ซ่อนน้องหมึก บอกวิธีเปิดคืน และกดเรียกกลับได้ทันที
OrbShortcut get _hideOrbShortcut => OrbShortcut(
  id: 'hide_orb',
  icon: Icons.visibility_off_outlined,
  label: (l10n) => l10n.orbHide,
  action: (context, ref) async {
    final l10n = AppLocalizations.of(context);
    // Orb หายไปแล้ว ref ใช้ต่อไม่ได้ จึงเก็บ notifier ไว้ก่อน
    final settings = ref.read(settingsProvider.notifier);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('orbHiddenNote'),
          duration: const Duration(seconds: 8),
          persist: false,
          content: Text(l10n.orbHiddenNote),
          action: SnackBarAction(
            label: l10n.orbShowAgain,
            onPressed: () => settings.setOrbVisible(true),
          ),
        ),
      );
    await settings.setOrbVisible(false);
  },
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
    final featured = ref.watch(featureRegistryProvider).featuredOrbShortcuts;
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
            // ปุ่มซ่อนอยู่บนสุด เห็นทันทีไม่ต้องเลื่อนแผง
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.orbShortcutsTitle, style: text.titleMedium),
                ),
                TextButton.icon(
                  key: const Key('hideOrbButton'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: Icon(_hideOrbShortcut.icon),
                  label: Text(l10n.orbHide),
                  onPressed: () => Navigator.of(context).pop(_hideOrbShortcut),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final shortcut in featured) ...[
              AppButton(
                key: Key('orbShortcut_${shortcut.id}'),
                label: shortcut.label(l10n),
                icon: shortcut.icon,
                expand: true,
                onPressed: () => Navigator.of(context).pop(shortcut),
              ),
              const SizedBox(height: 12),
            ],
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
