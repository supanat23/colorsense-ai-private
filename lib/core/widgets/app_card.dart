import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';

/// การ์ดกลางของแอป ถ้ามี [onTap] จะกดได้และมีขนาดแตะอย่างน้อย 48 dp
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(padding: padding, child: child),
    );
    // รวมข้อความในการ์ดเป็นปุ่มเดียว ให้ TalkBack/VoiceOver อ่านชื่อและคำอธิบายพร้อมกัน
    final card = Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: Card(
        margin: EdgeInsets.zero,
        color: t.surface,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? body
            : InkWell(
                onTap: onTap,
                focusColor: t.focus.withValues(alpha: 0.12),
                child: body,
              ),
      ),
    );
    return onTap == null ? card : MergeSemantics(child: card);
  }
}

/// แถวของการ์ดเมนู: ไอคอน + ชื่อ + คำอธิบาย + ลูกศร
class AppCardTile extends StatelessWidget {
  const AppCardTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 32, color: t.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: text.bodyMedium?.copyWith(color: t.textSecondary)),
                ],
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right, color: t.textSecondary),
        ],
      ),
    );
  }
}
