import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';

/// เมนูพับเก็บ: แตะหัวข้อเพื่อเปิด/ปิดรายการด้านใน
class CollapsibleMenu extends StatefulWidget {
  const CollapsibleMenu({
    super.key,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  State<CollapsibleMenu> createState() => _CollapsibleMenuState();
}

class _CollapsibleMenuState extends State<CollapsibleMenu> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: InkWell(
            key: const Key('collapsibleMenuHeader'),
            borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
            focusColor: t.focus.withValues(alpha: 0.12),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: t.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_expanded) ...widget.children,
      ],
    );
  }
}
