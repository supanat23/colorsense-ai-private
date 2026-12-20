import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/online_insight_section.dart';
import '../../../core/accessibility/thai_voice_help.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/ai_mode.dart';
import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/metrics/metrics_service.dart';
import '../../../core/storage/settings_store.dart';
import '../../history/data/analysis_history_repository.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import 'analysis_result_panel.dart';
import '../application/last_result.dart';
import '../../../core/ui/on_off_switch_tile.dart';
import '../../../core/ui/appear.dart';

/// แปลงจุดที่แตะบนกรอบแสดงภาพ เป็นพิกัดสัดส่วน 0..1 ของภาพ
///
/// ภาพแสดงแบบ [BoxFit.contain] กลางกรอบ คืน null ถ้าแตะนอกภาพ
Offset? tapToImageFraction(Offset local, Size box, Size image) {
  final rect = containRect(box, image);
  if (!rect.contains(local)) return null;
  return Offset(
    ((local.dx - rect.left) / rect.width).clamp(0.0, 1.0),
    ((local.dy - rect.top) / rect.height).clamp(0.0, 1.0),
  );
}

/// ตำแหน่งของภาพในกรอบเมื่อแสดงแบบ [BoxFit.contain] กึ่งกลาง
Rect containRect(Size box, Size image) {
  final fitted = applyBoxFit(BoxFit.contain, image, box).destination;
  return Alignment.center.inscribe(fitted, Offset.zero & box);
}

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
  late final TtsService _tts = ref.read(ttsServiceProvider);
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
            .analyze(widget.image, p.dx, p.dy),
      );

  @override
  void initState() {
    super.initState();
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
      _result = _analyze(_point);
      _saved = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
    }
  }

  void _select(Offset fraction) {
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
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final box = constraints.biggest;
                final rect = containRect(box, imageSize);
                final marker = Offset(
                  rect.left + _point.dx * rect.width,
                  rect.top + _point.dy * rect.height,
                );
                return GestureDetector(
                  key: const Key('photoTapArea'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) {
                    final f = tapToImageFraction(
                      d.localPosition,
                      box,
                      imageSize,
                    );
                    if (f != null) _select(f);
                  },
                  child: Stack(
                    children: [
                      Positioned.fromRect(
                        rect: rect,
                        child: Semantics(
                          image: true,
                          label: l10n.photoTapHint,
                          child: Image.memory(
                            widget.bytes,
                            fit: BoxFit.fill,
                            gaplessPlayback: true,
                          ),
                        ),
                      ),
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
                                border: Border.all(
                                  color: t.textPrimary,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.5,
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
                            Icons.touch_app_outlined,
                            color: t.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.photoTapHint,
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
                      const SizedBox(height: 8),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          AppButton(
                            key: const Key('saveButton'),
                            label: _saved ? l10n.resultSaved : l10n.resultSave,
                            icon: _saved ? Icons.check : Icons.save_outlined,
                            onPressed: _saved || _saving ? null : _save,
                          ),
                          AppButton(
                            key: const Key('speakAgainButton'),
                            label: l10n.resultSpeakAgain,
                            icon: Icons.volume_up_outlined,
                            variant: AppButtonVariant.secondary,
                            onPressed: _speak,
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
          ),
        ],
      ),
    );
  }
}
