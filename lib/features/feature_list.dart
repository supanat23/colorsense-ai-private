import '../core/navigation/feature_module.dart';
import 'chat/chat_module.dart';
import 'dashboard/dashboard_module.dart';
import 'dev/theme_preview_module.dart';
import 'fashion/fashion_module.dart';
import 'food/food_module.dart';
import 'game/game_module.dart';
import 'guide/guide_module.dart';
import 'history/history_module.dart';
import 'library/library_module.dart';
import 'screening/screening_module.dart';
import 'settings/about_module.dart';
import 'settings/privacy_module.dart';
import 'settings/settings_module.dart';
import 'smart_analysis/smart_analysis_module.dart';
import 'traffic/traffic_module.dart';
import 'vision_profile/vision_profile_module.dart';
import 'welcome/welcome_module.dart';

/// ที่เดียวสำหรับลงทะเบียนฟีเจอร์ทั้งหมด
///
/// เพิ่มหน้าจอใหม่: สร้าง module ใน `lib/features/<name>/` แล้วเพิ่มบรรทัดเดียวที่นี่
/// ลำดับในรายการ = ลำดับในเมนู
const List<FeatureModule> featureModules = [
  DashboardModule(), //          Screen 04
  SmartAnalysisModule(), //      Screen 05
  FoodModule(), //               Screen 06
  FashionModule(), //            Screen 07
  TrafficModule(), //            Screen 08
  HistoryModule(), //            Screen 09
  VisionProfileModule(), //      Screen 03
  ScreeningModule(), //          Screen 02
  LibraryModule(), //            ห้องสมุด: เรียนรู้สัญลักษณ์ ColorSym
  GameModule(), //               โหมดเกม: 3 มินิเกม ร้านค้า เหรียญ
  ChatModule(), //               แชทกับน้องหมึก
  GuideModule(), //              คู่มือสั้น ๆ (กดเปิดเอง)
  SettingsModule(), //           Screen 10
  PrivacyModule(), //            นโยบายข้อมูล
  AboutModule(), //              เกี่ยวกับแอป / แหล่งที่มา ColorSym
  WelcomeModule(), //            Screen 01
  ThemePreviewModule(), //       หน้าทดสอบธีม (ชั่วคราว)
];
