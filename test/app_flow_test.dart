// flow เดียวกับ integration_test/app_flow_test.dart แต่รันบนเครื่องพัฒนาด้วย flutter test
// (ฐานข้อมูลในหน่วยความจำ และภาพตัวอย่างจริงใน assets/samples)
import 'package:colorsense_ai/core/device/camera_service.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../integration_test/app_flow.dart';
import 'helpers.dart';

void main() {
  testWidgets('onboarding → วิเคราะห์ภาพตัวอย่าง → บันทึก → ดูประวัติ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = await makeContainer(
      onboarded: false,
      prefs: {'settings.metricsConsentAsked': false},
      overrides: [
        galleryPickerProvider.overrideWithValue(AssetGalleryPicker()),
        permissionServiceProvider.overrideWithValue(DeniedCameraPermission()),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await runOnboardingAnalyzeSaveHistory(tester);
  });
}
