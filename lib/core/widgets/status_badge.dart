import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';

/// ชนิดของสถานะ แต่ละชนิดมีไอคอนรูปทรงต่างกัน
enum StatusKind { success, warning, error, info }

/// ไอคอนของแต่ละสถานะ: วงกลม / สามเหลี่ยม / สี่เหลี่ยม / วงกลม i
IconData statusIcon(StatusKind kind) => switch (kind) {
      StatusKind.success => Icons.check_circle,
      StatusKind.warning => Icons.warning_rounded,
      StatusKind.error => Icons.disabled_by_default,
      StatusKind.info => Icons.info,
    };

/// ป้ายสถานะ: ไอคอน + ข้อความเสมอ ไม่ใช้สีอย่างเดียว
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.kind, required this.label});

  final StatusKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = switch (kind) {
      StatusKind.success => t.success,
      StatusKind.warning => t.warning,
      StatusKind.error => t.error,
      StatusKind.info => t.primary,
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(statusIcon(kind), color: color, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
