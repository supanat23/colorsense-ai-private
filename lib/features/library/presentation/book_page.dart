import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/color_name_label.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../application/colorsym_lessons.dart';
import 'library_page.dart';
import 'mixing_quiz.dart';

/// สีอ้างอิงหลักของสัญลักษณ์ [code]
ColorReference symReference(WidgetRef ref, String code) => ref
    .read(colorClassifierProvider)
    .references
    .firstWhere((r) => r.id == symReferenceIds[code]);

/// คำบอกรูปทรงของสัญลักษณ์ (ให้คนที่ใช้โปรแกรมอ่านหน้าจอเรียนได้ด้วย)
String symShape(AppLocalizations l10n, String code) => switch (code) {
  'R' => l10n.symShapeR,
  'Y' => l10n.symShapeY,
  'B' => l10n.symShapeB,
  'W' => l10n.symShapeW,
  'K' => l10n.symShapeK,
  'O' => l10n.symShapeO,
  'G' => l10n.symShapeG,
  'V' => l10n.symShapeV,
  'N' => l10n.symShapeN,
  'P' => l10n.symShapeP,
  _ => l10n.symShapeA,
};

/// เปิดอ่านหนังสือหนึ่งเล่ม
class BookPage extends ConsumerStatefulWidget {
  const BookPage({super.key, required this.book});

  final LibraryBook book;

  @override
  ConsumerState<BookPage> createState() => _BookPageState();
}

class _BookPageState extends ConsumerState<BookPage> {
  // เก็บไว้ตั้งแต่เปิดหน้า เพราะ dispose ใช้ ref ไม่ได้
  late final TtsService _tts;
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
  }

  @override
  void dispose() {
    if (_reading) _tts.stop();
    super.dispose();
  }

  String _name(AppLocalizations l10n, String code) =>
      ColorNameLabel.nameOf(l10n, symReference(ref, code));

  /// ข้อความที่อ่านออกเสียงของแต่ละเล่ม (null = ไม่มีปุ่มอ่าน)
  String? _speech(AppLocalizations l10n) {
    String shape(String c) => '${_name(l10n, c)}: ${symShape(l10n, c)}';
    return switch (widget.book) {
      LibraryBook.intro => [
        l10n.libraryIntroWhat,
        l10n.libraryIntroWhy,
        l10n.libraryIntroApp,
      ].join('\n'),
      LibraryBook.basics => [
        l10n.libraryBasicsLead,
        ...primarySymCodes.map(shape),
        l10n.libraryNeutralLead,
        ...neutralSymCodes.map(shape),
      ].join('\n'),
      LibraryBook.mixing => [
        l10n.libraryMixingLead,
        for (final MapEntry(:key, :value) in symMixes.entries)
          l10n.libraryMixSpoken(
            value.map((c) => _name(l10n, c)).join(' + '),
            _name(l10n, key),
          ),
      ].join('\n'),
      LibraryBook.symbols => symReferenceIds.keys.map(shape).join('\n'),
      LibraryBook.quiz => null,
    };
  }

  Future<void> _toggleRead(String speech) async {
    if (_reading) {
      setState(() => _reading = false);
      await _tts.stop();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _reading = true);
    final outcome = await speakWithSettings(
      ref,
      speech,
      languageCode: l10n.localeName,
    );
    if (!mounted || !_reading) return;
    setState(() => _reading = false);
    if (outcome != SpeakOutcome.spoken) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.localeName == 'th' && outcome == SpeakOutcome.missingVoice
                ? l10n.orbVoiceMissing
                : l10n.ttsFailedTitle,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final speech = _speech(l10n);
    final next = widget.book.index + 1 < LibraryBook.values.length
        ? LibraryBook.values[widget.book.index + 1]
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(libraryBookTitle(l10n, widget.book)),
        actions: [
          if (speech != null)
            IconButton(
              key: const Key('bookReadButton'),
              tooltip: _reading ? l10n.libraryStopReading : l10n.libraryRead,
              icon: Icon(_reading ? Icons.stop : Icons.volume_up),
              onPressed: () => unawaited(_toggleRead(speech)),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('bookList'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
          children: [
            ...switch (widget.book) {
              LibraryBook.intro => _intro(l10n),
              LibraryBook.basics => _basics(l10n),
              LibraryBook.mixing => _mixing(l10n),
              LibraryBook.symbols => _symbols(l10n),
              LibraryBook.quiz => [const MixingQuiz()],
            },
            if (next != null) ...[
              const SizedBox(height: 24),
              AppButton(
                key: const Key('nextBookButton'),
                label: l10n.libraryNextBook(libraryBookTitle(l10n, next)),
                icon: Icons.arrow_forward,
                expand: true,
                onPressed: () =>
                    context.pushReplacement('/library/${next.name}'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _lead(String text) =>
      Text(text, style: Theme.of(context).textTheme.bodyLarge);

  List<Widget> _intro(AppLocalizations l10n) => [
    _lead(l10n.libraryIntroWhat),
    SectionHeader(l10n.libraryIntroWhyTitle),
    _lead(l10n.libraryIntroWhy),
    SectionHeader(l10n.libraryIntroAppTitle),
    _lead(l10n.libraryIntroApp),
    const SizedBox(height: 12),
    _Paper(
      child: ColorNameLabel.reference(
        symReference(ref, 'B'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
    SectionHeader(l10n.libraryCreditTitle),
    Text(l10n.aboutColorSymBody),
    const SizedBox(height: 8),
    Text(l10n.aboutColorSymLicense),
  ];

  List<Widget> _basics(AppLocalizations l10n) => [
    _lead(l10n.libraryBasicsLead),
    const SizedBox(height: 12),
    for (final c in primarySymCodes) _SymbolCard(code: c),
    SectionHeader(l10n.libraryNeutralTitle),
    _lead(l10n.libraryNeutralLead),
    const SizedBox(height: 12),
    for (final c in neutralSymCodes) _SymbolCard(code: c),
  ];

  List<Widget> _mixing(AppLocalizations l10n) => [
    _lead(l10n.libraryMixingLead),
    const SizedBox(height: 12),
    for (final MapEntry(:key, :value) in symMixes.entries)
      _Paper(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MixEquation(parts: value, result: key),
            const SizedBox(height: 8),
            Text(symShape(l10n, key)),
          ],
        ),
      ),
  ];

  List<Widget> _symbols(AppLocalizations l10n) => [
    _lead(l10n.librarySymbolsLead),
    const SizedBox(height: 12),
    for (final c in symReferenceIds.keys) _SymbolCard(code: c, shades: true),
  ];
}

/// กระดาษหนึ่งแผ่นในหนังสือ
class _Paper extends StatelessWidget {
  const _Paper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
      ),
      child: child,
    );
  }
}

/// สัญลักษณ์ตัวใหญ่ + ชื่อสี + รูปทรง ([shades] = แสดงเฉดที่ใช้สัญลักษณ์เดียวกัน)
class _SymbolCard extends ConsumerWidget {
  const _SymbolCard({required this.code, this.shades = false});

  final String code;
  final bool shades;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final main = symReference(ref, code);
    final others = ref
        .read(colorClassifierProvider)
        .references
        .where((r) => r.colorSymCode == code && r.id != main.id)
        .toList();
    return _Paper(
      key: Key('symbolCard_$code'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ColorNameLabel.reference(
                  main,
                  symbolSize: 64,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(symShape(l10n, code)),
              ],
            ),
          ),
          if (shades && others.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.librarySameSymbol,
              style: text.bodyMedium?.copyWith(color: t.textSecondary),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [for (final r in others) ColorNameLabel.reference(r)],
            ),
          ],
        ],
      ),
    );
  }
}

/// สมการผสมสัญลักษณ์ เช่น แดง + เหลือง = ส้ม ([result] เป็น null = เครื่องหมาย ?)
class MixEquation extends ConsumerWidget {
  const MixEquation({super.key, required this.parts, this.result});

  final List<String> parts;
  final String? result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    final result = this.result;
    return MergeSemantics(
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (i, c) in parts.indexed) ...[
            if (i > 0) Text('+', style: style),
            ColorNameLabel.reference(
              symReference(ref, c),
              symbolSize: 40,
              style: style,
            ),
          ],
          // ผลลัพธ์อยู่บรรทัดเดียวกับเครื่องหมายเท่ากับเสมอ
          if (result == null)
            Text('= ?', style: style)
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('=', style: style),
                const SizedBox(width: 10),
                Flexible(
                  child: ColorNameLabel.reference(
                    symReference(ref, result),
                    symbolSize: 40,
                    style: style,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
