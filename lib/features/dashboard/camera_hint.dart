import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/orb/cs_orb.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../l10n/app_localizations.dart';

/// คำแนะนำครั้งแรกเหนือปุ่มกล้อง: "กดค้างเพื่อเลือกประเภท"
///
/// ไม่หายเอง (ให้เวลาอ่านเท่าที่ต้องการ) และหลบน้องหมึกที่อยู่ข้าง ๆ
class CameraHint extends ConsumerWidget {
  const CameraHint({super.key, required this.onClose});

  final VoidCallback onClose;

  static const double _maxWidth = 300;
  static const double _margin = 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final safe = MediaQuery.paddingOf(context);
    final orbShown = ref.watch(settingsProvider.select((s) => s.orbVisible));
    final orbLeft = ref.watch(orbPlaceProvider).left;
    // น้องหมึกเว้นขอบ 16 และเว้นช่องว่างให้อีกหน่อย
    const orbSpace = orbSize + _margin + 8;
    return LayoutBuilder(
      builder: (context, box) {
        final minLeft = safe.left + (orbShown && orbLeft ? orbSpace : _margin);
        final maxRight =
            box.maxWidth -
            safe.right -
            (orbShown && !orbLeft ? orbSpace : _margin);
        final center = box.maxWidth / 2;
        final width = math.min(_maxWidth, maxRight - minLeft);
        final left = (center - width / 2).clamp(minLeft, maxRight - width);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: left),
              child: Container(
                key: const Key('cameraHint'),
                width: width,
                padding: const EdgeInsets.only(left: 14),
                decoration: BoxDecoration(
                  color: t.textPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          l10n.cameraHoldTip,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: t.surface,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('cameraHintClose'),
                      tooltip: l10n.cameraHoldTipClose,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      color: t.surface,
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
            ),
            // หางลูกศรชี้ลงที่ปุ่มกล้อง
            Padding(
              padding: EdgeInsets.only(left: center - 10),
              child: CustomPaint(
                size: const Size(20, 9),
                painter: _TailPainter(t.textPrimary),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}
