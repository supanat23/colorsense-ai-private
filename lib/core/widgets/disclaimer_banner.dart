import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';

/// แบนเนอร์ข้อความเตือน/ข้อจำกัด เช่น "ไม่ใช่การวินิจฉัยทางการแพทย์"
class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key, required this.message, this.icon = Icons.info_outline});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
          border: Border(left: BorderSide(color: t.warning, width: 4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: t.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
