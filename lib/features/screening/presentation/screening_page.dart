import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/storage/settings_store.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/vision_profile_l10n.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/disclaimer_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../application/plate_generator.dart';
import '../application/screening_scorer.dart';
import '../application/screening_summary.dart';
import '../data/screening_repository.dart';
import 'plate_painter.dart';

/// Screen 02 คัดกรองการมองเห็นสีเบื้องต้น: คำแนะนำ → แผ่นภาพ → สรุป
class ScreeningPage extends ConsumerStatefulWidget {
  const ScreeningPage({super.key, this.plates = screeningPlates});

  final List<PlateSpec> plates;

  @override
  ConsumerState<ScreeningPage> createState() => _ScreeningPageState();
}

enum _Stage { intro, plates, summary }

class _ScreeningPageState extends ConsumerState<ScreeningPage> {
  _Stage _stage = _Stage.intro;
  final List<PlateAnswer> _answers = [];
  ScreeningResult? _result;

  void _start() => setState(() {
    _answers.clear();
    _result = null;
    _stage = _Stage.plates;
  });

  void _answer(int? digit) {
    _answers.add(PlateAnswer(widget.plates[_answers.length], digit));
    if (_answers.length < widget.plates.length) {
      setState(() {});
      return;
    }
    final result = scoreScreening(_answers);
    setState(() {
      _result = result;
      _stage = _Stage.summary;
    });
    ref.read(screeningRepositoryProvider).save(result).catchError((Object e) {
      debugPrint('บันทึกผลคัดกรองไม่สำเร็จ: $e');
      return -1;
    });
  }

  bool get _onboarding => !ref.read(settingsProvider).onboardingDone;

  Future<void> _useProfile() async {
    final profile = _result?.suggestedProfile;
    if (profile == null) return;
    final l10n = AppLocalizations.of(context);
    await ref.read(settingsProvider.notifier).setVisionProfile(profile);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.screeningApplied(visionProfileLabel(l10n, profile))),
      ),
    );
    if (_onboarding) {
      context.push('/vision-profile');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenScreening)),
      body: SafeArea(
        child: switch (_stage) {
          _Stage.intro => _intro(l10n),
          _Stage.plates => _plate(l10n),
          _Stage.summary => _summary(l10n),
        },
      ),
    );
  }

  Widget _intro(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final tips = [
      (Icons.brightness_high, l10n.screeningTipBrightness),
      (Icons.filter_b_and_w_outlined, l10n.screeningTipFilter),
      (Icons.straighten, l10n.screeningTipDistance),
      (Icons.visibility_outlined, l10n.screeningTipGlasses),
      (Icons.touch_app_outlined, l10n.screeningTipAnswer(widget.plates.length)),
    ];
    return ListView(
      key: const Key('screeningIntro'),
      padding: const EdgeInsets.all(16),
      children: [
        DisclaimerBanner(message: l10n.disclaimerScreening),
        const SizedBox(height: 16),
        Text(l10n.screeningIntroTitle, style: text.titleLarge),
        const SizedBox(height: 8),
        for (final (icon, tip) in tips)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: context.tokens.textPrimary),
                const SizedBox(width: 12),
                Expanded(child: Text(tip, style: text.bodyLarge)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          l10n.screeningAccuracyNote,
          style: text.bodyMedium?.copyWith(color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 24),
        AppButton(
          key: const Key('startScreeningButton'),
          label: l10n.screeningStart,
          icon: Icons.play_arrow,
          expand: true,
          large: true,
          onPressed: _start,
        ),
        if (_onboarding) ...[
          const SizedBox(height: 12),
          AppButton(
            key: const Key('screeningNextButton'),
            label: l10n.screeningSkip,
            icon: Icons.arrow_forward,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: () => context.push('/vision-profile'),
          ),
        ],
      ],
    );
  }

  Widget _plate(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final index = _answers.length;
    final spec = widget.plates[index];
    return ListView(
      key: const Key('screeningPlates'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.screeningProgress(index + 1, widget.plates.length),
          key: const Key('screeningProgress'),
          style: text.titleMedium,
        ),
        const SizedBox(height: 8),
        AppProgressBar(
          value: index / widget.plates.length,
          minHeight: 4,
          color: context.tokens.primary,
        ),
        const SizedBox(height: 16),
        Center(
          child: ScreeningPlate(
            spec: spec,
            semanticLabel: l10n.screeningPlateLabel(index + 1),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.screeningQuestion,
          style: text.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [for (var d = 1; d <= 10; d++) _digitButton(l10n, d % 10)],
        ),
        const SizedBox(height: 12),
        AppButton(
          key: const Key('answer_none'),
          label: l10n.screeningCantSee,
          icon: Icons.visibility_off_outlined,
          variant: AppButtonVariant.secondary,
          expand: true,
          onPressed: () => _answer(null),
        ),
      ],
    );
  }

  Widget _digitButton(AppLocalizations l10n, int digit) {
    return Semantics(
      button: true,
      label: l10n.screeningAnswerLabel(digit),
      excludeSemantics: true,
      child: SizedBox(
        width: 64,
        height: 64,
        child: OutlinedButton(
          key: Key('answer_$digit'),
          style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => _answer(digit),
          child: Text(
            '$digit',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    );
  }

  Widget _summary(AppLocalizations l10n) {
    final result = _result!;
    final text = Theme.of(context).textTheme;
    final t = context.tokens;
    // คำเตือนไม่ใช่การวินิจฉัยขึ้นบนสุด เพื่อให้เห็นก่อนผลเสมอ
    final all = screeningSummary(l10n, result);
    final lines = [
      ...all.where((l) => l.kind == SummaryLineKind.disclaimer),
      ...all.where((l) => l.kind != SummaryLineKind.disclaimer),
    ];
    IconData iconFor(SummaryLineKind k) => switch (k) {
      SummaryLineKind.score => Icons.fact_check_outlined,
      SummaryLineKind.outcome =>
        result.outcome == ScreeningOutcome.noDifficulty
            ? Icons.check_circle_outline
            : Icons.info_outline,
      SummaryLineKind.suggestion => Icons.palette_outlined,
      SummaryLineKind.seeDoctor => Icons.local_hospital_outlined,
      SummaryLineKind.disclaimer => Icons.warning_amber_outlined,
      SummaryLineKind.accuracy => Icons.science_outlined,
    };
    return ListView(
      key: const Key('screeningSummary'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.screeningResultTitle, style: text.titleLarge),
        const SizedBox(height: 12),
        for (final line in lines)
          if (line.kind == SummaryLineKind.disclaimer)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: DisclaimerBanner(
                key: const Key('screeningDisclaimer'),
                message: line.text,
              ),
            )
          else
            Padding(
              key: Key('summary_${line.kind.name}'),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(iconFor(line.kind), color: t.textPrimary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      line.text,
                      style:
                          line.kind == SummaryLineKind.score ||
                              line.kind == SummaryLineKind.suggestion
                          ? text.titleMedium
                          : text.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 16),
        if (result.suggestedProfile != null) ...[
          AppButton(
            key: const Key('useSuggestedProfileButton'),
            label: l10n.screeningUseProfile,
            icon: Icons.check,
            expand: true,
            large: true,
            onPressed: _useProfile,
          ),
          const SizedBox(height: 12),
        ],
        AppButton(
          key: const Key('chooseProfileButton'),
          label: l10n.screeningChooseSelf,
          icon: Icons.tune,
          variant: AppButtonVariant.secondary,
          expand: true,
          onPressed: () => context.push('/vision-profile'),
        ),
        const SizedBox(height: 12),
        AppButton(
          key: const Key('retryScreeningButton'),
          label: l10n.screeningRetry,
          icon: Icons.refresh,
          variant: AppButtonVariant.secondary,
          expand: true,
          onPressed: _start,
        ),
      ],
    );
  }
}
