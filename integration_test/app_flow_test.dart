// Integration test ทั้งแอปบนเครื่องจริงหรือ emulator:
//   flutter test integration_test/app_flow_test.dart -d <device>
// ใช้ฐานข้อมูลและการตั้งค่าจริงของเครื่อง (ล้างก่อนเริ่ม) และใช้ภาพตัวอย่างใน assets แทนแกลเลอรี
import 'package:colorsense_ai/app.dart';
import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/core/device/camera_service.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/core/storage/data_wipe_service.dart';
import 'package:colorsense_ai/core/storage/database_seeder.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/theme_repository.dart';
import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'app_flow.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboarding → วิเคราะห์ภาพตัวอย่าง → บันทึก → ดูประวัติ', (
    tester,
  ) async {
    final themes = await ThemeRepository.load(rootBundle);
    final settings = await SettingsStore.create();
    final classifier = await ColorClassifier.load(rootBundle);
    final ripeness = await RipenessRules.load(rootBundle);
    final database = AppDatabase.open();
    await seedDatabase(database, themes: themes, classifier: classifier);

    final c = ProviderContainer(
      overrides: [
        themeRepositoryProvider.overrideWithValue(themes),
        settingsStoreProvider.overrideWithValue(settings),
        colorClassifierProvider.overrideWithValue(classifier),
        ripenessRulesProvider.overrideWithValue(ripeness),
        appDatabaseProvider.overrideWithValue(database),
        galleryPickerProvider.overrideWithValue(AssetGalleryPicker()),
        permissionServiceProvider.overrideWithValue(DeniedCameraPermission()),
      ],
    );
    addTearDown(c.dispose);
    // เริ่มเหมือนติดตั้งใหม่: ไม่มีประวัติ และยังไม่ผ่าน onboarding
    await c.read(dataWipeServiceProvider).wipeEverything();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const ColorSenseApp()),
    );
    await runOnboardingAnalyzeSaveHistory(tester);
  });
}
