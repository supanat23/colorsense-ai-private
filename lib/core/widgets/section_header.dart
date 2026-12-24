import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';

/// หัวข้อของส่วนในหน้า (ประกาศเป็น header ให้ TalkBack/VoiceOver)
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.text, {
    super.key,
    this.icon,
    this.padding = const EdgeInsets.only(top: 24, bottom: 8),
  });

  final String text;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );
    return Padding(
      padding: padding,
      child: Semantics(
        header: true,
        child: icon == null
            ? label
            : Row(
                children: [
                  Icon(icon, size: 22, color: context.tokens.primary),
                  const SizedBox(width: 8),
                  Expanded(child: label),
                ],
              ),
      ),
    );
  }
}
