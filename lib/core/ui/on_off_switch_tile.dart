import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';
import 'motion.dart';

/// SwitchListTile ที่มีป้าย เปิด/ปิด เป็นข้อความเสมอ (ไม่สื่อสถานะด้วยสีอย่างเดียว)
/// ป้ายเด้งสั้น ๆ เมื่อสลับ และสั่นเบา ๆ (selectionClick)
///
/// [switchKey] ใส่ให้ SwitchListTile ข้างใน เพื่อให้หาและแตะด้วย key เดิมได้
class OnOffSwitchTile extends StatelessWidget {
  const OnOffSwitchTile({
    super.key,
    this.switchKey,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding = EdgeInsets.zero,
  });

  final Key? switchKey;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SwitchListTile(
      key: switchKey,
      contentPadding: contentPadding,
      secondary: secondary,
      title: Row(
        children: [
          Expanded(child: title),
          const SizedBox(width: 8),
          OnOffLabel(value: value),
        ],
      ),
      subtitle: subtitle,
      value: value,
      onChanged: onChanged == null
          ? null
          : (v) {
              HapticFeedback.selectionClick();
              onChanged(v);
            },
    );
  }
}

/// ป้าย "เปิด"/"ปิด" (ON/OFF) ที่เด้งเมื่อค่าเปลี่ยน
class OnOffLabel extends StatefulWidget {
  const OnOffLabel({super.key, required this.value});

  final bool value;

  @override
  State<OnOffLabel> createState() => _OnOffLabelState();
}

class _OnOffLabelState extends State<OnOffLabel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.bounce,
    value: 1,
  );

  static final _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.18,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.18,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 60,
    ),
  ]);

  @override
  void didUpdateWidget(OnOffLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !Motion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final style = context.appStyle;
    final on = widget.value;
    // ธีมทดลอง: ป้าย "เปิด" พื้นไล่สีโทนเข้ม ตัวอักษร onGradient (≥ 4.5:1)
    final gradient = on ? style.buttonGradient : null;
    // SwitchListTile บอกสถานะให้โปรแกรมอ่านหน้าจออยู่แล้ว ป้ายนี้สำหรับตา
    return ExcludeSemantics(
      child: ScaleTransition(
        key: const Key('onOffLabel'),
        scale: _scale.animate(_controller),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: on ? t.surfaceVariant : t.surface,
            gradient: gradient,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: gradient != null
                  ? t.accent
                  : on
                      ? t.primary
                      : t.border,
              width: 1.5,
            ),
          ),
          child: Text(
            on ? l10n.switchOn : l10n.switchOff,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: gradient != null
                  ? (style.onGradient ?? t.buttonText)
                  : t.textPrimary,
              fontWeight: on ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
