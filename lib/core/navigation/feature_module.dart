import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// หมวดของฟีเจอร์ ใช้จัดกลุ่มในเมนู
///
/// - analyze: ดูสี (ปุ่มใหญ่)  - dailyLife: ตัวช่วยประจำวัน
/// - history, vision: ของฉัน   - assistant, settings: คุยและตั้งค่า
enum FeatureGroup {
  analyze,
  dailyLife,
  history,
  vision,
  assistant,
  settings,
  learning,
  system,
}

/// ระดับการทำงานแบบออฟไลน์ของฟีเจอร์
enum OfflineLevel { full, partial, none }

/// บอกว่าฟีเจอร์ใช้งานออฟไลน์ได้แค่ไหน และข้อความแจ้งข้อจำกัด
@immutable
class OfflineSupport {
  const OfflineSupport.full() : level = OfflineLevel.full, limitation = null;

  const OfflineSupport.partial(this.limitation) : level = OfflineLevel.partial;

  const OfflineSupport.none(this.limitation) : level = OfflineLevel.none;

  final OfflineLevel level;

  /// ข้อความแจ้งข้อจำกัด (จาก ARB) เมื่อใช้งานออฟไลน์ได้ไม่เต็มที่
  final String Function(AppLocalizations l10n)? limitation;
}

/// คำพูดที่ใช้เรียกฟีเจอร์ผ่าน CS Orb (ใช้จริงใน Phase 7 และ 11)
@immutable
class OrbCommand {
  const OrbCommand({
    required this.id,
    required this.location,
    this.keywordsTh = const [],
    this.keywordsEn = const [],
  });

  final String id;

  /// เส้นทางที่จะเปิดเมื่อคำสั่งตรง เช่น `/analyze`
  final String location;
  final List<String> keywordsTh;
  final List<String> keywordsEn;
}

/// ปุ่มลัดในแผง 2x2 ของ CS Orb
///
/// ระบุ [location] เพื่อเปิดหน้า หรือ [action] เพื่อทำงานอื่น (เช่น อ่านผลล่าสุด)
/// แผงแสดง 4 ปุ่มแรกตาม [order] จากทุก module ใน FeatureRegistry
@immutable
class OrbShortcut {
  const OrbShortcut({
    required this.id,
    required this.icon,
    required this.label,
    this.location,
    this.action,
    this.order = 100,
    this.featured = false,
  }) : assert(
         (location == null) != (action == null),
         'ต้องมี location หรือ action อย่างใดอย่างหนึ่ง',
       );

  final String id;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final String? location;
  final Future<void> Function(BuildContext context, WidgetRef ref)? action;

  /// น้อย = อยู่ก่อน
  final int order;

  /// true = ปุ่มเต็มแถวเหนือแผง 2x2 (ไม่นับรวมใน 4 ปุ่ม)
  final bool featured;
}

/// หนึ่งรายการในเมนูกดค้างของปุ่มกล้องบนหน้าหลัก: เปิดหน้ากล้องของ [location]
@immutable
class CameraChoice {
  const CameraChoice({
    required this.icon,
    required this.label,
    required this.location,
  });

  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final String location;
}

/// สัญญาของทุกฟีเจอร์ (ดู docs/PLAN.md หัวข้อ 2.2)
///
/// เพิ่มหน้าจอใหม่ = สร้าง `lib/features/<name>/` + คลาสที่ implement
/// FeatureModule + บรรทัดเดียวใน `lib/features/feature_list.dart`
///
/// หมายเหตุ: แทนที่จะเก็บ `titleKey` เป็นสตริง เราใช้ [title] ที่อ่านจาก
/// [AppLocalizations] โดยตรง เพื่อให้คอมไพเลอร์ตรวจว่าคีย์มีอยู่จริงใน ARB
abstract class FeatureModule {
  const FeatureModule();

  /// รหัสฟีเจอร์ เช่น `smart_analysis`
  String get id;

  /// ชื่อที่แสดงในเมนู (จาก ARB)
  String title(AppLocalizations l10n);

  /// คำอธิบายสั้นใต้ชื่อบนการ์ด (จาก ARB)
  String? subtitle(AppLocalizations l10n) => null;

  IconData get icon;

  FeatureGroup get group;

  /// เส้นทางหลักของฟีเจอร์ เช่น `/analyze` (ต้องอยู่ใน [routes])
  String get location;

  /// เส้นทางทั้งหมดของฟีเจอร์ router รวมให้อัตโนมัติ
  List<RouteBase> get routes;

  List<OrbCommand> get orbCommands => const [];

  /// ปุ่มลัดของ CS Orb ที่ module นี้เพิ่ม
  List<OrbShortcut> get orbShortcuts => const [];

  /// สิ่งที่ถ่ายดูได้ของฟีเจอร์นี้ (เมนูกดค้างของปุ่มกล้อง)
  List<CameraChoice> get cameraChoices => const [];

  /// false = ไม่แสดง CS Orb ในหน้านี้ (เช่น กล้องเต็มจอ แบบคัดกรอง)
  bool get showOrb => true;

  OfflineSupport get offlineSupport => const OfflineSupport.full();

  /// คำแนะนำการใช้งานแบบเป็นกันเอง ใช้ตอบในแชทของน้องหมึก (จาก ARB)
  String? chatGuide(AppLocalizations l10n) => null;

  /// true = มีการ์ดบน Dashboard, false = อยู่ในเมนูพับเก็บ
  bool get showOnDashboard;

  /// true = แสดงเป็นปุ่มใหญ่ด้านบน Dashboard (ควรมีเพียงตัวเดียว)
  bool get isPrimaryAction => false;

  /// false = ไม่แสดงในเมนูใดเลย (เช่น ตัว Dashboard เอง)
  bool get showInMenu => true;
}
