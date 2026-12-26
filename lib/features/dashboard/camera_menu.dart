import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/navigation/home_bar.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/ui/motion.dart';
import '../../l10n/app_localizations.dart';

/// เมนูของปุ่มกล้อง (กดค้าง): เลือกประเภทที่จะดู กางออกจากปุ่ม
///
/// คืนตัวเลือกที่แตะ หรือ null ถ้าปิดโดยไม่เลือก
Future<CameraChoice?> showCameraMenu(BuildContext context) {
  final bottom =
      MediaQuery.paddingOf(context).bottom +
      homeBarHeight(context) +
      homeBarRise +
      8;
  return showGeneralDialog<CameraChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    transitionDuration: Motion.of(context, Motion.medium),
    pageBuilder: (_, _, _) => Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: const SafeArea(
        bottom: false,
        minimum: EdgeInsets.all(16),
        child: Align(alignment: Alignment.bottomCenter, child: _CameraMenu()),
      ),
    ),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Motion.enter,
        reverseCurve: Motion.exit,
      );
      return FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          child: child,
          // จุดหมุนอยู่ที่ปุ่มกล้อง: เมนูกางขึ้นมาจากปุ่มและหดกลับลงไป
          builder: (context, child) {
            final size = MediaQuery.sizeOf(context);
            return Transform.scale(
              scale: 0.2 + 0.8 * curved.value,
              origin:
                  homeCameraCenter(context) -
                  Offset(size.width / 2, size.height / 2),
              child: child,
            );
          },
        ),
      );
    },
  );
}

class _CameraMenu extends ConsumerWidget {
  const _CameraMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Material(
        key: const Key('cameraMenu'),
        color: t.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: t.border, width: 1.5),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.cameraMenuTitle,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              for (final c in ref.watch(featureRegistryProvider).cameraChoices)
                ListTile(
                  key: Key('cameraChoice_${c.location}'),
                  minTileHeight: 52,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: Icon(c.icon, size: 28, color: t.primary),
                  title: Text(c.label(l10n), style: text.bodyLarge),
                  onTap: () => Navigator.of(context).pop(c),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
