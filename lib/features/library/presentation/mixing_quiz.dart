import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/color_name_label.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/colorsym_lessons.dart';
import 'book_page.dart';

/// เกมทายสีผสม: ตอบผิดลองใหม่ได้เรื่อย ๆ ไม่จับเวลา ไม่บันทึกคะแนน
class MixingQuiz extends ConsumerStatefulWidget {
  const MixingQuiz({super.key});

  @override
  ConsumerState<MixingQuiz> createState() => _MixingQuizState();
}

class _MixingQuizState extends ConsumerState<MixingQuiz> {
  final math.Random _random = math.Random();
  late List<String> _questions;
  late List<String> _options;
  int _index = 0;
  int _firstTry = 0;
  String? _picked;
  bool _missed = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _questions = symMixes.keys.toList()..shuffle(_random);
    _index = 0;
    _firstTry = 0;
    _prepare();
  }

  void _prepare() {
    _picked = null;
    _missed = false;
    if (_index >= _questions.length) return;
    final answer = _questions[_index];
    final wrong = symMixes.keys.where((c) => c != answer).toList()
      ..shuffle(_random);
    _options = [answer, ...wrong.take(2)]..shuffle(_random);
  }

  void _pick(String code) {
    if (_picked == _questions[_index]) return;
    setState(() {
      _picked = code;
      if (code != _questions[_index]) {
        _missed = true;
      } else if (!_missed) {
        _firstTry++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final total = _questions.length;

    if (_index >= total) {
      return Column(
        key: const Key('quizDone'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.emoji_events_outlined, size: 64, color: t.primary),
          const SizedBox(height: 12),
          Text(
            l10n.libraryQuizDone,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(l10n.libraryQuizScore(_firstTry, total), style: text.bodyLarge),
          const SizedBox(height: 20),
          AppButton(
            key: const Key('quizAgain'),
            label: l10n.libraryQuizAgain,
            icon: Icons.replay,
            expand: true,
            onPressed: () => setState(_restart),
          ),
        ],
      );
    }

    final answer = _questions[_index];
    final picked = _picked;
    final solved = picked == answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.libraryQuizProgress(_index + 1, total),
          style: text.bodyMedium?.copyWith(color: t.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.libraryQuizQuestion,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        MixEquation(
          key: Key('quizQuestion_$answer'),
          parts: symMixes[answer]!,
          result: solved ? answer : null,
        ),
        const SizedBox(height: 20),
        for (final c in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              key: Key('quizOption_$c'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
                alignment: Alignment.centerLeft,
                foregroundColor: t.textPrimary,
                backgroundColor: t.surface,
                side: BorderSide(
                  color: c == picked ? t.focus : t.border,
                  width: c == picked ? 3 : 1.5,
                ),
              ),
              onPressed: () => _pick(c),
              child: Row(
                children: [
                  Expanded(
                    child: ColorNameLabel.reference(
                      symReference(ref, c),
                      symbolSize: 40,
                      style: text.titleMedium,
                    ),
                  ),
                  if (c == picked)
                    Icon(
                      solved ? Icons.check_circle : Icons.refresh,
                      color: solved ? t.success : t.textPrimary,
                    ),
                ],
              ),
            ),
          ),
        if (picked != null)
          Semantics(
            liveRegion: true,
            child: Text(
              solved
                  ? '${l10n.libraryQuizRight} ${symShape(l10n, answer)}'
                  : l10n.libraryQuizWrong,
              key: const Key('quizFeedback'),
              style: text.bodyLarge,
            ),
          ),
        if (solved) ...[
          const SizedBox(height: 16),
          AppButton(
            key: const Key('quizNext'),
            label: l10n.libraryQuizNext,
            icon: Icons.arrow_forward,
            expand: true,
            onPressed: () => setState(() {
              _index++;
              _prepare();
            }),
          ),
        ],
      ],
    );
  }
}
