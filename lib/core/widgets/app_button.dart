import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import '../theme/gradient_shapes.dart';
import '../theme/style_tokens.dart';

enum AppButtonVariant { primary, secondary }

/// ปุ่มกลางของแอป
///
/// - ขนาดแตะอย่างน้อย 48x48 dp
/// - focus: วงแหวนสี focus หนา 3 dp รอบปุ่ม
/// - selected: ขอบหนาและไอคอนเครื่องหมายถูก (ไม่ใช้สีอย่างเดียว)
/// - disabled: พื้นเรียบ ขอบและตัวอักษรสี disabled พร้อมไอคอนห้าม
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.selected = false,
    this.large = false,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool selected;

  /// ปุ่มใหญ่ (สูงอย่างน้อย 72 dp) สำหรับการกระทำหลักของหน้า
  final bool large;

  /// ขยายเต็มความกว้าง
  final bool expand;
  final String? semanticLabel;

  static const double minTouchSize = 48;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = context.appStyle;
    final text = Theme.of(context).textTheme;
    final enabled = widget.onPressed != null;
    final primary = widget.variant == AppButtonVariant.primary;
    // ธีมทดลอง: ปุ่มหลักพื้นไล่สีโทนเข้ม ปุ่มรองขอบไล่สีบนพื้นการ์ด
    final fillGradient =
        enabled && primary ? style.buttonGradient : null;
    final outlineGradient =
        enabled && !primary && !widget.selected ? style.accentGradient : null;

    final Color background;
    final Color foreground;
    final BorderSide side;
    if (!enabled) {
      background = t.surface;
      foreground = t.disabled;
      side = BorderSide(color: t.disabled, width: 1.5);
    } else if (primary) {
      background = t.button;
      foreground = fillGradient == null
          ? t.buttonText
          : (style.onGradient ?? t.buttonText);
      side = widget.selected
          ? BorderSide(color: t.textPrimary, width: 3)
          : BorderSide.none;
    } else {
      background = widget.selected ? t.surfaceVariant : t.surface;
      foreground = t.primary;
      side = outlineGradient != null
          ? BorderSide.none
          : BorderSide(
              color: widget.selected ? t.primary : t.border,
              width: widget.selected ? 3 : 1.5,
            );
    }

    final IconData? leading = !enabled
        ? (widget.icon ?? Icons.block)
        : widget.selected
            ? Icons.check
            : widget.icon;

    final radiusValue =
        widget.large ? style.largeButtonRadius : style.buttonRadius;
    final radius = BorderRadius.circular(radiusValue);
    final label = Text(
      widget.label,
      textAlign: TextAlign.center,
      style: (widget.large ? text.titleLarge : text.labelLarge)
          ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
    );

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: widget.large ? 20 : 12,
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[
            Icon(leading, color: foreground, size: widget.large ? 32 : 20),
            const SizedBox(width: 10),
          ],
          Flexible(child: label),
        ],
      ),
    );

    final sized = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: AppButton.minTouchSize,
        minHeight: widget.large ? 72 : AppButton.minTouchSize,
      ),
      child: outlineGradient == null
          ? content
          : CustomPaint(
              painter: GradientOutlinePainter(
                gradient: outlineGradient,
                radius: radiusValue,
              ),
              child: content,
            ),
    );
    final ink = InkWell(
      onTap: widget.onPressed,
      onFocusChange: (f) => setState(() => _focused = f),
      focusColor: t.focus.withValues(alpha: 0.12),
      child: sized,
    );
    final button = Material(
      color: fillGradient == null ? background : background.withAlpha(0),
      shape: RoundedRectangleBorder(borderRadius: radius, side: side),
      clipBehavior: Clip.antiAlias,
      child: fillGradient == null
          ? ink
          : Ink(
              key: const Key('appButtonGradient'),
              decoration: BoxDecoration(gradient: fillGradient),
              child: ink,
            ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radiusValue + 3),
          border: Border.all(
            color: _focused ? t.focus : t.focus.withValues(alpha: 0),
            width: 3,
          ),
        ),
        child: widget.expand
            ? SizedBox(width: double.infinity, child: button)
            : button,
      ),
    );
  }
}
