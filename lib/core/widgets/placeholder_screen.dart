import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'disclaimer_banner.dart';

/// หน้าชั่วคราวของฟีเจอร์ที่ยังไม่ได้ทำ (มีแค่หัวข้อ)
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, this.disclaimer});

  final String Function(AppLocalizations l10n) title;

  /// ข้อความเตือนที่ต้องแสดงเสมอในหน้านี้ (เช่น หน้าคัดกรอง อาหาร จราจร)
  final String? Function(AppLocalizations l10n)? disclaimer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final warning = disclaimer?.call(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(title(l10n))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (warning != null) ...[
            DisclaimerBanner(message: warning),
            const SizedBox(height: 16),
          ],
          Text(l10n.placeholderBody),
        ],
      ),
    );
  }
}
