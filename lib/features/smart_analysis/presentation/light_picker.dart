import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/light_correction.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../l10n/app_localizations.dart';

IconData lightIcon(LightType type) => switch (type) {
  LightType.normal => Icons.auto_awesome_outlined,
  LightType.sun => Icons.wb_sunny_outlined,
  LightType.shade => Icons.cloud_outlined,
  LightType.warmBulb => Icons.lightbulb_outline,
  LightType.whiteBulb => Icons.fluorescent_outlined,
};

String lightName(AppLocalizations l10n, LightType type) => switch (type) {
  LightType.normal => l10n.lightNormal,
  LightType.sun => l10n.lightSun,
  LightType.shade => l10n.lightShade,
  LightType.warmBulb => l10n.lightWarmBulb,
  LightType.whiteBulb => l10n.lightWhiteBulb,
};

String _hint(AppLocalizations l10n, LightType type) => switch (type) {
  LightType.normal => l10n.lightNormalHint,
  LightType.sun => l10n.lightSunHint,
  LightType.shade => l10n.lightShadeHint,
  LightType.warmBulb => l10n.lightWarmBulbHint,
  LightType.whiteBulb => l10n.lightWhiteBulbHint,
};

/// เปิดแผ่นเลือกชนิดแสง แตะครั้งเดียวเลือกและปิด คืน null ถ้าปิดโดยไม่เลือก
Future<LightType?> showLightPicker(BuildContext context, LightType current) =>
    showModalBottomSheet<LightType>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _LightSheet(current: current),
    );

class _LightSheet extends StatelessWidget {
  const _LightSheet({required this.current});

  final LightType current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('lightSheet'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.lightTitle, style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            for (final type in LightType.values) ...[
              _LightTile(type: type, selected: type == current),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// ปุ่มใหญ่เต็มความกว้าง: ไอคอน + ชื่อ + คำอธิบาย
/// อันที่เลือกมีเครื่องหมายถูกและขอบหนา (ไม่สื่อด้วยสีอย่างเดียว)
class _LightTile extends StatelessWidget {
  const _LightTile({required this.type, required this.selected});

  final LightType type;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(context.appStyle.buttonRadius),
      side: selected
          ? BorderSide(color: t.primary, width: 3)
          : BorderSide(color: t.border, width: 1.5),
    );
    void pick() {
      HapticFeedback.selectionClick();
      Navigator.of(context).pop(type);
    }

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '${lightName(l10n, type)}, ${_hint(l10n, type)}',
      onTap: pick,
      excludeSemantics: true,
      child: Material(
        color: selected ? t.surfaceVariant : t.surface,
        shape: shape,
        child: InkWell(
          key: Key('light_${type.name}'),
          customBorder: shape,
          onTap: pick,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(lightIcon(type), size: 32, color: t.textPrimary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lightName(l10n, type),
                          style: text.titleMedium?.copyWith(
                            color: t.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _hint(l10n, type),
                          style: text.bodyMedium?.copyWith(
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.check_circle, size: 28, color: t.primary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
