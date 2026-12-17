import 'package:material_ui/material_ui.dart';

import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// นโยบายข้อมูลแบบสั้น: เก็บอะไร เก็บที่ไหน ส่งออกเมื่อไร ลบอย่างไร
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sections = [
      (l10n.privacyWhatTitle, l10n.privacyWhatBody, 'privacyWhat'),
      (l10n.privacyWhereTitle, l10n.privacyWhereBody, 'privacyWhere'),
      (l10n.privacySendTitle, l10n.privacySendBody, 'privacySend'),
      (l10n.privacyDeleteTitle, l10n.privacyDeleteBody, 'privacyDelete'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenPrivacy)),
      body: SafeArea(
        child: ListView(
          key: const Key('privacyList'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(l10n.privacyIntro, style: text.bodyLarge),
            for (final (title, body, key) in sections) ...[
              SectionHeader(title),
              Text(body, key: Key(key), style: text.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
