import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/online_insight_section.dart';
import '../../../core/accessibility/color_name_label.dart';
import '../../../core/accessibility/thai_voice_help.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/ai_mode.dart';
import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/metrics/metrics_service.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/storage/settings_store.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../core/widgets/result_action_bar.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/disclaimer_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/data/analysis_history_repository.dart';
import '../../smart_analysis/application/last_result.dart';
import '../../../core/widgets/zoomable_photo.dart';
import '../../../core/ai/offline/tm_image_input.dart';
import '../application/mango_ripeness_model.dart';
import '../application/banana_ripeness_model.dart';
import '../../../core/widgets/status_badge.dart';
import '../application/meat_freshness_model.dart';
import '../../../core/storage/app_settings.dart';
import 'meat_model_opinion.dart';
import '../application/ripeness_analyzer.dart';
import '../application/ripeness_rules.dart';
import 'food_labels.dart';
import '../../../core/ui/on_off_switch_tile.dart';
import '../../../core/ui/appear.dart';

final foodPipelineProvider = Provider<AnalysisPipeline>(
  (ref) =>
      AnalysisPipeline(ref.watch(colorClassifierProvider), feature: 'food'),
);

final ripenessAnalyzerProvider = Provider((ref) => const RipenessAnalyzer());

/// ชื่อกลุ่มสี (มาจากสีอ้างอิง เพื่อให้ตรงกับชื่อที่แสดงคู่กับ ColorSym)
String classNames(
  List<String> ids,
  FoodType food,
  List<ColorReference> refs,
  String lang,
) {
  String nameOf(String id) {
    final refId = food.classes.firstWhere((c) => c.id == id).refId;
    final r = refs.firstWhere((r) => r.id == refId);
    return lang == 'th' ? r.nameTh : r.nameEn;
  }

  return ids.map(nameOf).join(' + ');
}

/// ข้อความที่อ่านออกเสียง (ลงท้ายด้วยคำเตือนความปลอดภัยของอาหารเสมอ)
String spokenFood(
  AppLocalizations l10n,
  FoodType food, {
  RipenessResult? ripeness,
  BananaRipenessResult? bananaModel,
  MeatFreshnessResult? meatModel,
  required AnalysisResult color,
}) {
  final lang = l10n.localeName;
  if (bananaModel != null) {
    return '${food.name(lang)} ${bananaVerdictText(l10n, bananaModel)} '
        '${l10n.disclaimerFood}';
  }
  if (meatModel != null) {
    return '${meatSpokenLevel(l10n, food.name(lang), meatModel)} '
        '${l10n.disclaimerFood}';
  }
  final ref = color.match.reference;
  final main = food.kind == FoodKind.meat || ripeness == null
      ? l10n.foodSpokenMeat(
          food.name(lang),
          lang == 'th' ? ref.nameTh : ref.nameEn,
        )
      : _spokenStage(l10n, food.name(lang), ripeness.stage);
  return '$main ${l10n.disclaimerFood}';
}

String _spokenStage(AppLocalizations l10n, String food, RipenessStage stage) =>
    switch (stage) {
      RipenessStage.unripe => l10n.foodSpokenUnripe(food),
      RipenessStage.ripening => l10n.foodSpokenRipening(food),
      RipenessStage.ripe => l10n.foodSpokenRipe(food),
      RipenessStage.overripe => l10n.foodSpokenOverripe(food),
      RipenessStage.unknown => l10n.foodSpokenUnknown(food),
    };

/// Screen 06 ผล: ความสุกของผลไม้ หรือสีเนื้อสัตว์ + รายการตรวจเอง
class FoodResultView extends ConsumerStatefulWidget {
  const FoodResultView({
    super.key,
    required this.food,
    required this.bytes,
    required this.image,
    required this.onRetake,
    required this.onPickAnother,
  });

  final FoodType food;
  final Uint8List bytes;
  final img.Image image;
  final VoidCallback onRetake;
  final VoidCallback onPickAnother;

  @override
  ConsumerState<FoodResultView> createState() => _FoodResultViewState();
}

class _FoodResultViewState extends ConsumerState<FoodResultView> {
  Offset _point = const Offset(0.5, 0.5);
  late AnalysisResult _color;
  RipenessResult? _ripeness;
  bool _saveImage = false;
  bool _saving = false;
  bool _saved = false;
  SpeakOutcome? _voiceProblem;
  late final TtsService _tts;
  MangoRipenessResult? _modelResult;
  Offset? _modelPoint;
  MeatFreshnessResult? _meatResult;
  Offset? _meatPoint;
  final Set<MeatModelKind> _meatListening = {};
  BananaRipenessResult? _bananaResult;
  Offset? _bananaPoint;

  bool get _isMeat => widget.food.kind == FoodKind.meat;

  /// การ์ดโมเดลมะม่วง (ทดลอง) แสดงเฉพาะหน้าผลมะม่วงเมื่อเปิดในตั้งค่า
  late final bool _mangoModelOn =
      widget.food.id == 'mango' &&
      ref.read(settingsProvider).mangoRipenessModel;

  /// โมเดลกล้วย (ทดลอง) เป็นผลหลักของหน้าผลกล้วยเมื่อเปิดในตั้งค่า
  /// ปิดแล้ว หรือเครื่องโหลดโมเดลไม่ได้ ใช้ผลจากกฎสีแบบเดิม
  late final bool _bananaModelOn =
      widget.food.id == 'banana' &&
      ref.read(settingsProvider).bananaRipenessModel;

  /// โมเดลกล้วยโหลดไม่ได้ (null) = กลับไปใช้กฎสี
  bool get _bananaUnavailable {
    final s = ref.read(bananaRipenessModelProvider);
    return s.hasValue && s.value == null;
  }

  /// ผลหลักมาจากโมเดลกล้วย (ยังโหลดอยู่ก็นับ เพื่อไม่ให้ผลสลับไปมา)
  bool get _bananaPrimary => _bananaModelOn && !_bananaUnavailable;

  /// ระดับความสดจากโมเดลเนื้อสัตว์ (ทดลอง) เป็นผลหลักของหน้าเนื้อสัตว์
  /// เมื่อเปิดในตั้งค่า (ปิดแล้วไม่มีระดับ เพราะเนื้อไม่มีกฎสี)
  late final bool _meatModelOn =
      _isMeat && ref.read(settingsProvider).meatFreshnessModel;

  MeatModelKind get _meatKind => ref.read(settingsProvider).meatModelKind;

  /// โมเดลเนื้อที่เลือกโหลดไม่ได้ (null) = ไม่มีผลประเมินระดับ
  bool get _meatUnavailable {
    final s = ref.read(meatFreshnessModelProvider(_meatKind));
    return s.hasValue && s.value == null;
  }

  /// ผลหลักมาจากโมเดลเนื้อ (ยังโหลดอยู่ก็นับ จะอ่านออกเสียงเมื่อมีผล)
  bool get _meatPrimary => _meatModelOn && !_meatUnavailable;

  /// ผลโมเดลเนื้อของชนิดที่เลือกและจุดปัจจุบัน (null = ไม่มีผลระดับ)
  MeatFreshnessResult? get _currentMeat =>
      _meatPrimary && _meatPoint == _point && _meatResult?.kind == _meatKind
      ? _meatResult
      : null;

  @override
  void initState() {
    super.initState();
    // อ่านไว้ตั้งแต่ต้น: dispose ใช้ ref ไม่ได้ (เดิมพังตอนปิดหน้าเมื่อปิดอ่านออกเสียงอัตโนมัติ)
    _tts = ref.read(ttsServiceProvider);
    _analyze();
    WidgetsBinding.instance.addPostFrameCallback((_) => _publish());
    if (_mangoModelOn) {
      // โหลดโมเดลแล้วรันหลังเฟรมแรก ไม่ให้หน้าผลค้างตอนเปิด
      ref.listenManual(
        mangoRipenessModelProvider,
        (_, _) => _scheduleModel(),
        fireImmediately: true,
      );
    }
    if (_meatModelOn) _listenMeat(ref.read(settingsProvider).meatModelKind);
    if (_bananaModelOn) {
      ref.listenManual(bananaRipenessModelProvider, (_, next) {
        // โหลดไม่ได้: ผลหลักกลับเป็นกฎสี อ่านผลนั้นออกเสียงแทน
        if (next.hasValue && next.value == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {});
            if (ref.read(settingsProvider).autoSpeak) _speak();
          });
        }
        _scheduleBananaModel();
      }, fireImmediately: true);
    }
  }

  void _scheduleBananaModel() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _runBananaModel());
  }

  void _runBananaModel() {
    if (!mounted) return;
    final model = ref.read(bananaRipenessModelProvider).value;
    if (model == null || _bananaPoint == _point && _bananaResult != null) {
      return;
    }
    final point = _point;
    try {
      final result = ref
          .read(metricsServiceProvider)
          .measure(
            'food_model',
            'offline',
            () => BananaRipenessRunner.run(
              model,
              widget.image,
              cx: point.dx,
              cy: point.dy,
            ),
          );
      setState(() {
        _bananaResult = result;
        _bananaPoint = point;
      });
      // ผลหลักพร้อมแล้วจึงอ่านออกเสียง (ไม่อ่านผลกฎสีก่อน)
      if (ref.read(settingsProvider).autoSpeak) _speak();
    } catch (e) {
      debugPrint('banana model failed: $e');
    }
  }

  /// โหลดเฉพาะโมเดลเนื้อที่เลือก (โหลดครั้งแรกเมื่อผู้ใช้เลือก) แล้วรันหลังเฟรม
  void _listenMeat(MeatModelKind kind) {
    if (!_meatListening.add(kind)) return;
    ref.listenManual(meatFreshnessModelProvider(kind), (_, next) {
      // โหลดไม่ได้: ไม่มีผลระดับ อ่านผลสำรอง (สีที่วัดได้ + รายการตรวจ) แทน
      if (next.hasValue && next.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _meatKind != kind) return;
          setState(() {});
          if (ref.read(settingsProvider).autoSpeak) _speak();
        });
      }
      _scheduleMeatModel();
    }, fireImmediately: true);
  }

  void _scheduleMeatModel() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _runMeatModel());
  }

  void _runMeatModel() {
    if (!mounted) return;
    final kind = ref.read(settingsProvider).meatModelKind;
    final model = ref.read(meatFreshnessModelProvider(kind)).value;
    if (model == null) return;
    if (_meatPoint == _point && _meatResult?.kind == kind) return;
    final point = _point;
    try {
      final result = ref
          .read(metricsServiceProvider)
          .measure(
            'food_model',
            'offline',
            () => MeatFreshnessRunner.run(
              kind,
              model,
              widget.image,
              cx: point.dx,
              cy: point.dy,
            ),
          );
      setState(() {
        _meatResult = result;
        _meatPoint = point;
      });
      // ผลหลักพร้อมแล้วจึงอ่านออกเสียง
      if (ref.read(settingsProvider).autoSpeak) _speak();
    } catch (e) {
      debugPrint('meat model failed: $e');
    }
  }

  void _setMeatKind(MeatModelKind kind) {
    // state เปลี่ยนทันที (บันทึกลงเครื่องตามมา) จึงรันโมเดลใหม่ได้เลย
    ref.read(settingsProvider.notifier).setMeatModelKind(kind);
    _listenMeat(kind);
    _scheduleMeatModel();
    setState(() {});
  }

  void _scheduleModel() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _runModel());
  }

  void _runModel() {
    if (!mounted) return;
    final model = ref.read(mangoRipenessModelProvider).value;
    if (model == null || _modelPoint == _point && _modelResult != null) return;
    final point = _point;
    try {
      final result = ref
          .read(metricsServiceProvider)
          .measure(
            'food_model',
            'offline',
            () => MangoRipenessRunner.run(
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
      debugPrint('mango model failed: $e');
    }
  }

  @override
  void didUpdateWidget(FoodResultView old) {
    super.didUpdateWidget(old);
    if (!identical(old.image, widget.image)) {
      _point = const Offset(0.5, 0.5);
      // ผลโมเดลเป็นของภาพเก่า แม้จุดเดิมก็ต้องประเมินใหม่
      _modelResult = null;
      _meatResult = null;
      _bananaResult = null;
      _refresh();
      // แก้ provider ระหว่าง build ไม่ได้ จึงแจ้งผลหลังเฟรมนี้
      WidgetsBinding.instance.addPostFrameCallback((_) => _publish());
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _analyze() {
    final metrics = ref.read(metricsServiceProvider);
    final mode = AiMode.offline.name;
    _ripeness = null;
    if (_isMeat) {
      // เนื้อหมูรุ่นแรกวัดสีอย่างเดียว: จับเวลาการวัดสี
      _color = metrics.measure(
        'food',
        mode,
        () => ref
            .read(foodPipelineProvider)
            .analyze(widget.image, _point.dx, _point.dy),
      );
    } else {
      _color = ref
          .read(foodPipelineProvider)
          .analyze(widget.image, _point.dx, _point.dy);
      _ripeness = metrics.measure(
        'food',
        mode,
        () => ref
            .read(ripenessAnalyzerProvider)
            .analyze(widget.image, widget.food, cx: _point.dx, cy: _point.dy),
      );
    }
  }

  void _changed() {
    _refresh();
    _publish();
  }

  /// วิเคราะห์ภาพ/จุดปัจจุบันใหม่
  void _refresh() {
    setState(() {
      _analyze();
      _saved = false;
    });
    if (_mangoModelOn) _scheduleModel();
    if (_meatModelOn) _scheduleMeatModel();
    if (_bananaModelOn) _scheduleBananaModel();
  }

  void _publish() {
    if (!mounted) return;
    ref.read(lastAnalysisProvider.notifier).set(_color);
    // ผลหลักจากโมเดลกล้วย/เนื้อ: อ่านออกเสียงเมื่อโมเดลตอบแล้ว
    if (_bananaPrimary || _meatPrimary) return;
    if (ref.read(settingsProvider).autoSpeak) _speak();
  }

  Future<void> _speak() async {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final outcome = await _tts.speak(
      spokenFood(
        l10n,
        widget.food,
        ripeness: _ripeness,
        bananaModel: _bananaPrimary && _bananaPoint == _point
            ? _bananaResult
            : null,
        meatModel: _currentMeat,
        color: _color,
      ),
      languageCode: lang,
      rate: ref.read(settingsProvider).speechRate,
    );
    if (!mounted) return;
    // ไม่มีเสียงออก: แสดงสาเหตุและวิธีแก้ พูดได้แล้วก็ซ่อนคำแนะนำ
    setState(
      () => _voiceProblem = outcome == SpeakOutcome.spoken ? null : outcome,
    );
  }

  String _summary(String lang) {
    final l10n = lookupAppLocalizations(Locale(lang));
    final banana = _savedBanana;
    final meat = _currentMeat;
    final detail = _isMeat
        ? (meat != null ? meatLevelShort(l10n, meat) : l10n.meatNoLevel)
        : banana != null
        ? (banana.decided
              ? stageName(l10n, banana.stage)
              : l10n.bananaModelUncertainShort)
        : stageName(l10n, _ripeness!.stage);
    return '${widget.food.name(lang)}: $detail';
  }

  /// ผลโมเดลกล้วยที่ใช้เป็นผลหลักของจุดปัจจุบัน (null = ใช้กฎสี)
  BananaRipenessResult? get _savedBanana =>
      _bananaPrimary && _bananaPoint == _point ? _bananaResult : null;

  String _explanation(AppLocalizations l10n) {
    final r = _ripeness;
    return jsonEncode({
      if (r != null) ...{
        'shares': {
          for (final e in r.shares.entries)
            e.key: double.parse(e.value.toStringAsFixed(3)),
        },
        'coverage': double.parse(r.coverage.toStringAsFixed(3)),
        if (r.rule != null) 'rule': {'min': r.rule!.min, 'max': r.rule!.max},
        if (_savedBanana case final b?)
          'banana_model': {
            'verdict': b.verdict.name,
            'top': b.top.name,
            'confidence': double.parse(b.confidence.toStringAsFixed(3)),
          },
        if (_modelResult case final m?)
          'mango_model': {
            'verdict': m.verdict.name,
            'top': m.top.name,
            'confidence': double.parse(m.confidence.toStringAsFixed(3)),
          },
      } else ...{
        'checks': ['smell', 'texture', 'expiry', 'storage', 'color'],
        if (_currentMeat case final m?)
          'meat_model': {
            'model': m.kind.name,
            'verdict': m.verdict.name,
            'top': m.top.name,
            'confidence': double.parse(m.confidence.toStringAsFixed(3)),
          },
      },
      'disclaimer': l10n.disclaimerFood,
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final r = _ripeness;
    final banana = _savedBanana;
    final meat = _currentMeat;
    setState(() => _saving = true);
    try {
      await ref
          .read(analysisHistoryRepositoryProvider)
          .saveFoodAnalysis(
            _color,
            foodType: widget.food.id,
            // เนื้อสัตว์: ระดับจากโมเดล (meat_fresh, meat_uncertain, ...)
            stage:
                banana?.stage.name ??
                r?.stage.name ??
                (meat != null ? 'meat_${meat.verdict.name}' : 'color_only'),
            confidence:
                banana?.confidence ??
                r?.confidence ??
                meat?.confidence ??
                _color.match.confidence,
            explanation: _explanation(l10n),
            summaryTh: _summary('th'),
            summaryEn: _summary('en'),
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

  /// เหมือน [_bananaUnavailable] แต่ watch เพื่อวาดใหม่เมื่อโหลดเสร็จ
  bool get _bananaUnavailableWatch {
    final s = ref.watch(bananaRipenessModelProvider);
    return s.hasValue && s.value == null;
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
    final foodName = widget.food.name(l10n.localeName);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.foodResultTitle(foodName))),
      bottomNavigationBar: ResultActionBar(
        saved: _saved,
        saving: _saving,
        onSave: _save,
        onRetake: widget.onRetake,
        onPickAnother: widget.onPickAnother,
        onSpeak: _speak,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: DisclaimerBanner(
              key: const Key('foodDisclaimer'),
              message: l10n.disclaimerFood,
              icon: Icons.warning_amber_rounded,
            ),
          ),
          Expanded(
            flex: 5,
            child: ZoomablePhoto(
              tapAreaKey: const Key('foodTapArea'),
              bytes: widget.bytes,
              imageSize: imageSize,
              semanticLabel: l10n.foodTapHint,
              onSelect: (f) {
                _point = f;
                _changed();
              },
              overlayBuilder: (context, viewport) {
                // กรอบวัดเป็นพื้นที่บนภาพ จึงขยายตามซูม (เส้นขอบหนาคงที่)
                final rect = viewport.imageRect;
                final side = rect.shortestSide * widget.food.aim;
                final c = viewport.at(_point);
                return [
                  Positioned(
                    left: c.dx - side / 2,
                    top: c.dy - side / 2,
                    width: side,
                    height: side,
                    child: IgnorePointer(
                      child: Container(
                        key: const Key('foodResultAim'),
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
            flex: 6,
            child: Material(
              color: t.surface,
              child: SafeArea(
                top: false,
                child: ListView(
                  key: const Key('foodResultList'),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Row(
                      children: [
                        Icon(Icons.touch_app_outlined, color: t.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.foodTapHint,
                            style: text.bodyMedium?.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // การ์ดผลเลื่อนขึ้น + ค่อย ๆ ชัด ทุกครั้งที่เลือกจุดใหม่
                    Appear(
                      key: ValueKey(_point),
                      child: _isMeat
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_meatModelOn)
                                  Builder(
                                    builder: (context) {
                                      final kind = ref.watch(
                                        settingsProvider.select(
                                          (s) => s.meatModelKind,
                                        ),
                                      );
                                      return MeatLevelResult(
                                        kind: kind,
                                        onKindChanged: _setMeatKind,
                                        status: ref.watch(
                                          meatFreshnessModelProvider(kind),
                                        ),
                                        result: _meatPoint == _point
                                            ? _meatResult
                                            : null,
                                      );
                                    },
                                  )
                                else
                                  const MeatNoLevelOff(),
                                const SizedBox(height: 16),
                                _MeatResult(color: _color),
                              ],
                            )
                          : _bananaModelOn && !_bananaUnavailableWatch
                          ? BananaModelResult(
                              result: _bananaPoint == _point
                                  ? _bananaResult
                                  : null,
                            )
                          : _RipenessResultView(result: _ripeness!),
                    ),
                    if (_bananaModelOn && _bananaUnavailableWatch) ...[
                      const SizedBox(height: 12),
                      const _BananaModelUnavailable(),
                    ],
                    if (_mangoModelOn) ...[
                      const SizedBox(height: 12),
                      MangoModelOpinion(
                        status: ref.watch(mangoRipenessModelProvider),
                        result: _modelResult,
                        colorStage: _ripeness!.stage,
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
                      featureId: 'food',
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

/// การ์ด "ประเมินความสุกมะม่วง (ทดลอง)" จากโมเดล AI ในเครื่อง
///
/// บอกคลาสด้วยไอคอน + ข้อความ (ไม่ใช้สีอย่างเดียว) ความมั่นใจ คำอธิบาย
/// ตรงหรือไม่ตรงกับผลวิเคราะห์สี และคำเตือนว่าเป็นการประเมินเบื้องต้น
class MangoModelOpinion extends StatelessWidget {
  const MangoModelOpinion({
    super.key,
    required this.status,
    required this.result,
    required this.colorStage,
  });

  final AsyncValue<TmClassifier?> status;
  final MangoRipenessResult? result;
  final RipenessStage colorStage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final r = result;
    final unavailable = status.hasValue && status.value == null;

    final (IconData icon, String message, String? help) = switch (r?.verdict) {
      _ when unavailable => (Icons.block, l10n.mangoModelUnavailable, null),
      null => (Icons.hourglass_empty, l10n.mangoModelLoading, null),
      MangoVerdict.unripe => (
        stageIcon(RipenessStage.unripe),
        l10n.mangoModelUnripe,
        l10n.mangoModelUnripeHelp,
      ),
      MangoVerdict.nearlyRipe => (
        stageIcon(RipenessStage.ripening),
        l10n.mangoModelNearlyRipe,
        l10n.mangoModelNearlyRipeHelp,
      ),
      MangoVerdict.ripe => (
        stageIcon(RipenessStage.ripe),
        l10n.mangoModelRipe,
        l10n.mangoModelRipeHelp,
      ),
      MangoVerdict.overripe => (
        stageIcon(RipenessStage.overripe),
        l10n.mangoModelOverripe,
        l10n.mangoModelOverripeHelp,
      ),
      MangoVerdict.rotten => (
        Icons.report_outlined,
        l10n.mangoModelRotten,
        l10n.mangoModelRottenHelp,
      ),
      MangoVerdict.noMango => (
        Icons.visibility_off_outlined,
        l10n.mangoModelNoMango,
        l10n.mangoModelNoMangoHelp,
      ),
      MangoVerdict.unsure => (
        Icons.question_mark,
        l10n.mangoModelUnsure(
          (r!.confidence * 100).round(),
          (MangoRipenessRunner.minConfidence * 100).round(),
        ),
        l10n.mangoModelUnsureHelp,
      ),
    };

    final modelDecided =
        r != null && r.verdict != MangoVerdict.unsure && !unavailable;
    final modelStage = modelDecided ? r.stage : null;
    // เทียบกับผลวิเคราะห์สีเมื่อทั้งสองฝั่งบอกระดับความสุกได้
    final bool? agree =
        modelStage != null && colorStage != RipenessStage.unknown
        ? modelStage == colorStage
        : null;
    final percent = modelDecided ? (r.confidence * 100).round() : null;

    final lines = [
      l10n.mangoModelTitle,
      message,
      if (percent != null) l10n.foodConfidence(percent),
      ?help,
      if (agree == true) l10n.mangoModelAgree,
      if (agree == false) l10n.mangoModelDisagree,
      l10n.mangoModelNote,
    ];

    return Semantics(
      key: const Key('mangoModelOpinion'),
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
                  child: Text(l10n.mangoModelTitle, style: text.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, size: 28, color: t.textPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    key: Key('mangoModel_${r?.verdict.name ?? 'none'}'),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            if (percent != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.foodConfidence(percent),
                key: const Key('mangoModelConfidence'),
                style: text.bodyMedium?.copyWith(color: t.textSecondary),
              ),
            ],
            if (help != null && !unavailable) ...[
              const SizedBox(height: 6),
              Text(
                help,
                key: const Key('mangoModelHelp'),
                style: text.bodyLarge,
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
                      agree ? l10n.mangoModelAgree : l10n.mangoModelDisagree,
                      key: Key(
                        agree ? 'mangoModelAgree' : 'mangoModelDisagree',
                      ),
                      style: text.bodyLarge,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: t.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.mangoModelNote,
                    key: const Key('mangoModelNote'),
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

/// ระดับความสุก + ลำดับ 4 ระดับ + สีที่ใช้ตัดสิน + เกณฑ์
class _RipenessResultView extends ConsumerWidget {
  const _RipenessResultView({required this.result});

  final RipenessResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final lang = l10n.localeName;
    final refs = ref.read(colorClassifierProvider).references;
    final food = result.food;
    final s = result.stage;
    final percent = (result.confidence * 100).round();
    final rule = result.rule;

    return Column(
      key: const Key('ripenessResult'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          container: true,
          label:
              '${food.name(lang)} ${stageName(l10n, s)} ${l10n.foodConfidence(percent)}',
          excludeSemantics: true,
          child: Row(
            children: [
              Icon(stageIcon(s), size: 48, color: t.textPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stageName(l10n, s),
                      key: const Key('ripenessStage'),
                      style: text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l10n.foodConfidence(percent),
                      key: const Key('ripenessConfidence'),
                      style: text.bodyMedium?.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _StageTrack(stage: s),
        const SizedBox(height: 16),
        if (s == RipenessStage.unknown) ...[
          Text(
            l10n.foodUnknownHelp(food.name(lang)),
            key: const Key('ripenessUnknownHelp'),
            style: text.titleMedium,
          ),
          const SizedBox(height: 12),
        ],
        Text(l10n.foodBasedOn, style: text.titleSmall),
        const SizedBox(height: 6),
        for (final e in result.found())
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: ColorNameLabel.reference(
                    refs.firstWhere((r) => r.id == e.key.refId),
                    style: text.bodyLarge,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: AppProgressBar(
                    value: e.value,
                    minHeight: 8,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${(e.value * 100).round()}%',
                    key: Key('share_${e.key.id}'),
                    textAlign: TextAlign.end,
                    style: text.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        if (result.coverage < 0.97)
          Text(
            l10n.foodOtherColors(((1 - result.coverage) * 100).round()),
            key: const Key('foodOtherColors'),
            style: text.bodyMedium?.copyWith(color: t.textSecondary),
          ),
        if (rule != null) ...[
          const SizedBox(height: 8),
          Text(
            [
              for (final e in rule.min.entries)
                l10n.foodRuleMin(
                  classNames(e.key.split('+'), food, refs, lang),
                  (e.value * 100).round(),
                ),
              for (final e in rule.max.entries)
                l10n.foodRuleMax(
                  classNames(e.key.split('+'), food, refs, lang),
                  (e.value * 100).round(),
                ),
            ].join(' '),
            key: const Key('ripenessRule'),
            style: text.bodyMedium,
          ),
        ],
        if (food.note(lang) != null) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: t.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  food.note(lang)!,
                  style: text.bodyMedium?.copyWith(color: t.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// ข้อความผลของโมเดลกล้วย (ใช้ทั้งบนการ์ดและเสียงอ่าน)
String bananaVerdictText(AppLocalizations l10n, BananaRipenessResult r) =>
    switch (r.verdict) {
      BananaVerdict.unripe => l10n.bananaModelUnripe,
      BananaVerdict.ripe => l10n.bananaModelRipe,
      BananaVerdict.overripe => l10n.bananaModelOverripe,
      BananaVerdict.rotten => l10n.bananaModelRotten,
      BananaVerdict.uncertain => l10n.bananaModelUncertain,
      BananaVerdict.lowConfidence => l10n.bananaModelLowConfidence(
        (r.confidence * 100).round(),
        (BananaRipenessRunner.minConfidence * 100).round(),
      ),
    };

/// ผลหลักของหน้ากล้วยจากโมเดล AI ในเครื่อง "ประเมินความสุกกล้วยเบื้องต้น (ทดลอง)"
///
/// บอกผลด้วยไอคอน + ข้อความ (ไม่ใช้สีอย่างเดียว) คลาสไม่พบกล้วยแสดงเป็นไม่แน่ใจ
/// ต่ำกว่าเกณฑ์แสดงคำเตือนความมั่นใจต่ำ เน่าใช้สไตล์คำเตือน
/// และมีคำเตือนว่ายืนยันความปลอดภัยของอาหารไม่ได้
class BananaModelResult extends StatelessWidget {
  const BananaModelResult({super.key, required this.result});

  /// null = กำลังโหลดหรือกำลังประเมิน
  final BananaRipenessResult? result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final r = result;

    final (IconData icon, String message, String? help) = switch (r?.verdict) {
      null => (Icons.hourglass_empty, l10n.bananaModelLoading, null),
      BananaVerdict.unripe => (
        stageIcon(RipenessStage.unripe),
        bananaVerdictText(l10n, r!),
        l10n.bananaModelUnripeHelp,
      ),
      BananaVerdict.ripe => (
        stageIcon(RipenessStage.ripe),
        bananaVerdictText(l10n, r!),
        l10n.bananaModelRipeHelp,
      ),
      BananaVerdict.overripe => (
        stageIcon(RipenessStage.overripe),
        bananaVerdictText(l10n, r!),
        l10n.bananaModelOverripeHelp,
      ),
      BananaVerdict.rotten => (
        Icons.report_outlined,
        bananaVerdictText(l10n, r!),
        l10n.bananaModelRottenHelp,
      ),
      BananaVerdict.uncertain => (
        Icons.question_mark,
        bananaVerdictText(l10n, r!),
        l10n.bananaModelUncertainHelp,
      ),
      BananaVerdict.lowConfidence => (
        Icons.question_mark,
        bananaVerdictText(l10n, r!),
        l10n.bananaModelLowConfidenceHelp,
      ),
    };

    final warning = r?.isWarning ?? false;
    final lowConfidence = r?.verdict == BananaVerdict.lowConfidence;
    final percent = r != null && r.decided
        ? (r.confidence * 100).round()
        : null;

    final lines = [
      l10n.bananaModelTitle,
      if (warning) l10n.bananaModelCaution,
      if (lowConfidence) l10n.bananaModelLowConfidenceBadge,
      message,
      if (percent != null) l10n.foodConfidence(percent),
      ?help,
      l10n.bananaModelNote,
    ];

    return Semantics(
      key: const Key('bananaModelResult'),
      container: true,
      liveRegion: true,
      label: lines.join(' '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border.all(
            color: warning ? t.warning : t.border,
            width: warning ? 3 : 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy_outlined, color: t.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.bananaModelTitle, style: text.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (warning || lowConfidence) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusBadge(
                  key: Key(
                    warning ? 'bananaModelCaution' : 'bananaModelLowConfidence',
                  ),
                  kind: StatusKind.warning,
                  label: warning
                      ? l10n.bananaModelCaution
                      : l10n.bananaModelLowConfidenceBadge,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Icon(
                  icon,
                  size: 48,
                  color: warning ? t.warning : t.textPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    key: Key('bananaModel_${r?.verdict.name ?? 'none'}'),
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            if (percent != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.foodConfidence(percent),
                key: const Key('bananaModelConfidence'),
                style: text.bodyMedium?.copyWith(color: t.textSecondary),
              ),
            ],
            if (r != null) ...[
              const SizedBox(height: 12),
              _StageTrack(stage: r.stage),
            ],
            if (help != null) ...[
              const SizedBox(height: 8),
              Text(
                help,
                key: const Key('bananaModelHelp'),
                style: text.bodyLarge,
              ),
            ],
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: t.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.bananaModelNote,
                    key: const Key('bananaModelNote'),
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

/// โมเดลกล้วยใช้ไม่ได้ในเครื่องนี้: บอกว่าผลด้านบนมาจากการวิเคราะห์สี
class _BananaModelUnavailable extends StatelessWidget {
  const _BananaModelUnavailable();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Row(
      key: const Key('bananaModelUnavailable'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.block, size: 18, color: t.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            l10n.bananaModelUnavailable,
            style: text.bodyMedium?.copyWith(color: t.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// ลำดับระดับความสุก 4 ขั้น ขั้นปัจจุบันมีไอคอน ขอบหนา และตัวหนา (ไม่ใช้สีอย่างเดียว)
class _StageTrack extends StatelessWidget {
  const _StageTrack({required this.stage});

  final RipenessStage stage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    const stages = [
      RipenessStage.unripe,
      RipenessStage.ripening,
      RipenessStage.ripe,
      RipenessStage.overripe,
    ];
    return ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in stages)
            Expanded(
              child: Container(
                key: Key('stage_${s.name}${s == stage ? '_on' : ''}'),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                decoration: BoxDecoration(
                  color: s == stage ? t.surfaceVariant : null,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: s == stage ? t.textPrimary : t.border,
                    width: s == stage ? 3 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      stageIcon(s),
                      size: 20,
                      color: s == stage ? t.textPrimary : t.textSecondary,
                    ),
                    Text(
                      stageName(l10n, s),
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        fontWeight: s == stage
                            ? FontWeight.w800
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// เนื้อสัตว์ (id: pork): สีที่วัดได้ (ข้อมูลประกอบ) + รายการสิ่งที่ควรตรวจเอง
class _MeatResult extends StatelessWidget {
  const _MeatResult({required this.color});

  final AnalysisResult color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final m = color.match;
    final checks = [
      (Icons.air, l10n.meatCheckSmell),
      (Icons.back_hand_outlined, l10n.meatCheckSlime),
      (Icons.event_outlined, l10n.meatCheckExpiry),
      (Icons.kitchen_outlined, l10n.meatCheckStorage),
      (Icons.visibility_outlined, l10n.meatCheckColor),
    ];
    final v = int.parse(m.hex.substring(1), radix: 16);
    return Column(
      key: const Key('meatResult'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.meatMeasured, style: text.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  // ค่าสีจริงที่วัดได้จากภาพ (ไม่ผ่านธีม)
                  color: Color(0xFF000000 | v),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: t.border, width: 2),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ColorNameLabel.match(
                    m,
                    key: const Key('meatColorLabel'),
                    style: text.titleLarge,
                  ),
                  Text(
                    '${m.hex} · RGB ${m.rgb.r}, ${m.rgb.g}, ${m.rgb.b}',
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(l10n.meatCheckTitle, style: text.titleMedium),
        ),
        const SizedBox(height: 4),
        for (final (icon, label) in checks)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: t.textPrimary),
                const SizedBox(width: 10),
                Expanded(child: Text(label, style: text.bodyLarge)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_outlined, size: 18, color: t.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.meatOnlineLater,
                key: const Key('meatOnlineLater'),
                style: text.bodySmall?.copyWith(color: t.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
