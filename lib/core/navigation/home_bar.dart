import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';
import '../ui/motion.dart';

/// ขนาดปุ่มกลม และส่วนที่นูนพ้นขอบบนของแถบ (dp)
const double _centerSize = 72;
const double homeBarRise = 24;

/// ขยายตัวอักษรตามระบบได้ไม่เกินนี้ (เท่ากับ NavigationBar ของ Material)
const double _maxTextScale = 1.3;

/// ความสูงของแถบหัวข้อด้านล่างของหน้าหลัก ไม่รวมส่วนที่ปุ่มกลางนูนขึ้นมา
/// (สูงขึ้นตามขนาดตัวอักษร)
///
/// CS Orb ใช้ค่านี้เพื่อลอยเหนือแถบ
double homeBarHeight(BuildContext context) {
  final label = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: _maxTextScale)
      .scale(Theme.of(context).textTheme.labelLarge?.fontSize ?? 14);
  return math.max(80, _centerSize - homeBarRise + 6 + label * 1.7);
}

/// จุดกลางของปุ่มกล้องบนจอ (หน้าจอและเมนูขยายออกจากจุดนี้)
Offset homeCameraCenter(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return Offset(
    size.width / 2,
    size.height -
        MediaQuery.paddingOf(context).bottom -
        homeBarHeight(context) -
        homeBarRise +
        _centerSize / 2,
  );
}

/// ปุ่มหนึ่งปุ่มบน [HomeBar]
@immutable
class HomeBarItem {
  const HomeBarItem({
    required this.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.selectedIcon,
    this.selected = false,
    this.onLongPress,
    this.longPressHint,
  });

  final Key key;
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  /// กดค้าง (เฉพาะปุ่มกลาง) และคำบอกสำหรับเสียงอ่านหน้าจอ
  final VoidCallback? onLongPress;
  final String? longPressHint;
}

/// แถบล่างของหน้าหลัก: หัวข้อซ้าย 2 ขวา 2 และปุ่มกลมใหญ่ตรงกลาง
///
/// มีเส้นคั่นระหว่างหัวข้อ หัวข้อที่เลือกมีแถบสี ไอคอนทึบ และตัวหนา
class HomeBar extends StatelessWidget {
  const HomeBar({
    super.key,
    required this.left,
    required this.center,
    required this.right,
  });

  final List<HomeBarItem> left;
  final HomeBarItem center;
  final List<HomeBarItem> right;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final height = homeBarHeight(context);
    final safe = MediaQuery.paddingOf(context);
    final bottom = safe.bottom;
    // จอแนวนอนที่มีรอยบาก: เว้นสองข้างเท่ากัน ปุ่มกลางจึงยังอยู่กลางจอ
    final edge = math.max(safe.left, safe.right);

    Widget side(List<HomeBarItem> items) => Expanded(
      flex: 2,
      child: Row(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0)
              Container(
                key: Key('homeBarDivider_${item.label}'),
                width: 1.5,
                height: height * 0.6,
                color: t.border,
              ),
            Expanded(child: _Tab(item: item)),
          ],
        ],
      ),
    );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: SizedBox(
        height: height + homeBarRise + bottom,
        child: Stack(
          children: [
            Positioned.fill(
              top: homeBarRise,
              child: Material(
                key: const Key('homeBar'),
                color: t.surface,
                shape: Border(top: BorderSide(color: t.border, width: 1.5)),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(edge, 0, edge, bottom),
                  child: Row(
                    children: [side(left), const Spacer(), side(right)],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              left: edge,
              right: edge,
              bottom: bottom,
              child: Row(
                children: [
                  const Spacer(flex: 2),
                  Expanded(child: _CenterButton(item: center)),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ชื่อใต้ไอคอน ย่อให้พอดีช่องแทนการตัดคำ
class _Label extends StatelessWidget {
  const _Label(this.text, {required this.bold});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: context.tokens.textPrimary,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item});

  final HomeBarItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final selected = item.selected;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          key: item.key,
          onTap: item.onTap,
          focusColor: t.focus.withValues(alpha: 0.24),
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 32,
                  decoration: selected
                      ? ShapeDecoration(
                          color: t.button,
                          shape: const StadiumBorder(),
                        )
                      : null,
                  child: Icon(
                    selected ? item.selectedIcon ?? item.icon : item.icon,
                    size: 26,
                    color: selected ? t.buttonText : t.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Flexible(child: _Label(item.label, bold: selected)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterButton extends StatefulWidget {
  const _CenterButton({required this.item});

  final HomeBarItem item;

  @override
  State<_CenterButton> createState() => _CenterButtonState();
}

class _CenterButtonState extends State<_CenterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final t = context.tokens;
    final style = context.appStyle;
    final gradient = style.buttonGradient;
    final on = gradient == null ? t.buttonText : style.onGradient!;
    return MergeSemantics(
      child: Semantics(
        button: true,
        onLongPressHint: item.longPressHint,
        child: GestureDetector(
          key: item.key,
          behavior: HitTestBehavior.opaque,
          onTap: item.onTap,
          onLongPress: item.onLongPress,
          child: Column(
            children: [
              // วงนอกสีพื้นแถบ + ขอบ ให้ปุ่มแยกจากแถบชัดเจน
              AnimatedScale(
                scale: _pressed ? 0.92 : 1,
                duration: Motion.of(context, Motion.fast),
                child: SizedBox(
                  height: _centerSize,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      width: _centerSize,
                      height: _centerSize,
                      padding: const EdgeInsets.all(4),
                      decoration: ShapeDecoration(
                        color: t.surface,
                        shape: CircleBorder(
                          side: BorderSide(color: t.border, width: 1.5),
                        ),
                      ),
                      child: Material(
                        color: t.button,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: Ink(
                          decoration: BoxDecoration(gradient: gradient),
                          child: InkWell(
                            onTap: item.onTap,
                            onLongPress: item.onLongPress,
                            onHighlightChanged: (v) =>
                                setState(() => _pressed = v),
                            focusColor: on.withValues(alpha: 0.24),
                            // ลูกศรชี้ขึ้น: กดค้างแล้วมีเมนูกางขึ้นมา
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (item.onLongPress != null)
                                  SizedBox(
                                    height: 14,
                                    child: OverflowBox(
                                      maxHeight: 22,
                                      child: Icon(
                                        Icons.expand_less,
                                        key: const Key('cameraHoldArrow'),
                                        size: 22,
                                        color: on,
                                      ),
                                    ),
                                  ),
                                Icon(item.icon, size: 34, color: on),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: Center(child: _Label(item.label, bold: true))),
            ],
          ),
        ),
      ),
    );
  }
}
