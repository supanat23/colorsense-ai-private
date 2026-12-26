import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../storage/settings_store.dart';
import '../theme/color_tokens.dart';
import '../theme/vision_profile.dart';
import 'simulation_matrices.dart';

/// การจำลองที่เปิดอยู่: ประเภทและความรุนแรง
typedef VisionSimulation = ({VisionProfile type, int severity});

/// การจำลองที่เปิดอยู่ (null = ปิด แสดงสีจริง)
final visionSimulationProvider = Provider<VisionSimulation?>((ref) {
  final (on, type, severity) = ref.watch(
    settingsProvider.select(
      (s) => (s.simulateVision, s.simulatedVision, s.simulationSeverity),
    ),
  );
  return on ? (type: type, severity: severity) : null;
});

/// ฟิลเตอร์แสดงผล: แปลงเป็น RGB เชิงเส้น คูณเมทริกซ์ แล้วแปลงกลับเป็น sRGB
/// (เมทริกซ์ใช้กับค่าเชิงเส้น ถ้าคูณกับ sRGB ตรง ๆ สีจะเพี้ยน)
ui.ImageFilter simulationFilter(VisionSimulation simulation) {
  final m = simulationMatrix(simulation.type, simulation.severity);
  return ui.ImageFilter.compose(
    outer: const ColorFilter.linearToSrgbGamma(),
    inner: ui.ImageFilter.compose(
      outer: ColorFilter.matrix([
        for (var row = 0; row < 3; row++) ...[
          ...m.sublist(row * 3, row * 3 + 3),
          0,
          0,
        ],
        0, 0, 0, 1, 0, //
      ]),
      inner: const ColorFilter.srgbToLinearGamma(),
    ),
  );
}

/// แสดง [child] ผ่าน [simulation] (null = สีจริง)
///
/// เปลี่ยนเฉพาะสิ่งที่วาดบนจอ ไม่แตะพิกเซลของภาพหรือเฟรมที่ใช้วัดสี
class SimulatedColors extends StatelessWidget {
  const SimulatedColors({
    super.key,
    required this.simulation,
    required this.child,
  });

  final VisionSimulation? simulation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = simulation;
    // คงโครงสร้างเดิมไว้เสมอ เปิด/ปิดแล้วภาพสดและระดับซูมไม่ถูกสร้างใหม่
    return ImageFiltered(
      enabled: s != null,
      imageFilter: s == null
          ? const ColorFilter.linearToSrgbGamma()
          : simulationFilter(s),
      child: child,
    );
  }
}

/// ภาพกล้องหรือรูปถ่ายที่จำลองตามการตั้งค่า
class VisionSimulationView extends ConsumerWidget {
  const VisionSimulationView({
    super.key,
    this.enabled = true,
    required this.child,
  });

  /// false = หน้านี้แสดงสีจริงเสมอ (เช่น ไฟจราจร)
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SimulatedColors(
    simulation: enabled ? ref.watch(visionSimulationProvider) : null,
    child: child,
  );
}

/// ป้ายบอกว่าภาพที่เห็นเป็นภาพจำลอง แตะเพื่อปิด (ไม่แสดงอะไรถ้าปิดอยู่)
class VisionSimulationBadge extends ConsumerWidget {
  const VisionSimulationBadge({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(visionSimulationProvider);
    if (s == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final type = switch (s.type) {
      VisionProfile.protanopia => l10n.simShortProtan,
      VisionProfile.deuteranopia => l10n.simShortDeutan,
      VisionProfile.tritanopia => l10n.simShortTritan,
      VisionProfile.monochromacy => l10n.simShortMono,
      VisionProfile.normal => l10n.profileNormal,
    };
    final percent = s.severity * 10;
    void turnOff() =>
        ref.read(settingsProvider.notifier).setSimulateVision(false);
    return Padding(
      padding: padding,
      child: Semantics(
        container: true,
        button: true,
        label: l10n.simBadgeSemantics(type, percent),
        onTap: turnOff,
        excludeSemantics: true,
        child: Material(
          color: t.surface.withValues(alpha: 0.94),
          shape: StadiumBorder(
            side: BorderSide(color: t.textPrimary, width: 2),
          ),
          child: InkWell(
            key: const Key('simulationBadge'),
            customBorder: const StadiumBorder(),
            onTap: turnOff,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility_outlined, color: t.textPrimary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.simBadge(type, percent),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: t.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.close, size: 20, color: t.textPrimary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
