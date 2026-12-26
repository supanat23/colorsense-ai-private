import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/feature_registry.dart';
import '../../core/storage/app_settings.dart';
import '../../core/storage/settings_store.dart';

/// ฟีเจอร์ที่เลือกเป็นปุ่มลัดได้ (วิเคราะห์สีอยู่บนแถบล่างเสมอ จึงไม่รวม)
final shortcutChoicesProvider = Provider<List<FeatureModule>>(
  (ref) => ref.watch(featureRegistryProvider).dashboardModules,
);

/// ปุ่มลัดบนหน้าหลักตามลำดับช่อง ไม่ซ้ำกันและครบทุกช่องเสมอ
///
/// ค่าที่บันทึกไว้แต่ไม่รู้จัก (เช่น ฟีเจอร์ถูกถอดออก) เติมด้วยค่าเริ่มต้นแทน
final homeShortcutsProvider = Provider<List<FeatureModule>>((ref) {
  final saved = ref.watch(settingsProvider.select((s) => s.homeShortcuts));
  final choices = ref.watch(shortcutChoicesProvider);
  final ids = {
    ...saved,
    ...defaultHomeShortcuts,
    for (final m in choices) m.id,
  };
  return [
    for (final id in ids)
      for (final m in choices)
        if (m.id == id) m,
  ].take(defaultHomeShortcuts.length).toList();
});

/// เปลี่ยนช่อง [slot] เป็นฟีเจอร์ [id] ถ้าอยู่ในช่องอื่นแล้วให้สลับที่กัน
Future<void> setHomeShortcut(WidgetRef ref, int slot, String id) {
  final ids = [for (final m in ref.read(homeShortcutsProvider)) m.id];
  final other = ids.indexOf(id);
  if (other >= 0) ids[other] = ids[slot];
  ids[slot] = id;
  return ref.read(settingsProvider.notifier).setHomeShortcuts(ids);
}
