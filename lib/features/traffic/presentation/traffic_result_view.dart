import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/online_insight_section.dart';
import '../../../core/accessibility/color_name_label.dart';
import '../../../core/accessibility/colorsym_symbol.dart';
import '../../../core/accessibility/thai_voice_help.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/ai_mode.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/metrics/metrics_service.dart';
import '../../../core/storage/settings_store.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/data/analysis_history_repository.dart';
import '../../../core/widgets/zoomable_photo.dart';
import '../application/curb_marking_analyzer.dart';
import '../application/traffic_light_model.dart';
import '../application/traffic_signal_classifier.dart';
import 'signal_shape.dart';
import 'traffic_banner.dart';
import '../../../core/ui/on_off_switch_tile.dart';
import '../../../core/ui/appear.dart';

enum TrafficMode { signal, curb }

final trafficSignalClassifierProvider = Provider(
  (ref) => const TrafficSignalClassifier(),
);
final curbMarkingAnalyzerProvider = Provider(
  (ref) => const CurbMarkingAnalyzer(),
);

/// ข้อความของผลแต่ละแบบ
String signalLightName(AppLocalizations l10n, TrafficSignal s) => switch (s) {
  TrafficSignal.red => l10n.trafficRedLight,
  TrafficSignal.yellow => l10n.trafficYellowLight,
  TrafficSignal.green => l10n.trafficGreenLight,
  TrafficSignal.unknown => l10n.trafficUnknownLight,
};

String signalAction(AppLocalizations l10n, TrafficSignal s) => switch (s) {
  TrafficSignal.red => l10n.trafficRedAction,
  TrafficSignal.yellow => l10n.trafficYellowAction,
  TrafficSignal.green => l10n.trafficGreenAction,
  TrafficSignal.unknown => l10n.trafficUnknownAction,
};

String curbTitle(AppLocalizations l10n, CurbMarking m) => switch (m) {
  CurbMarking.redWhite => l10n.curbRedWhite,
  CurbMarking.yellowWhite => l10n.curbYellowWhite,
  CurbMarking.blackWhite => l10n.curbBlackWhite,
  CurbMarking.yellow => l10n.curbYellow,
  CurbMarking.unknown => l10n.curbUnknown,
};

String curbMeaning(AppLocalizations l10n, CurbMarking m) => switch (m) {
  CurbMarking.redWhite => l10n.curbRedWhiteMeaning,
  CurbMarking.yellowWhite => l10n.curbYellowWhiteMeaning,
  CurbMarking.blackWhite => l10n.curbBlackWhiteMeaning,
  CurbMarking.yellow => l10n.curbYellowMeaning,
  CurbMarking.unknown => l10n.curbUnknownMeaning,
};

/// ข้อความที่อ่านออกเสียง (ลงท้ายด้วยคำเตือนให้สังเกตจริงเสมอ)
String spokenSignal(AppLocalizations l10n, TrafficSignal s) =>
    s == TrafficSignal.unknown
    ? '${l10n.trafficUnknownLight} ${l10n.trafficUnknownHelp} ${l10n.disclaimerTraffic}'
    : l10n.trafficSpoken(signalLightName(l10n, s), signalAction(l10n, s));

String spokenCurb(AppLocalizations l10n, CurbMarking m) =>
    '${curbTitle(l10n, m)} ${curbMeaning(l10n, m)} ${l10n.curbReference}';

/// id ของสีอ้างอิง (ใช้แสดงชื่อสีพร้อม ColorSym)
const _signalColorId = {
  TrafficSignal.red: 'red',
  TrafficSignal.yellow: 'yellow',
  TrafficSignal.green: 'green',
};

const _curbColorId = {
  CurbColor.red: 'red',
  CurbColor.yellow: 'yellow',
  CurbColor.white: 'white',
  CurbColor.black: 'black',
};

/// Screen 08 ผล: สัญญาณไฟ หรือเครื่องหมายขอบทางเท้า ในกรอบเล็ง
class TrafficResultView extends ConsumerStatefulWidget {
  const TrafficResultView({
    super.key,
    required this.bytes,
    required this.image,
    required this.onRetake,
    required this.onPickAnother,
  });

  final Uint8List bytes;
  final img.Image image;
  final VoidCallback onRetake;
  final VoidCallback onPickAnother;

  @override
  ConsumerState<TrafficResultView> createState() => _TrafficResultViewState();
}

class _TrafficResultViewState extends ConsumerState<TrafficResultView> {
  TrafficMode _mode = TrafficMode.signal;
  Offset _point = const Offset(0.5, 0.5);
  late TrafficSignalResult _signal;
  late CurbMarkingResult _curb;
  bool _saveImage = false;
  bool _saving = false;
  bool _saved = false;
  SpeakOutcome? _voiceProblem;
  late final TtsService _tts;

  /// ผลของโมเดล AI (ตัวช่วยเสริม) ของจุดที่เลือกปัจจุบัน
  TrafficLightModelResult? _modelResult;
  Offset? _modelPoint;

  double get _aim => _mode == TrafficMode.signal
      ? TrafficSignalClassifier.aimFraction
      : CurbMarkingAnalyzer.aimFraction;

  @override
  void initState() {
    super.initState();
    // อ่านไว้ตั้งแต่ต้น: dispose ใช้ ref ไม่ได้ (เดิมพังเมื่อปิดอ่านออกเสียงอัตโนมัติ)
    _tts = ref.read(ttsServiceProvider);
    _analyze();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
    // โหลดโมเดลแล้วรันหลังเฟรมแรก ไม่ให้หน้าผลค้างตอนเปิด
    ref.listenManual(
      trafficLightModelProvider,
      (_, _) => _scheduleModel(),
      fireImmediately: true,
    );
  }

  void _scheduleModel() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _runModel());
  }

  void _runModel() {
    if (!mounted) return;
    final model = ref.read(trafficLightModelProvider).value;
    if (model == null || _modelPoint == _point && _modelResult != null) return;
    final point = _point;
    try {
      final result = ref
          .read(metricsServiceProvider)
          .measure(
            'traffic_model',
            'offline',
            () => TrafficLightModelRunner.run(
              model,
              widget.image,
              cx: point.dx,
              cy: point.dy,
            ),
          );
      setState(() {
        _modelResult = result;
        _modelPoint = point;
      });
    } catch (e) {
      debugPrint('traffic model failed: $e');
    }
  }

  @override
  void didUpdateWidget(TrafficResultView old) {
    super.didUpdateWidget(old);
    if (!identical(old.image, widget.image)) {
      _point = const Offset(0.5, 0.5);
      _changed();
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _analyze() {
    final metrics = ref.read(metricsServiceProvider);
    const mode = 'offline';
    _signal = metrics.measure(
      'traffic',
      mode,
      () => ref
          .read(trafficSignalClassifierProvider)
          .classify(widget.image, cx: _point.dx, cy: _point.dy),
    );
    _curb = metrics.measure(
      'traffic_curb',
      mode,
      () => ref
          .read(curbMarkingAnalyzerProvider)
          .analyze(widget.image, cx: _point.dx, cy: _point.dy),
    );
  }

  void _changed() {
    setState(() {
      _analyze();
      _saved = false;
      if (_modelPoint != _point) _modelResult = null;
    });
    _autoSpeak();
    _scheduleModel();
  }

  void _autoSpeak() {
    if (mounted && ref.read(settingsProvider).autoSpeak) _speak();
  }

  Future<void> _speak() async {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final outcome = await _tts.speak(
      _mode == TrafficMode.signal
          ? spokenSignal(l10n, _signal.signal)
          : spokenCurb(l10n, _curb.marking),
      languageCode: lang,
      rate: ref.read(settingsProvider).speechRate,
    );
    if (!mounted) return;
    // ไม่มีเสียงออก: แสดงสาเหตุและวิธีแก้ พูดได้แล้วก็ซ่อนคำแนะนำ
    setState(
      () => _voiceProblem = outcome == SpeakOutcome.spoken ? null : outcome,
    );
  }

  String _summary(AppLocalizations l10n) => _mode == TrafficMode.signal
      ? '${signalLightName(l10n, _signal.signal)}: ${signalAction(l10n, _signal.signal)}'
      : curbTitle(l10n, _curb.marking);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(analysisHistoryRepositoryProvider)
          .saveTrafficAnalysis(
            signal: _mode == TrafficMode.signal
                ? _signal.signal.name
                : 'curb_${_curb.marking.name}',
            confidence: _mode == TrafficMode.signal
                ? _signal.confidence
                : _curb.confidence,
            source: AiMode.offline.name,
            summaryTh: _summary(lookupAppLocalizations(const Locale('th'))),
            summaryEn: _summary(lookupAppLocalizations(const Locale('en'))),
            saveImage: _saveImage,
            imageBytes: widget.bytes,
          );
      if (!mounted) return;
      setState(() => _saved = true);
      messenger.showSnackBar(SnackBar(content: Text(l10n.resultSaved)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.resultSaveError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final imageSize = Size(
      widget.image.width.toDouble(),
      widget.image.height.toDouble(),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.trafficTitle)),
      body: Column(
        children: [
          const TrafficSafetyBanner(),
          Expanded(
            flex: 2,
            child: ZoomablePhoto(
              tapAreaKey: const Key('trafficTapArea'),
              bytes: widget.bytes,
              imageSize: imageSize,
              semanticLabel: l10n.trafficTapHint,
              onSelect: (f) {
                _point = f;
                _changed();
              },
              overlayBuilder: (context, viewport) {
                // กรอบวัดเป็นพื้นที่บนภาพ จึงขยายตามซูม (เส้นขอบหนาคงที่)
                final rect = viewport.imageRect;
                final side = rect.shortestSide * _aim;
                final c = viewport.at(_point);
                return [
                  Positioned(
                    left: c.dx - side / 2,
                    top: c.dy - side / 2,
                    width: side,
                    height: side,
                    child: IgnorePointer(
                      child: Container(
                        key: const Key('trafficResultAim'),
                        decoration: BoxDecoration(
                          border: Border.all(color: t.surface, width: 4),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: t.textPrimary, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ];
              },
            ),
          ),
          Expanded(
            flex: 3,
            child: Material(
              color: t.surface,
              child: SafeArea(
                top: false,
                child: ListView(
                  key: const Key('trafficResultList'),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    SegmentedButton<TrafficMode>(
                      key: const Key('trafficModeSwitch'),
                      segments: [
                        ButtonSegment(
                          value: TrafficMode.signal,
                          icon: const Icon(Icons.traffic_outlined),
                          label: Text(
                            l10n.trafficModeSignal,
                            key: const Key('trafficModeSignal'),
                          ),
                        ),
                        ButtonSegment(
                          value: TrafficMode.curb,
                          icon: const Icon(Icons.add_road),
                          label: Text(
                            l10n.trafficModeCurb,
                            key: const Key('trafficModeCurb'),
                          ),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (s) {
                        _mode = s.single;
                        _changed();
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.touch_app_outlined, color: t.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.trafficTapHint,
                            style: text.bodyMedium?.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // การ์ดผลเลื่อนขึ้น + ค่อย ๆ ชัด เมื่อเลือกจุดหรือโหมดใหม่
                    Appear(
                      key: ValueKey((_mode, _point)),
                      child: _mode == TrafficMode.signal
                          ? _SignalResult(result: _signal)
                          : _CurbResult(result: _curb),
                    ),
                    if (_mode == TrafficMode.signal) ...[
                      const SizedBox(height: 12),
                      _ModelOpinion(
                        status: ref.watch(trafficLightModelProvider),
                        result: _modelResult,
                        colorSignal: _signal.signal,
                      ),
                    ],
                    if (_voiceProblem case final problem?) ...[
                      const SizedBox(height: 12),
                      VoiceHelp(
                        problem: problem,
                        key: const Key('thaiVoiceHelp'),
                        onDismiss: () => setState(() => _voiceProblem = null),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OnlineInsightSection(
                      featureId: 'traffic',
                      image: widget.image,
                    ),
                    OnOffSwitchTile(
                      switchKey: const Key('saveImageSwitch'),
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.image_outlined),
                      title: Text(l10n.resultSaveImage),
                      subtitle: Text(l10n.resultSaveImageHint),
                      value: _saveImage,
                      onChanged: (v) => setState(() => _saveImage = v),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        AppButton(
                          key: const Key('speakAgainButton'),
                          label: l10n.resultSpeakAgain,
                          icon: Icons.volume_up_outlined,
                          onPressed: _speak,
                        ),
                        AppButton(
                          key: const Key('saveButton'),
                          label: _saved ? l10n.resultSaved : l10n.resultSave,
                          icon: _saved ? Icons.check : Icons.save_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: _saved || _saving ? null : _save,
                        ),
                        AppButton(
                          key: const Key('retakeButton'),
                          label: l10n.photoRetake,
                          icon: Icons.photo_camera_outlined,
                          onPressed: widget.onRetake,
                        ),
                        AppButton(
                          key: const Key('pickAnotherButton'),
                          label: l10n.photoPickAnother,
                          icon: Icons.photo_library_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: widget.onPickAnother,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

ColorReference? _ref(WidgetRef ref, String? id) {
  if (id == null) return null;
  for (final r in ref.read(colorClassifierProvider).references) {
    if (r.id == id) return r;
  }
  return null;
}

/// ผลสัญญาณไฟ: รูปทรง + ข้อความใหญ่ + ตำแหน่งดวงไฟ
class _SignalResult extends ConsumerWidget {
  const _SignalResult({required this.result});

  final TrafficSignalResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final s = result.signal;
    final colorRef = _ref(ref, _signalColorId[s]);
    final fill = switch (s) {
      TrafficSignal.red => t.error,
      TrafficSignal.yellow => t.warning,
      TrafficSignal.green => t.success,
      TrafficSignal.unknown => t.surfaceVariant,
    };
    final icon = switch (s) {
      TrafficSignal.red => Icons.front_hand_outlined,
      TrafficSignal.yellow => Icons.warning_amber_rounded,
      TrafficSignal.green => Icons.directions_walk,
      TrafficSignal.unknown => Icons.question_mark,
    };
    final percent = (result.confidence * 100).round();

    return Semantics(
      key: const Key('signalResult'),
      container: true,
      liveRegion: true,
      label: [
        signalAction(l10n, s),
        signalLightName(l10n, s),
        if (s == TrafficSignal.unknown) l10n.trafficUnknownHelp,
        l10n.trafficConfidence(percent),
      ].join(' '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 112,
                child: CustomPaint(
                  key: Key('signalShape_${s.name}'),
                  painter: SignalShapePainter(
                    signal: s,
                    fill: fill,
                    outline: t.textPrimary,
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: t.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: t.textPrimary, width: 2),
                      ),
                      child: Icon(icon, size: 32, color: t.textPrimary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signalAction(l10n, s),
                      key: const Key('trafficAction'),
                      style: text.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (colorRef != null) ...[
                          ColorSymSymbol(code: colorRef.colorSymCode, size: 28),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            signalLightName(l10n, s),
                            key: const Key('trafficLight'),
                            style: text.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      l10n.trafficConfidence(percent),
                      key: const Key('trafficConfidence'),
                      style: text.bodyMedium?.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (s == TrafficSignal.unknown)
            Text(
              l10n.trafficUnknownHelp,
              key: const Key('trafficUnknownHelp'),
              style: text.titleMedium,
            )
          else
            _LampPosition(signal: s),
        ],
      ),
    );
  }
}

/// ตำแหน่งดวงไฟในโคมแนวตั้ง (บน แดง / กลาง เหลือง / ล่าง เขียว)
class _LampPosition extends StatelessWidget {
  const _LampPosition({required this.signal});

  final TrafficSignal signal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final lamps = [
      (TrafficSignal.red, l10n.trafficPositionTop),
      (TrafficSignal.yellow, l10n.trafficPositionMiddle),
      (TrafficSignal.green, l10n.trafficPositionBottom),
    ];
    final description = switch (signal) {
      TrafficSignal.red => l10n.trafficPositionRed,
      TrafficSignal.yellow => l10n.trafficPositionYellow,
      _ => l10n.trafficPositionGreen,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
            border: Border.all(color: t.border, width: 2),
          ),
          child: Column(
            children: [
              for (final (s, label) in lamps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        key: Key('lamp_${s.name}${s == signal ? '_on' : ''}'),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: s == signal ? t.textPrimary : null,
                          border: Border.all(color: t.textPrimary, width: 2),
                        ),
                        child: s == signal
                            ? Icon(Icons.check, size: 16, color: t.surface)
                            : null,
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 48,
                        child: Text(
                          label,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: s == signal
                                ? FontWeight.w800
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.trafficPositionTitle, style: text.titleSmall),
              const SizedBox(height: 4),
              Text(
                description,
                key: const Key('trafficPosition'),
                style: text.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ผลเครื่องหมายขอบทางเท้า: ชื่อ + สีที่พบ (ColorSym) + ความหมาย + ข้อความอ้างอิง
class _CurbResult extends ConsumerWidget {
  const _CurbResult({required this.result});

  final CurbMarkingResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final m = result.marking;
    final colors = [for (final c in result.colors) ?_ref(ref, _curbColorId[c])];
    return Column(
      key: const Key('curbResult'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          header: true,
          child: Row(
            children: [
              Icon(
                m == CurbMarking.unknown ? Icons.question_mark : Icons.add_road,
                size: 36,
                color: t.textPrimary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  curbTitle(l10n, m),
                  key: const Key('curbTitle'),
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (colors.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l10n.trafficColorsFound, style: text.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final c in colors)
                ColorNameLabel.reference(c, style: text.bodyLarge),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Text(
          curbMeaning(l10n, m),
          key: const Key('curbMeaning'),
          style: text.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.trafficConfidence((result.confidence * 100).round()),
          style: text.bodyMedium?.copyWith(color: t.textSecondary),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.menu_book_outlined, size: 18, color: t.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.curbReference,
                key: const Key('curbReference'),
                style: text.bodySmall?.copyWith(color: t.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// ความเห็นเสริมจากโมเดล AI: ไฟสีอะไร / ไม่พบไฟ / ไม่แน่ใจ และตรงกับผลวิเคราะห์สีหรือไม่
class _ModelOpinion extends ConsumerWidget {
  const _ModelOpinion({
    required this.status,
    required this.result,
    required this.colorSignal,
  });

  final AsyncValue<TrafficLightModel?> status;
  final TrafficLightModelResult? result;
  final TrafficSignal colorSignal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final r = result;
    final unavailable = status.hasValue && status.value == null;

    final (IconData icon, String message) = switch (r?.verdict) {
      _ when unavailable => (Icons.block, l10n.trafficModelUnavailable),
      null => (Icons.hourglass_empty, l10n.trafficModelLoading),
      TrafficModelVerdict.red => (
        Icons.front_hand_outlined,
        l10n.trafficModelSaysRed,
      ),
      TrafficModelVerdict.yellow => (
        Icons.warning_amber_rounded,
        l10n.trafficModelSaysYellow,
      ),
      TrafficModelVerdict.green => (
        Icons.directions_walk,
        l10n.trafficModelSaysGreen,
      ),
      TrafficModelVerdict.noLight => (
        Icons.visibility_off_outlined,
        l10n.trafficModelNoLight,
      ),
      TrafficModelVerdict.unsure => (
        Icons.question_mark,
        l10n.trafficModelUnsure(
          (r!.confidence * 100).round(),
          (TrafficLightModelRunner.minConfidence * 100).round(),
        ),
      ),
    };
    final modelSignal = r?.signal;
    final colorRef = _ref(ref, _signalColorId[modelSignal]);

    // เทียบกับผลวิเคราะห์สีเมื่อมีฝั่งใดฝั่งหนึ่งฟันธง (ไม่แน่ใจไม่นับ)
    final colorKnown = colorSignal != TrafficSignal.unknown;
    final modelDecided =
        r != null && r.verdict != TrafficModelVerdict.unsure && !unavailable;
    final bool? agree = modelDecided && (colorKnown || modelSignal != null)
        ? modelSignal == (colorKnown ? colorSignal : null)
        : null;

    final lines = [
      l10n.trafficModelTitle,
      message,
      if (modelDecided) l10n.trafficConfidence((r.confidence * 100).round()),
      if (agree == true) l10n.trafficModelAgree,
      if (agree == false) l10n.trafficModelDisagree,
      l10n.trafficModelNote,
    ];

    return Semantics(
      key: const Key('trafficModelOpinion'),
      container: true,
      liveRegion: true,
      label: lines.join(' '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border.all(color: t.border, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy_outlined, color: t.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.trafficModelTitle, style: text.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, size: 28, color: t.textPrimary),
                const SizedBox(width: 8),
                if (colorRef != null) ...[
                  ColorSymSymbol(code: colorRef.colorSymCode, size: 24),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    message,
                    key: Key('trafficModel_${r?.verdict.name ?? 'none'}'),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            if (modelDecided) ...[
              const SizedBox(height: 4),
              Text(
                l10n.trafficConfidence((r.confidence * 100).round()),
                key: const Key('trafficModelConfidence'),
                style: text.bodyMedium?.copyWith(color: t.textSecondary),
              ),
            ],
            if (agree != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    agree ? Icons.check_circle_outline : Icons.error_outline,
                    color: t.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      agree
                          ? l10n.trafficModelAgree
                          : l10n.trafficModelDisagree,
                      key: Key(
                        agree ? 'trafficModelAgree' : 'trafficModelDisagree',
                      ),
                      style: text.bodyLarge?.copyWith(
                        fontWeight: agree ? null : FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.trafficModelNote,
              style: text.bodySmall?.copyWith(color: t.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
