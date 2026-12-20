import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/online_insight_section.dart';
import '../../../core/accessibility/color_name_label.dart';
import '../../../core/ai/ai_mode.dart';
import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/metrics/metrics_service.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../history/data/analysis_history_repository.dart';
import '../../smart_analysis/application/last_result.dart';
import '../../smart_analysis/presentation/photo_sample_view.dart'
    show containRect, tapToImageFraction;
import '../application/fashion_advisor.dart';
import '../../../core/ui/on_off_switch_tile.dart';

/// ขั้นตอนวิเคราะห์ของหน้าจับคู่สีเสื้อผ้า (feature = fashion)
final fashionPipelineProvider = Provider<AnalysisPipeline>(
  (ref) =>
      AnalysisPipeline(ref.watch(colorClassifierProvider), feature: 'fashion'),
);

String harmonyTitle(AppLocalizations l10n, HarmonyRule r) => switch (r) {
  HarmonyRule.neutral => l10n.fashionRuleNeutral,
  HarmonyRule.complementary => l10n.fashionRuleComplementary,
  HarmonyRule.analogous => l10n.fashionRuleAnalogous,
  HarmonyRule.monochromatic => l10n.fashionRuleMonochromatic,
  HarmonyRule.accent => l10n.fashionRuleAccent,
};

String harmonyReason(AppLocalizations l10n, HarmonyRule r) => switch (r) {
  HarmonyRule.neutral => l10n.fashionRuleNeutralWhy,
  HarmonyRule.complementary => l10n.fashionRuleComplementaryWhy,
  HarmonyRule.analogous => l10n.fashionRuleAnalogousWhy,
  HarmonyRule.monochromatic => l10n.fashionRuleMonochromaticWhy,
  HarmonyRule.accent => l10n.fashionRuleAccentWhy,
};

IconData harmonyIcon(HarmonyRule r) => switch (r) {
  HarmonyRule.neutral => Icons.contrast,
  HarmonyRule.complementary => Icons.sync_alt,
  HarmonyRule.analogous => Icons.linear_scale,
  HarmonyRule.monochromatic => Icons.gradient,
  HarmonyRule.accent => Icons.auto_awesome,
};

/// Screen 07 ผล: สีเสื้อผ้าที่วัดได้ + ชุดสีที่เข้ากัน
class FashionResultView extends ConsumerStatefulWidget {
  const FashionResultView({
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
  ConsumerState<FashionResultView> createState() => _FashionResultViewState();
}

class _FashionResultViewState extends ConsumerState<FashionResultView> {
  /// null = ใช้สีเด่นในกรอบกลาง
  Offset? _point;
  late AnalysisResult _result = _analyze();
  late List<OutfitSuggestion> _suggestions = _suggest();
  bool _saveImage = false;
  bool _saving = false;
  bool _saved = false;

  AnalysisResult _analyze() {
    final pipeline = ref.read(fashionPipelineProvider);
    final p = _point;
    return ref
        .read(metricsServiceProvider)
        .measure(
          'fashion',
          AiMode.offline.name,
          () => p == null
              ? pipeline.analyzeDominant(widget.image)
              : pipeline.analyze(widget.image, p.dx, p.dy),
        );
  }

  List<OutfitSuggestion> _suggest() => ref
      .read(fashionAdvisorProvider)
      .suggest(_result.match.lab, garmentRefId: _result.match.reference.id);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _publish());
  }

  void _publish() {
    if (mounted) ref.read(lastAnalysisProvider.notifier).set(_result);
  }

  @override
  void didUpdateWidget(FashionResultView old) {
    super.didUpdateWidget(old);
    if (!identical(old.image, widget.image)) _update(null);
  }

  void _update(Offset? point) {
    setState(() {
      _point = point;
      _result = _analyze();
      _suggestions = _suggest();
      _saved = false;
    });
    _publish();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(analysisHistoryRepositoryProvider)
          .saveFashionAnalysis(
            _result,
            harmonyRules: _suggestions.map((s) => s.rule.name).join(','),
            suggestionsJson: jsonEncode([
              for (final s in _suggestions)
                {
                  'rule': s.rule.name,
                  'colors': [
                    for (final c in s.colors) {'id': c.id, 'hex': c.hex},
                  ],
                },
            ]),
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
    final m = _result.match;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fashionTitle)),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final box = constraints.biggest;
                final rect = containRect(box, imageSize);
                return GestureDetector(
                  key: const Key('fashionTapArea'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) {
                    final f = tapToImageFraction(
                      d.localPosition,
                      box,
                      imageSize,
                    );
                    if (f != null) _update(f);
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
                      if (_point == null)
                        // กรอบกลางที่ใช้หาสีเด่น
                        Positioned(
                          left: rect.left + rect.width * 0.25,
                          top: rect.top + rect.height * 0.25,
                          width: rect.width * 0.5,
                          height: rect.height * 0.5,
                          child: IgnorePointer(
                            child: Container(
                              key: const Key('dominantBox'),
                              decoration: BoxDecoration(
                                border: Border.all(color: t.surface, width: 4),
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: t.textPrimary,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Positioned(
                          left: rect.left + _point!.dx * rect.width - 18,
                          top: rect.top + _point!.dy * rect.height - 18,
                          child: IgnorePointer(
                            child: Container(
                              key: const Key('fashionMarker'),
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
          Expanded(
            flex: 3,
            child: Material(
              color: t.surface,
              child: SafeArea(
                top: false,
                child: ListView(
                  key: const Key('fashionResultList'),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    Row(
                      children: [
                        Icon(
                          _point == null
                              ? Icons.crop_free
                              : Icons.touch_app_outlined,
                          color: t.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _point == null
                                ? l10n.fashionModeDominant
                                : l10n.fashionModePoint,
                            key: const Key('fashionMode'),
                            style: text.bodyMedium?.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_point != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          key: const Key('useDominantButton'),
                          icon: const Icon(Icons.crop_free),
                          label: Text(l10n.fashionUseDominant),
                          onPressed: () => _update(null),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(l10n.fashionGarmentColor, style: text.titleSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _Swatch(
                          key: const Key('garmentSwatch'),
                          hex: m.hex,
                          size: 48,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ColorNameLabel.match(
                                m,
                                key: const Key('garmentLabel'),
                                style: text.titleLarge,
                              ),
                              Text(
                                '${m.hex} · RGB ${m.rgb.r}, ${m.rgb.g}, ${m.rgb.b}',
                                style: text.bodyMedium?.copyWith(
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.fashionMatchesTitle,
                        style: text.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final s in _suggestions)
                      _SuggestionCard(suggestion: s),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: t.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.fashionNote,
                            style: text.bodySmall?.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OnlineInsightSection(
                      featureId: 'fashion',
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
                          key: const Key('saveButton'),
                          label: _saved ? l10n.resultSaved : l10n.resultSave,
                          icon: _saved ? Icons.check : Icons.save_outlined,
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

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion});

  final OutfitSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Card(
      key: Key('suggestion_${suggestion.rule.name}'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(harmonyIcon(suggestion.rule), color: t.textPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    harmonyTitle(l10n, suggestion.rule),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final c in suggestion.colors)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _Swatch(hex: c.hex, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ColorNameLabel.reference(c, style: text.bodyLarge),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(
              harmonyReason(l10n, suggestion.rule),
              style: text.bodyMedium?.copyWith(color: t.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// ช่องสีจริง (ค่าสีที่วัดได้/สีอ้างอิง ไม่ขึ้นกับธีม) พร้อมขอบจากธีม
class _Swatch extends StatelessWidget {
  const _Swatch({super.key, required this.hex, required this.size});

  final String hex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final v = int.parse(hex.substring(1), radix: 16);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Color(0xFF000000 | v),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.tokens.border, width: 2),
        ),
      ),
    );
  }
}
