// ขั้นตอนของ flow หลักทั้งแอป ใช้ร่วมกันระหว่าง
// - integration_test/app_flow_test.dart (รันบนเครื่องจริง/emulator)
// - test/app_flow_test.dart (รันบนเครื่องพัฒนาด้วย flutter test)
//
// onboarding → วิเคราะห์สีจากภาพตัวอย่างใน assets → บันทึก → ดูประวัติ
import 'dart:typed_data';

import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/device/camera_service.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const sampleAsset = 'assets/samples/red_paper.png';

/// แกลเลอรีที่คืนภาพตัวอย่างจาก assets แทนการเปิดแอปรูปภาพของเครื่อง
class AssetGalleryPicker implements GalleryPicker {
  AssetGalleryPicker([this.asset = sampleAsset]);

  final String asset;

  @override
  Future<Uint8List?> pickImage() async {
    final data = await rootBundle.load(asset);
    return data.buffer.asUint8List();
  }
}

/// ไม่ใช้กล้องจริง (flow นี้ใช้ภาพจากแกลเลอรี): จำลองว่าปฏิเสธสิทธิ์ถาวร
/// หน้ากล้องจึงแสดงปุ่มเลือกภาพจากแกลเลอรีแทน และไม่มีหน้าต่างขอสิทธิ์ของระบบ
class DeniedCameraPermission implements PermissionService {
  @override
  Future<CameraPermission> cameraStatus() async =>
      CameraPermission.permanentlyDenied;

  @override
  Future<CameraPermission> requestCamera() async =>
      CameraPermission.permanentlyDenied;

  @override
  Future<bool> openSystemSettings() async => false;
}

/// pump ทีละช่วงจนเจอ [finder] (ใช้แทน pumpAndSettle ที่ค้างได้เมื่อมี animation วนซ้ำ)
Future<void> pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  for (var i = 0; ; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
    if (DateTime.now().isAfter(end) && i > 50) {
      fail('ไม่พบ $finder ภายใน $timeout');
    }
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  // รายการแบบ lazy ยังไม่สร้างแถวล่าง: เลื่อนหน้าบนสุดลงจนเจอ
  for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
    final scrollables = find.byType(Scrollable).hitTestable();
    if (scrollables.evaluate().isNotEmpty) {
      await tester.drag(scrollables.first, const Offset(0, -200));
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await pumpUntil(tester, f);
  await tester.ensureVisible(f.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(f.first);
  await tester.pump(const Duration(milliseconds: 400));
}

/// รัน flow ทั้งหมดหลังแอปเปิดที่หน้า Welcome (ยังไม่ผ่าน onboarding)
Future<void> runOnboardingAnalyzeSaveHistory(WidgetTester tester) async {
  // 1) onboarding: ภาษาอังกฤษ → ข้ามแบบคัดกรอง → เลือกโปรไฟล์ → เสร็จ
  await tapKey(tester, 'languageEnglishButton');
  await tapKey(tester, 'welcomeNextButton');
  await tapKey(tester, 'skipScreeningButton');
  await tapKey(tester, 'profileCard_normal');
  await tapKey(tester, 'finishOnboardingButton');

  // ครั้งแรกที่ถึง Dashboard แอปถามความยินยอมเก็บสถิติ: ไม่อนุญาต
  await pumpUntil(tester, find.byKey(const Key('primaryActionButton')));
  if (find.byKey(const Key('metricsConsentDialog')).evaluate().isNotEmpty) {
    await tapKey(tester, 'metricsConsentDeny');
  }

  // 2) วิเคราะห์สีจากภาพตัวอย่าง (กระดาษสีแดง)
  await tapKey(tester, 'primaryActionButton');
  await tapKey(tester, 'galleryFallbackButton');
  await pumpUntil(tester, find.byKey(const Key('hexText')));
  final label = tester.widget<ColorNameLabel>(
    find.byKey(const Key('colorNameLabel')),
  );
  expect(label.reference.family, 'red');
  final hex = tester.widget<Text>(find.byKey(const Key('hexText'))).data!;
  expect(hex, matches(RegExp(r'^HEX #[0-9A-F]{6}$')));

  // 3) บันทึก (ไม่บันทึกภาพ ค่าเริ่มต้น)
  final save = find.byKey(const Key('saveButton'));
  await tester.dragUntilVisible(
    save,
    find.byType(Scrollable).hitTestable().first,
    const Offset(0, -200),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(save);
  await pumpUntil(tester, find.text('Saved'));

  // 4) กลับหน้าหลักแล้วเปิดประวัติ: รายการล่าสุดเป็นสีแดงที่เพิ่งบันทึก
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.maybePop();
  await pumpUntil(tester, find.byKey(const Key('homeTab_mine')));
  await tapKey(tester, 'homeTab_mine');
  await tapKey(tester, 'dashboardCard_history');
  final items = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('historyItem_'),
  );
  await pumpUntil(tester, items);
  expect(items, findsOneWidget);
  final itemLabel = tester.widget<ColorNameLabel>(
    find.descendant(of: items.first, matching: find.byType(ColorNameLabel)),
  );
  expect(itemLabel.reference.family, 'red');
  expect(
    find.descendant(
      of: items.first,
      matching: find.textContaining(hex.substring(4)),
    ),
    findsWidgets,
  );
}
