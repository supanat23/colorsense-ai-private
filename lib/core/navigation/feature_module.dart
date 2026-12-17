import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// หมวดของฟีเจอร์ ใช้จัดกลุ่มในเมนู
enum FeatureGroup { analyze, dailyLife, history, settings, learning, system }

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

  OfflineSupport get offlineSupport => const OfflineSupport.full();

  /// true = มีการ์ดบน Dashboard, false = อยู่ในเมนูพับเก็บ
  bool get showOnDashboard;

  /// true = แสดงเป็นปุ่มใหญ่ด้านบน Dashboard (ควรมีเพียงตัวเดียว)
  bool get isPrimaryAction => false;

  /// false = ไม่แสดงในเมนูใดเลย (เช่น ตัว Dashboard เอง)
  bool get showInMenu => true;
}
