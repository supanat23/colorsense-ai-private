import 'package:material_ui/material_ui.dart';

import '../../../core/theme/color_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// แบนเนอร์ถาวรของผู้ช่วยจราจร: ใช้ประกอบการตัดสินใจเท่านั้น
class TrafficSafetyBanner extends StatelessWidget {
  const TrafficSafetyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppLocalizations.of(context).disclaimerTraffic;
    return Semantics(
      container: true,
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Container(
        key: const Key('trafficSafetyBanner'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          border: Border(bottom: BorderSide(color: t.warning, width: 3)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: t.textPrimary, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: t.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
