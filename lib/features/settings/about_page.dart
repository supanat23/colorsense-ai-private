import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/colorsym_symbol.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// หน้าเกี่ยวกับแอป ระบุแหล่งที่มาของ ColorSym
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenAbout)),
      body: SafeArea(
        child: ListView(
          key: const Key('aboutList'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              l10n.appTitle,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(l10n.aboutIntro, style: text.bodyLarge),
            SectionHeader(l10n.aboutColorSymTitle),
            Text(
              l10n.aboutColorSymBody,
              key: const Key('aboutColorSymSource'),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              key: const Key('aboutSymbolLegend'),
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final code in colorSymSymbols.keys)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ColorSymSymbol(code: code, size: 40),
                      const SizedBox(width: 6),
                      Text(code, style: text.titleMedium),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              key: const Key('aboutColorSymStatus'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.gavel_outlined, color: t.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.aboutColorSymLicense,
                    key: const Key('aboutColorSymLicense'),
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.aboutColorSymShadeNote,
              style: text.bodyMedium?.copyWith(color: t.textSecondary),
            ),
            SectionHeader(l10n.aboutColorScienceTitle),
            Text(l10n.aboutColorScienceBody, style: text.bodyLarge),
            const SizedBox(height: 24),
            DisclaimerBanner(message: l10n.aboutNotMedical),
          ],
        ),
      ),
    );
  }
}
