import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/feature_list.dart';
import 'feature_module.dart';

/// ทะเบียนของทุกฟีเจอร์ Dashboard, router และ CS Orb อ่านจากที่นี่
class FeatureRegistry {
  FeatureRegistry(List<FeatureModule> modules)
    : modules = List.unmodifiable(modules) {
    final ids = <String>{};
    final locations = <String>{};
    for (final m in modules) {
      if (!ids.add(m.id)) {
        throw StateError('FeatureModule id ซ้ำ: ${m.id}');
      }
      if (!locations.add(m.location)) {
        throw StateError('FeatureModule location ซ้ำ: ${m.location}');
      }
      final paths = m.routes.whereType<GoRoute>().map((r) => r.path);
      if (!paths.contains(m.location)) {
        throw StateError('${m.id}: location ${m.location} ไม่อยู่ใน routes');
      }
    }
    if (modules.where((m) => m.isPrimaryAction).length > 1) {
      throw StateError('มี FeatureModule ที่เป็น primary action ได้ตัวเดียว');
    }
  }

  final List<FeatureModule> modules;

  FeatureModule? byId(String id) {
    for (final m in modules) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// ฟีเจอร์ที่เป็นปุ่มใหญ่ด้านบน Dashboard
  FeatureModule? get primaryAction {
    for (final m in modules) {
      if (m.isPrimaryAction && m.showInMenu) return m;
    }
    return null;
  }

  /// ฟีเจอร์ที่มีการ์ดบน Dashboard (ไม่รวมปุ่มใหญ่)
  List<FeatureModule> get dashboardModules => modules
      .where((m) => m.showInMenu && m.showOnDashboard && !m.isPrimaryAction)
      .toList();

  /// ฟีเจอร์บน Dashboard ที่อยู่ในหมวด [groups] (เรียงตามรายการลงทะเบียน)
  List<FeatureModule> dashboardIn(Set<FeatureGroup> groups) =>
      dashboardModules.where((m) => groups.contains(m.group)).toList();

  /// ฟีเจอร์ที่อยู่ในเมนูพับเก็บ
  List<FeatureModule> get collapsedModules => modules
      .where((m) => m.showInMenu && !m.showOnDashboard && !m.isPrimaryAction)
      .toList();

  /// เส้นทางทั้งหมดของทุกฟีเจอร์
  List<RouteBase> get routes => [for (final m in modules) ...m.routes];

  /// จำนวนปุ่มลัดในแผงของ CS Orb (2x2)
  static const int orbShortcutSlots = 4;

  /// ปุ่มลัดของ CS Orb เรียงตาม order (แผงแสดง [orbShortcutSlots] ปุ่มแรก)
  List<OrbShortcut> get orbShortcuts {
    final all = [
      for (final m in modules)
        for (final s in m.orbShortcuts)
          if (!s.featured) s,
    ];
    final sorted = [...all]..sort((a, b) => a.order.compareTo(b.order));
    return sorted;
  }

  /// ปุ่มลัดเด่นที่แสดงเต็มแถวเหนือแผง 2x2
  List<OrbShortcut> get featuredOrbShortcuts => [
    for (final m in modules)
      for (final s in m.orbShortcuts)
        if (s.featured) s,
  ];

  /// เส้นทางของ module ที่แสดง CS Orb / ไม่แสดง
  List<RouteBase> get orbRoutes => [
    for (final m in modules)
      if (m.showOrb) ...m.routes,
  ];
  List<RouteBase> get noOrbRoutes => [
    for (final m in modules)
      if (!m.showOrb) ...m.routes,
  ];

  /// เมนูกดค้างของปุ่มกล้อง ฟีเจอร์หลักอยู่ก่อน
  List<CameraChoice> get cameraChoices => [
    ...?primaryAction?.cameraChoices,
    for (final m in modules)
      if (!m.isPrimaryAction) ...m.cameraChoices,
  ];

  /// คำสั่ง CS Orb ทั้งหมด
  List<OrbCommand> get orbCommands => [
    for (final m in modules) ...m.orbCommands,
  ];
}

final featureRegistryProvider = Provider<FeatureRegistry>(
  (ref) => FeatureRegistry(featureModules),
);
