import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/online_insight_section.dart';
import '../../../core/accessibility/thai_voice_help.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/ai_mode.dart';
import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/ai/offline/pixel_sampler.dart';
import '../../../core/ai/offline/white_reference.dart';
import '../../../core/metrics/metrics_service.dart';
import '../../../core/storage/settings_store.dart';
import '../../history/data/analysis_history_repository.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/result_action_bar.dart';
import '../../../core/widgets/zoomable_photo.dart';
import '../../../l10n/app_localizations.dart';
import 'analysis_result_panel.dart';
import '../application/last_result.dart';
import '../application/light_type_provider.dart';
import 'light_picker.dart';
import '../../../core/ui/on_off_switch_tile.dart';
import '../../../core/ui/appear.dart';

export '../../../core/widgets/zoomable_photo.dart'
    show containRect, tapToImageFraction, viewportToImageFraction;

/// ภาพนิ่งที่ผู้ใช้แตะเลือกจุดวัดสีได้ (ค่าเริ่มต้นคือจุดกลาง)
///
/// ทุกครั้งที่เลือกจุด จะวิเคราะห์ผ่าน [AnalysisPipeline] แบบออฟไลน์
class PhotoSampleView extends ConsumerStatefulWidget {
  const PhotoSampleView({
    super.key,
    required this.bytes,
    required this.image,
    required this.onRetake,
    required this.onPickAnother,
  });

  /// ไฟล์ภาพต้นฉบับ (ใช้แสดงผล Flutter หมุนตาม EXIF ให้เอง)
  final Uint8List bytes;

  /// ภาพที่ถอดรหัสและหมุนตาม EXIF แล้ว (ใช้วัดสี)
  final img.Image image;
  final VoidCallback onRetake;
  final VoidCallback onPickAnother;

  @override
  ConsumerState<PhotoSampleView> createState() => _PhotoSampleViewState();
}

class _PhotoSampleViewState extends ConsumerState<PhotoSampleView> {
  Offset _point = const Offset(0.5, 0.5);
  late AnalysisResult _result = _analyze(_point);

  /// ของสีขาวในภาพที่ใช้เทียบแสง (null = ไม่ชดเชย)
  WhiteReference? _white;

  /// กำลังรอให้แตะของสีขาว (การแตะครั้งถัดไปไม่ใช่การเลือกจุดวัด)
  bool _pickingWhite = false;

  /// จุดที่แตะล่าสุดไม่น่าใช่สีขาว
  bool _whiteRejected = false;

  late final TtsService _tts;
  SpeakOutcome? _voiceProblem;

  /// บันทึกภาพด้วยหรือไม่ (ค่าเริ่มต้นปิด เพื่อความเป็นส่วนตัว)
  bool _saveImage = false;
  bool _saving = false;

  /// ผลปัจจุบันบันทึกแล้ว (เลือกจุดใหม่แล้วบันทึกได้อีก)
  bool _saved = false;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(analysisHistoryRepositoryProvider)
          .saveColorAnalysis(
            _result,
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

  AnalysisResult _analyze(Offset p) => ref
      .read(metricsServiceProvider)
      .measure(
        'smart_analysis',
        AiMode.offline.name,
        () => ref
            .read(analysisPipelineProvider)
            .analyze(
              widget.image,
              p.dx,
              p.dy,
              // ของสีขาวในภาพเดียวกันแม่นกว่าชนิดแสง จึงใช้ก่อน
              light: _white ?? ref.read(lightTypeProvider).correction,
            ),
      );

  @override
  void initState() {
    super.initState();
    // อ่านไว้ตั้งแต่ต้น: dispose ใช้ ref ไม่ได้
    _tts = ref.read(ttsServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  /// อ่านผลอัตโนมัติหลังวิเคราะห์ (ปิดได้ในการตั้งค่า)
  void _autoSpeak() {
    if (!mounted) return;
    ref.read(lastAnalysisProvider.notifier).set(_result);
    if (ref.read(settingsProvider).autoSpeak) _speak();
  }

  Future<void> _speak() async {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final outcome = await _tts.speak(
      spokenResult(l10n, _result.match),
      languageCode: lang,
      rate: ref.read(settingsProvider).speechRate,
    );
    if (!mounted) return;
    // ไม่มีเสียงออก: แสดงสาเหตุและวิธีแก้ พูดได้แล้วก็ซ่อนคำแนะนำ
    setState(
      () => _voiceProblem = outcome == SpeakOutcome.spoken ? null : outcome,
    );
  }

  @override
  void didUpdateWidget(PhotoSampleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.image, widget.image)) {
      _point = const Offset(0.5, 0.5);
      _white = null;
      _pickingWhite = false;
      _whiteRejected = false;
      _result = _analyze(_point);
      _saved = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
    }
  }

  void _startWhite() => setState(() {
    _pickingWhite = true;
    _whiteRejected = false;
  });

  void _cancelWhite() => setState(() {
    _pickingWhite = false;
    _whiteRejected = false;
  });

  /// เปลี่ยนตัวเทียบแสงแล้วเรียกชื่อสีของจุดเดิมใหม่
  void _applyWhite(WhiteReference? white) {
    setState(() {
      _white = white;
      _pickingWhite = false;
      _whiteRejected = false;
      _result = _analyze(_point);
      _saved = false;
    });
    _autoSpeak();
  }

  Future<void> _pickLight() async {
    final type = await showLightPicker(context, ref.read(lightTypeProvider));
    if (type == null || !mounted) return;
    ref.read(lightTypeProvider.notifier).set(type);
    _applyWhite(null);
  }

  void _pickWhite(Offset p) {
    final white = WhiteReference.tryFrom(
      sampleDominantAt(widget.image, p.dx, p.dy),
    );
    if (white == null) {
      setState(() => _whiteRejected = true);
    } else {
      _applyWhite(white);
    }
  }

  void _select(Offset fraction) {
    if (_pickingWhite) return _pickWhite(fraction);
    setState(() {
      _point = fraction;
      _result = _analyze(fraction);
      _saved = false;
    });
    _autoSpeak();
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
      appBar: AppBar(title: Text(l10n.photoTitle)),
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
          Expanded(
            child: ZoomablePhoto(
              tapAreaKey: const Key('photoTapArea'),
              bytes: widget.bytes,
              imageSize: imageSize,
              semanticLabel: _pickingWhite
                  ? l10n.whiteRefPick
                  : l10n.photoTapHint,
              onSelect: _select,
              overlayBuilder: (context, viewport) {
                // วาดนอกภาพที่ซูม: วงกลมขนาดคงที่ อยู่บนพิกเซลเดิมของภาพเสมอ
                final marker = viewport.at(_point);
                return [
                  Positioned(
                    left: marker.dx - 18,
                    top: marker.dy - 18,
                    child: IgnorePointer(
                      child: Container(
                        key: const Key('sampleMarker'),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: t.surface, width: 5),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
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
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.45,
            ),
            child: Material(
              color: t.surface,
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  key: const Key('resultScroll'),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _pickingWhite
                                ? Icons.wb_sunny_outlined
                                : Icons.touch_app_outlined,
                            color: t.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _pickingWhite
                                  ? l10n.whiteRefPick
                                  : l10n.photoTapHint,
                              key: const Key('photoHintText'),
                              style: text.bodyMedium?.copyWith(
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // การ์ดผลเลื่อนขึ้น + ค่อย ๆ ชัด ทุกครั้งที่เลือกจุดใหม่
                      // (ชื่อสีกับสัญลักษณ์ ColorSym อยู่ในการ์ดเดียวกัน จึงปรากฏพร้อมกัน)
                      Appear(
                        key: ValueKey(_point),
                        child: AnalysisResultPanel(result: _result),
                      ),
                      const SizedBox(height: 12),
                      if (_whiteRejected) ...[
                        Semantics(
                          liveRegion: true,
                          child: Row(
                            key: const Key('whiteRefRejected'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline, color: t.textPrimary),
                              const SizedBox(width: 8),
                              Expanded(child: Text(l10n.whiteRefRejected)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (_pickingWhite) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.whiteRefPick,
                            key: const Key('whiteRefPickText'),
                            style: text.titleMedium,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppButton(
                          key: const Key('whiteRefCancel'),
                          label: l10n.whiteRefCancel,
                          icon: Icons.close,
                          variant: AppButtonVariant.secondary,
                          expand: true,
                          onPressed: _cancelWhite,
                        ),
                      ] else if (_white != null)
                        AppButton(
                          key: const Key('whiteRefClear'),
                          label: l10n.whiteRefClear,
                          icon: Icons.undo,
                          variant: AppButtonVariant.secondary,
                          expand: true,
                          onPressed: () => _applyWhite(null),
                        )
                      else ...[
                        AppButton(
                          key: const Key('photoLightButton'),
                          label: l10n.lightButton(
                            lightName(l10n, ref.watch(lightTypeProvider)),
                          ),
                          icon: lightIcon(ref.watch(lightTypeProvider)),
                          variant: AppButtonVariant.secondary,
                          expand: true,
                          semanticLabel: l10n.lightButtonSemantics(
                            lightName(l10n, ref.watch(lightTypeProvider)),
                          ),
                          onPressed: _pickLight,
                        ),
                        const SizedBox(height: 8),
                        AppButton(
                          key: const Key('whiteRefStart'),
                          label: l10n.whiteRefStart,
                          icon: Icons.wb_sunny_outlined,
                          variant: AppButtonVariant.secondary,
                          expand: true,
                          onPressed: _startWhite,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.whiteRefHint,
                          style: text.bodySmall?.copyWith(
                            color: t.textSecondary,
                          ),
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
                        featureId: 'smart_analysis',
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
          ),
        ],
      ),
    );
  }
}
