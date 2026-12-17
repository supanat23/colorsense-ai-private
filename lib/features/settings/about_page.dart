import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/coloradd_symbol.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// หน้าเกี่ยวกับแอป ระบุแหล่งที่มาของ ColorADD
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final symbolsReady = colorAddSymbols.isNotEmpty;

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
            SectionHeader(l10n.aboutColorAddTitle),
            Text(
              l10n.aboutColorAddBody,
              key: const Key('aboutColorAddSource'),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 12),
            Row(
              key: const Key('aboutColorAddStatus'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  symbolsReady
                      ? Icons.check_circle_outline
                      : Icons.hourglass_empty,
                  color: t.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    symbolsReady
                        ? l10n.aboutColorAddReady
                        : l10n.aboutColorAddPending,
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                ),
              ],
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
