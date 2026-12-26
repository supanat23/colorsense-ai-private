import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/colorsym_symbol.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../application/colorsym_lessons.dart';

String libraryBookTitle(AppLocalizations l10n, LibraryBook book) =>
    switch (book) {
      LibraryBook.intro => l10n.libraryBookIntro,
      LibraryBook.basics => l10n.libraryBookBasics,
      LibraryBook.mixing => l10n.libraryBookMixing,
      LibraryBook.symbols => l10n.libraryBookSymbols,
      LibraryBook.quiz => l10n.libraryBookQuiz,
    };

/// ห้องสมุด: ชั้นหนังสือ แตะเล่มไหนก็เปิดอ่านเล่มนั้น
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // ขนาดจริงหลังรวมการตั้งค่าของแอป (อยู่ในธีม) และของระบบ
    final titleSize = MediaQuery.textScalerOf(context)
        .scale(text.titleMedium?.fontSize ?? 16);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenLibrary)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // ตัวอักษรใหญ่หรือจอแคบ: ชั้นละเล่ม ไม่ให้ชื่อหนังสือถูกบีบ
            final perShelf = titleSize > 21 || box.maxWidth < 320 ? 1 : 2;
            const books = LibraryBook.values;
            return ListView(
              key: const Key('libraryList'),
              // เว้นล่างให้น้องหมึกที่ลอยอยู่มุมจอ
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
              children: [
                const _ReadingCorner(),
                const SizedBox(height: 16),
                Text(l10n.libraryWelcome, style: text.bodyLarge),
                const SizedBox(height: 20),
                for (var i = 0; i < books.length; i += perShelf) ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var k = i; k < i + perShelf; k++) ...[
                          if (k > i) const SizedBox(width: 12),
                          Expanded(
                            child: k < books.length
                                ? _BookCover(book: books[k], number: k + 1)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const _Plank(),
                  const SizedBox(height: 20),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// แผ่นไม้ของชั้นหนังสือ
class _Plank extends StatelessWidget {
  const _Plank();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 12,
      decoration: BoxDecoration(
        color: t.border,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
      ),
    );
  }
}

/// ภาพประกอบมุมอ่านหนังสือ (ตกแต่งเท่านั้น โปรแกรมอ่านหน้าจอข้ามไป)
class _ReadingCorner extends StatelessWidget {
  const _ReadingCorner();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget spine(double w, double h, Color c) => Container(
      width: w,
      height: h,
      margin: const EdgeInsets.only(right: 3),
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color: c,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
      child: Container(height: 3, color: t.surface),
    );
    return ExcludeSemantics(
      child: Container(
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.border),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  spine(20, 76, t.primary),
                  spine(16, 62, t.secondary),
                  spine(24, 84, t.accent),
                  spine(18, 70, t.textSecondary),
                  spine(22, 78, t.secondary),
                  const SizedBox(width: 16),
                  Icon(Icons.auto_stories, size: 64, color: t.primary),
                  const SizedBox(width: 12),
                  Icon(Icons.light, size: 76, color: t.textPrimary),
                  const SizedBox(width: 12),
                  spine(18, 66, t.accent),
                  spine(22, 82, t.primary),
                ],
              ),
            ),
            const _Plank(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _BookCover extends StatelessWidget {
  const _BookCover({required this.book, required this.number});

  final LibraryBook book;
  final int number;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final spine = switch (book) {
      LibraryBook.intro || LibraryBook.symbols => t.primary,
      LibraryBook.basics || LibraryBook.quiz => t.secondary,
      LibraryBook.mixing => t.accent,
    };
    final emblem = switch (book) {
      LibraryBook.intro => Icon(Icons.menu_book, size: 40, color: t.primary),
      LibraryBook.basics => const ColorSymSymbol(code: 'R', size: 44),
      LibraryBook.mixing => const ColorSymSymbol(code: 'O', size: 44),
      LibraryBook.symbols => const ColorSymSymbol(code: 'N', size: 44),
      LibraryBook.quiz => Icon(
        Icons.extension_outlined,
        size: 40,
        color: t.primary,
      ),
    };
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: t.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(4),
              right: Radius.circular(12),
            ),
            side: BorderSide(color: t.border, width: 1.5),
          ),
          child: InkWell(
            key: Key('libraryBook_${book.name}'),
            onTap: () => context.push('/library/${book.name}'),
            focusColor: t.focus.withValues(alpha: 0.12),
            child: Container(
              constraints: const BoxConstraints(minHeight: 150),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: spine, width: 14)),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  emblem,
                  const SizedBox(height: 10),
                  Text(
                    l10n.libraryBookNumber(number),
                    style: text.bodySmall?.copyWith(color: t.textSecondary),
                  ),
                  Text(
                    libraryBookTitle(l10n, book),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
