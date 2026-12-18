import 'dart:io';
import 'dart:typed_data';

import 'package:colorsense_ai/core/api/online_ai_client.dart';
import 'package:colorsense_ai/core/ai/ai_mode.dart';
import 'package:colorsense_ai/core/accessibility/coloradd_symbol.dart';
import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/accessibility/tts_service.dart';
import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:colorsense_ai/core/device/camera_service.dart';
import 'package:colorsense_ai/core/device/network_status.dart';
import 'package:colorsense_ai/core/device/speech_input.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/features/history/data/analysis_history_repository.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/features/smart_analysis/application/image_decoder.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/analysis_result_panel.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/photo_sample_view.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// ภาพทดสอบ 90x60 แบ่ง 3 แถบแนวตั้ง: #CC3333 | #3366CC | #33CC66
Uint8List stripesPng() {
  final image = img.Image(width: 90, height: 60);
  for (var y = 0; y < 60; y++) {
    for (var x = 0; x < 90; x++) {
      if (x < 30) {
        image.setPixelRgb(x, y, 0xCC, 0x33, 0x33);
      } else if (x < 60) {
        image.setPixelRgb(x, y, 0x33, 0x66, 0xCC);
      } else {
        image.setPixelRgb(x, y, 0x33, 0xCC, 0x66);
      }
    }
  }
  return img.encodePng(image);
}

class FakePermissions implements PermissionService {
  FakePermissions(this.status, {this.afterRequest});

  CameraPermission status;
  CameraPermission? afterRequest;
  int settingsOpened = 0;

  @override
  Future<CameraPermission> cameraStatus() async => status;

  @override
  Future<CameraPermission> requestCamera() async =>
      status = afterRequest ?? status;

  @override
  Future<bool> openSystemSettings() async {
    settingsOpened++;
    return true;
  }
}

class FakeCamera implements CameraService {
  FakeCamera({this.available = true});

  final bool available;
  bool _ready = false;
  bool _torch = false;
  bool disposed = false;

  @override
  Future<bool> initialize() async => _ready = available;

  @override
  bool get isReady => _ready;

  @override
  Widget buildPreview() => const SizedBox.expand(key: Key('fakePreview'));

  @override
  double get previewAspectRatio => 3 / 4;

  @override
  bool get torchOn => _torch;

  @override
  Future<bool> setTorch(bool on) async => _torch = on;

  @override
  Future<Uint8List> takePicture() async => stripesPng();

  @override
  Future<void> dispose() async {
    disposed = true;
    _ready = false;
  }
}

class FakeGallery implements GalleryPicker {
  FakeGallery([this.image = stripesPng]);

  final Uint8List Function() image;
  int calls = 0;

  @override
  Future<Uint8List?> pickImage() async {
    calls++;
    return image();
  }
}

class Harness {
  Harness(
    this.container,
    this.permissions,
    this.gallery,
    this.cameras,
    this.tts,
    this.db,
    this.images,
  );

  final AppDatabase db;
  final HistoryImageStore images;

  final ProviderContainer container;
  final FakePermissions permissions;
  final FakeGallery gallery;
  final List<FakeCamera> cameras;
  final FakeTts tts;
}

Future<Harness> openCapture(
  WidgetTester tester, {
  CameraPermission permission = CameraPermission.granted,
  CameraPermission? afterRequest,
  bool cameraAvailable = true,
  double fontScale = 1.0,
  String themeMode = 'light',
  String language = 'en',
  bool autoSpeak = true,
  FakeTts? tts,
  String path = '/analyze',
  Uint8List Function()? galleryImage,
  bool metrics = false,
  Map<String, Object> prefs = const {},
  List extraOverrides = const [],
  bool online = true,
}) async {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final store = await makeSettingsStore(
    initial: {
      'settings.onboardingDone': true,
      'settings.metricsConsentAsked': true,
      'settings.metricsEnabled': metrics,
      'settings.language': language,
      'settings.autoSpeak': autoSpeak,
      'settings.fontScale': fontScale,
      'settings.themeMode': themeMode,
      ...prefs,
    },
  );
  final permissions = FakePermissions(permission, afterRequest: afterRequest);
  final gallery = galleryImage == null
      ? FakeGallery()
      : FakeGallery(galleryImage);
  final cameras = <FakeCamera>[];
  final fakeTts = tts ?? FakeTts();
  final db = await makeTestDatabase();
  final images = makeTestImageStore();
  final c = ProviderContainer(
    overrides: [
      themeRepositoryProvider.overrideWithValue(loadTestThemes()),
      settingsStoreProvider.overrideWithValue(store),
      colorClassifierProvider.overrideWithValue(loadTestClassifier()),
      ripenessRulesProvider.overrideWithValue(loadTestRipeness()),
      ttsServiceProvider.overrideWithValue(fakeTts),
      appDatabaseProvider.overrideWithValue(db),
      historyImageStoreProvider.overrideWithValue(images),
      networkStatusProvider.overrideWithValue(
        FakeNetworkStatus(online: online),
      ),
      speechInputProvider.overrideWithValue(FakeSpeechInput([])),
      ...extraOverrides,
      permissionServiceProvider.overrideWithValue(permissions),
      galleryPickerProvider.overrideWithValue(gallery),
      cameraServiceFactoryProvider.overrideWithValue(() {
        final cam = FakeCamera(available: cameraAvailable);
        cameras.add(cam);
        return cam;
      }),
      imageDecoderProvider.overrideWithValue(
        (bytes) async => decodeOriented(bytes),
      ),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(buildApp(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).push(path);
  await tester.pumpAndSettle();
  return Harness(c, permissions, gallery, cameras, fakeTts, db, images);
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

String rgbText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('rgbText'))).data!;

void main() {
  group('tapToImageFraction', () {
    test('ภาพกว้างในกรอบสูง: มีขอบบนล่าง แตะขอบได้ null', () {
      const box = Size(300, 600);
      const image = Size(90, 60); // แสดงเป็น 300x200 กลางกรอบ (y 200-400)
      expect(
        tapToImageFraction(const Offset(150, 300), box, image),
        const Offset(0.5, 0.5),
      );
      expect(tapToImageFraction(const Offset(0, 200), box, image), Offset.zero);
      expect(tapToImageFraction(const Offset(150, 100), box, image), isNull);
      final f = tapToImageFraction(const Offset(75, 250), box, image)!;
      expect(f.dx, closeTo(0.25, 1e-9));
      expect(f.dy, closeTo(0.25, 1e-9));
    });
  });

  testWidgets('ได้สิทธิ์: มีภาพสด เป้าเล็ง ปุ่มถ่าย แกลเลอรี ไฟฉาย', (
    tester,
  ) async {
    final h = await openCapture(tester);
    expect(find.byKey(const Key('fakePreview')), findsOneWidget);
    expect(find.byKey(const Key('crosshair')), findsOneWidget);
    expect(find.byKey(const Key('shutterButton')), findsOneWidget);
    expect(find.byKey(const Key('galleryButton')), findsOneWidget);

    expect(find.text('Light: off'), findsOneWidget);
    await tester.tap(find.byKey(const Key('torchButton')));
    await tester.pumpAndSettle();
    expect(find.text('Light: on'), findsOneWidget);
    expect(h.cameras.single.torchOn, isTrue);
  });

  testWidgets(
    'ถ่ายภาพแล้วแสดงภาพนิ่ง วัดจุดกลางเป็นค่าเริ่มต้น แตะแล้วค่าเปลี่ยน',
    (tester) async {
      final h = await openCapture(tester);
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();

      expect(find.byType(PhotoSampleView), findsOneWidget);
      expect(
        h.cameras.single.disposed,
        isTrue,
        reason: 'ปิดกล้องเมื่อได้ภาพแล้ว',
      );
      expect(rgbText(tester), 'RGB 51, 102, 204'); // #3366CC แถบกลาง
      expect(textOf(tester, 'hexText'), 'HEX #3366CC');
      expect(textOf(tester, 'colorNameText'), 'Bright blue');
      expect(find.text('High confidence (86%)'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('colorNameLabel')),
          matching: find.byType(ColorAddSymbol),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('lowConfidenceHint')), findsNothing);

      // แตะแถบซ้าย
      final area = tester.getRect(find.byKey(const Key('photoTapArea')));
      final rect = containRect(
        area.size,
        const Size(90, 60),
      ).shift(area.topLeft);
      await tester.tapAt(
        rect.topLeft + Offset(rect.width * 0.15, rect.height * 0.5),
      );
      await tester.pumpAndSettle();
      expect(rgbText(tester), 'RGB 204, 51, 51');
      expect(textOf(tester, 'colorNameText'), 'Red');

      // แตะแถบขวา แล้วเครื่องหมายวงกลมย้ายตาม
      await tester.tapAt(
        rect.topLeft + Offset(rect.width * 0.85, rect.height * 0.3),
      );
      await tester.pumpAndSettle();
      expect(rgbText(tester), 'RGB 51, 204, 102');
      final marker = tester.getCenter(find.byKey(const Key('sampleMarker')));
      expect(marker.dx, closeTo(rect.left + rect.width * 0.85, 1));
      expect(marker.dy, closeTo(rect.top + rect.height * 0.3, 1));

      // ถ่ายใหม่ กลับไปที่กล้อง
      await tester.ensureVisible(find.byKey(const Key('retakeButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('retakeButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shutterButton')), findsOneWidget);
    },
  );

  testWidgets('เลือกภาพจากแกลเลอรีได้', (tester) async {
    final h = await openCapture(tester);
    await tester.tap(find.byKey(const Key('galleryButton')));
    await tester.pumpAndSettle();
    expect(h.gallery.calls, 1);
    expect(rgbText(tester), 'RGB 51, 102, 204');
  });

  testWidgets(
    'ยังไม่ได้สิทธิ์: อธิบายก่อนขอ ปฏิเสธถาวรแล้วมีปุ่มไปตั้งค่า ยังใช้แกลเลอรีได้',
    (tester) async {
      final h = await openCapture(
        tester,
        permission: CameraPermission.denied,
        afterRequest: CameraPermission.permanentlyDenied,
      );
      expect(find.byKey(const Key('cameraPermissionView')), findsOneWidget);
      expect(find.textContaining('uses the camera to analyze'), findsOneWidget);
      expect(h.cameras, isEmpty, reason: 'ยังไม่เปิดกล้องก่อนได้สิทธิ์');

      await tester.tap(find.byKey(const Key('allowCameraButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cameraBlockedView')), findsOneWidget);

      await tester.tap(find.byKey(const Key('openSettingsButton')));
      await tester.pumpAndSettle();
      expect(h.permissions.settingsOpened, 1);

      // ผู้ใช้เปิดสิทธิ์แล้วกดตรวจอีกครั้ง
      h.permissions.status = CameraPermission.granted;
      await tester.tap(find.byKey(const Key('retryCameraButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shutterButton')), findsOneWidget);
    },
  );

  testWidgets('ปฏิเสธสิทธิ์แล้วยังเลือกภาพจากแกลเลอรีได้', (tester) async {
    final h = await openCapture(
      tester,
      permission: CameraPermission.permanentlyDenied,
    );
    await tester.tap(find.byKey(const Key('galleryFallbackButton')));
    await tester.pumpAndSettle();
    expect(h.gallery.calls, 1);
    expect(find.byType(PhotoSampleView), findsOneWidget);
  });

  testWidgets('เครื่องไม่มีกล้อง: แจ้งและยังใช้แกลเลอรีได้', (tester) async {
    await openCapture(tester, cameraAvailable: false);
    expect(find.byKey(const Key('cameraUnavailableView')), findsOneWidget);
    expect(find.byKey(const Key('galleryFallbackButton')), findsOneWidget);
  });

  for (final mode in ['light', 'dark']) {
    testWidgets('ไม่ overflow ที่ fontScale 1.6 ($mode)', (tester) async {
      await openCapture(tester, fontScale: 1.6, themeMode: mode);
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSampleView), findsOneWidget);
      expect(tester.takeException(), isNull);
      // ธีมไม่มีผลกับค่าที่วัดได้
      expect(textOf(tester, 'hexText'), 'HEX #3366CC');
      expect(rgbText(tester), 'RGB 51, 102, 204');
      final swatch = tester.widget<Container>(
        find.byKey(const Key('measuredSwatch')),
      );
      expect(
        (swatch.decoration! as BoxDecoration).color!.toARGB32(),
        0xFF3366CC,
      );
    });

    testWidgets('หน้าขอสิทธิ์ไม่ overflow ที่ fontScale 1.6 ($mode)', (
      tester,
    ) async {
      await openCapture(
        tester,
        fontScale: 1.6,
        themeMode: mode,
        permission: CameraPermission.permanentlyDenied,
      );
      await tester.drag(
        find.byType(Scrollable).hitTestable().first,
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final lang in ['en', 'th']) {
    testWidgets('ความมั่นใจต่ำแสดง "ใกล้เคียง" พร้อมไอคอนและคำแนะนำ ($lang)', (
      tester,
    ) async {
      final store = await makeSettingsStore(
        initial: {'settings.language': lang},
      );
      final c = ProviderContainer(
        overrides: [
          themeRepositoryProvider.overrideWithValue(loadTestThemes()),
          settingsStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(c.dispose);
      final classifier = loadTestClassifier();
      final magenta = img.Image(width: 20, height: 20)
        ..clear(img.ColorRgb8(255, 0, 255));
      final result = AnalysisPipeline(classifier).analyze(magenta, 0.5, 0.5);
      expect(result.match.level, ConfidenceLevel.low);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: Consumer(
            builder: (context, ref, _) => MaterialApp(
              locale: Locale(lang),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: buildAppTheme(
                ref.watch(colorTokensProvider(Brightness.light)),
              ),
              home: Scaffold(body: AnalysisResultPanel(result: result)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final name = result.match.reference.nameFor(lang);
      expect(
        textOf(tester, 'colorNameText'),
        lang == 'th' ? 'ใกล้เคียงสี$name' : 'Close to $name',
      );
      expect(find.byKey(const Key('lowConfidenceHint')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('confidenceBadge')),
          matching: find.byIcon(Icons.warning_rounded),
        ),
        findsOneWidget,
      );
    });
  }

  group('อ่านผลออกเสียง', () {
    Future<void> shoot(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
    }

    testWidgets('อ่านอัตโนมัติหลังวิเคราะห์ และทุกครั้งที่แตะจุดใหม่', (
      tester,
    ) async {
      final h = await openCapture(tester);
      await shoot(tester);
      expect(h.tts.spoken.single.text, 'Bright blue, high confidence');
      expect(h.tts.spoken.single.lang, 'en');
      expect(h.tts.spoken.single.rate, 0.5);

      final area = tester.getRect(find.byKey(const Key('photoTapArea')));
      final rect = containRect(
        area.size,
        const Size(90, 60),
      ).shift(area.topLeft);
      await tester.tapAt(
        rect.topLeft + Offset(rect.width * 0.15, rect.height * 0.5),
      );
      await tester.pumpAndSettle();
      expect(h.tts.spoken.last.text, 'Red, high confidence');
    });

    testWidgets('ภาษาไทยอ่านว่า "สี<ชื่อ> ความมั่นใจ<ระดับ>"', (tester) async {
      final h = await openCapture(tester, language: 'th');
      await shoot(tester);
      expect(h.tts.spoken.single.text, 'สีฟ้าเข้ม ความมั่นใจสูง');
      expect(h.tts.spoken.single.lang, 'th');
    });

    testWidgets('ปิดอ่านอัตโนมัติได้ และกดอ่านอีกครั้งได้', (tester) async {
      final h = await openCapture(tester, autoSpeak: false);
      await shoot(tester);
      expect(h.tts.spoken, isEmpty);
      await tester.ensureVisible(find.byKey(const Key('speakAgainButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('speakAgainButton')));
      await tester.pumpAndSettle();
      expect(h.tts.spoken.single.text, 'Bright blue, high confidence');
    });

    testWidgets('ไม่มีเสียงภาษาไทย: แสดงวิธีติดตั้ง และปิดได้', (tester) async {
      final h = await openCapture(
        tester,
        language: 'th',
        tts: FakeTts(missingLanguages: {'th'}),
      );
      await shoot(tester);
      expect(h.tts.spoken, isEmpty);
      expect(find.byKey(const Key('thaiVoiceHelp')), findsOneWidget);
      expect(find.byKey(const Key('thaiVoiceSteps')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('thaiVoiceDismiss')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('thaiVoiceDismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('thaiVoiceHelp')), findsNothing);
    });

    testWidgets('ออกจากหน้าผลแล้วหยุดเสียง', (tester) async {
      final h = await openCapture(tester);
      await shoot(tester);
      final before = h.tts.stops;
      await tester.ensureVisible(find.byKey(const Key('retakeButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('retakeButton')));
      await tester.pumpAndSettle();
      expect(h.tts.stops, greaterThan(before));
    });

    test('ttsLocaleFor', () {
      expect(ttsLocaleFor('th'), 'th-TH');
      expect(ttsLocaleFor('en'), 'en-US');
    });
  });

  group('บันทึกผล', () {
    Future<HistoryEntry> saveFromScreen(
      WidgetTester tester,
      Harness h, {
      required bool withPhoto,
    }) async {
      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
      final sw = tester.widget<SwitchListTile>(
        find.byKey(const Key('saveImageSwitch')),
      );
      expect(sw.value, isFalse, reason: 'ค่าเริ่มต้นต้องไม่บันทึกภาพ');
      if (withPhoto) {
        await tester.ensureVisible(find.byKey(const Key('saveImageSwitch')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('saveImageSwitch')));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.byKey(const Key('saveButton')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('saveButton')));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsWidgets);
      final entries = await tester.runAsync(
        () => AnalysisHistoryRepository(h.db, h.images).search(),
      );
      expect(entries, hasLength(1));
      return entries!.single;
    }

    testWidgets('กดบันทึกโดยไม่บันทึกภาพ: ไม่มีไฟล์ภาพ', (tester) async {
      final h = await openCapture(tester);
      final e = await saveFromScreen(tester, h, withPhoto: false);
      expect(e.imagePath, isNull);
      expect(e.color!.hex, '#3366CC');
      expect(e.summaryEn, 'Bright blue');
    });

    testWidgets('เปิด "บันทึกภาพด้วย": ไฟล์ภาพเป็นไบต์เดิมทุกไบต์', (
      tester,
    ) async {
      final h = await openCapture(tester);
      final e = await saveFromScreen(tester, h, withPhoto: true);
      expect(e.imagePath, isNotNull);
      final bytes = await tester.runAsync(
        () => File(e.imagePath!).readAsBytes(),
      );
      expect(bytes, stripesPng());
    });
  });

  group('จับคู่สีเสื้อผ้า (Screen 07)', () {
    testWidgets(
      'สีเด่นกลางภาพ + ชุดสี 4 ชุดที่มี ColorADD + บันทึกลง fashion_analysis',
      (tester) async {
        final h = await openCapture(tester, path: '/fashion', language: 'th');
        await tester.tap(find.byKey(const Key('galleryButton')));
        await tester.pumpAndSettle();

        // กรอบกลางของภาพแถบสีส่วนใหญ่เป็นแถบน้ำเงิน
        expect(find.byKey(const Key('dominantBox')), findsOneWidget);
        final garment = tester.widget<ColorNameLabel>(
          find.byKey(const Key('garmentLabel')),
        );
        expect(garment.reference.family, 'blue');
        expect(find.text('ชุดสีที่เข้ากัน'), findsOneWidget);
        for (final rule in [
          'neutral',
          'complementary',
          'analogous',
          'monochromatic',
        ]) {
          await tester.dragUntilVisible(
            find.byKey(Key('suggestion_$rule')),
            find.byKey(const Key('fashionResultList')),
            const Offset(0, -200),
          );
          final card = find.byKey(Key('suggestion_$rule'));
          final labels = find.descendant(
            of: card,
            matching: find.byType(ColorNameLabel),
          );
          expect(labels, findsWidgets, reason: rule);
          expect(
            find.descendant(of: card, matching: find.byType(ColorAddSymbol)),
            findsNWidgets(tester.widgetList(labels).length),
            reason: 'ทุกชื่อสีมี ColorADD ($rule)',
          );
        }

        await tester.dragUntilVisible(
          find.byKey(const Key('saveButton')),
          find.byKey(const Key('fashionResultList')),
          const Offset(0, -200),
        );
        await tester.ensureVisible(find.byKey(const Key('saveButton')));
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await tester.tap(find.byKey(const Key('saveButton')));
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await tester.pumpAndSettle();
        expect(find.text('บันทึกแล้ว'), findsWidgets);
        final rows = await tester.runAsync(
          () => h.db.select(h.db.fashionAnalysis).get(),
        );
        expect(rows, hasLength(1));
        expect(
          rows!.single.harmonyRule,
          'neutral,complementary,analogous,monochromatic',
        );
        expect(rows.single.mainName, garment.reference.id);
        final history = await tester.runAsync(
          () => h.db.select(h.db.analysisHistory).get(),
        );
        expect(history!.single.feature, 'fashion');
        await tester.pumpAndSettle();
      },
    );

    testWidgets('แตะจุดบนภาพแล้วใช้สีจุดนั้น และกลับไปใช้สีเด่นได้', (
      tester,
    ) async {
      await openCapture(tester, path: '/fashion');
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      final area = find.byKey(const Key('fashionTapArea'));
      final rect = tester.getRect(area);
      // ภาพ 90x60 แสดงเต็มความกว้าง: แตะแถบซ้าย (แดง)
      await tester.tapAt(Offset(rect.left + rect.width * 0.1, rect.center.dy));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('fashionMarker')), findsOneWidget);
      expect(
        tester
            .widget<ColorNameLabel>(find.byKey(const Key('garmentLabel')))
            .reference
            .family,
        'red',
      );
      expect(
        find.text('Using the color at the spot you tapped'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('useDominantButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dominantBox')), findsOneWidget);
      expect(
        tester
            .widget<ColorNameLabel>(find.byKey(const Key('garmentLabel')))
            .reference
            .family,
        'blue',
      );
    });
  });

  group('ผู้ช่วยจราจร (Screen 08)', () {
    testWidgets('หน้ากล้องมีแบนเนอร์เตือนถาวรและกรอบเล็งเล็ก', (tester) async {
      await openCapture(tester, path: '/traffic', language: 'th');
      expect(find.byKey(const Key('trafficSafetyBanner')), findsOneWidget);
      expect(
        find.text(
          'ใช้ประกอบการตัดสินใจเท่านั้น ต้องสังเกตสภาพแวดล้อมและสัญญาณจริงทุกครั้ง',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('trafficAimBox')), findsOneWidget);
      expect(find.byKey(const Key('crosshair')), findsNothing);
      final box = tester.getSize(find.byKey(const Key('trafficAimBox')));
      expect(box.width, lessThan(100));
    });

    testWidgets(
      'ไม่ชัด = ไม่แน่ใจ, เล็งที่ไฟแดง = หยุด + แปดเหลี่ยม + ตำแหน่ง + เสียง, บันทึก',
      (tester) async {
        final h = await openCapture(tester, path: '/traffic');
        await tester.tap(find.byKey(const Key('galleryButton')));
        await tester.pumpAndSettle();
        // กลางภาพแถบสีเป็นสีน้ำเงิน ไม่ใช่สีไฟจราจร
        expect(find.byKey(const Key('trafficSafetyBanner')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('trafficAction'))).data,
          'NOT SURE',
        );
        expect(find.byKey(const Key('signalShape_unknown')), findsOneWidget);
        expect(find.byKey(const Key('trafficUnknownHelp')), findsOneWidget);
        expect(h.tts.spoken.last.text, contains("Don't rely on this result"));

        final rect = tester.getRect(find.byKey(const Key('trafficTapArea')));
        await tester.tapAt(
          Offset(rect.left + rect.width * 0.15, rect.center.dy),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.byKey(const Key('trafficAction'))).data,
          'STOP',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('trafficLight'))).data,
          'Red light',
        );
        expect(find.byKey(const Key('signalShape_red')), findsOneWidget);
        expect(find.byKey(const Key('lamp_red_on')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('signalResult')),
            matching: find.byType(ColorAddSymbol),
          ),
          findsOneWidget,
        );
        expect(
          h.tts.spoken.last.text,
          'Red light. STOP. Always check the real signal too.',
        );
        expect(find.byKey(const Key('trafficSafetyBanner')), findsOneWidget);

        await tester.dragUntilVisible(
          find.byKey(const Key('saveButton')),
          find.byKey(const Key('trafficResultList')),
          const Offset(0, -150),
        );
        await tester.ensureVisible(find.byKey(const Key('saveButton')));
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await tester.tap(find.byKey(const Key('saveButton')));
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await tester.pumpAndSettle();
        final rows = await tester.runAsync(
          () => h.db.select(h.db.trafficAnalysis).get(),
        );
        expect(rows!.single.signal, 'red');
        expect(rows.single.source, 'offline');
        final history = await tester.runAsync(
          () => h.db.select(h.db.analysisHistory).get(),
        );
        expect(history!.single.feature, 'traffic');
        expect(history.single.summaryTh, 'ไฟแดง: หยุด');
        expect(history.single.summaryEn, 'Red light: STOP');
      },
    );

    testWidgets('โหมดขอบทางเท้า: แสดงความหมายพร้อมข้อความอ้างอิง', (
      tester,
    ) async {
      final h = await openCapture(tester, path: '/traffic');
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('trafficModeCurb')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('curbResult')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('curbTitle'))).data,
        'Not sure',
      );
      await tester.dragUntilVisible(
        find.byKey(const Key('curbReference')),
        find.byKey(const Key('trafficResultList')),
        const Offset(0, -100),
      );
      expect(find.byKey(const Key('curbReference')), findsOneWidget);
      expect(h.tts.spoken.last.text, contains('Thai traffic rules'));
    });
  });

  group('ความสุกของอาหาร (Screen 06)', () {
    Uint8List Function() skin(List<(List<int>, double)> parts) =>
        () => img.encodePng(skinImage(parts));

    const green = [120, 170, 60];
    const yellow = [235, 205, 50];
    const dark = [70, 45, 25];
    const grey = [128, 128, 128];
    const pink = [222, 150, 150];

    Future<void> pickPhoto(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
    }

    String stage(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('ripenessStage'))).data!;

    testWidgets('เลือกชนิดก่อน: 5 ชนิด และหน้ากล้องมีคำเตือนและกรอบเล็ง', (
      tester,
    ) async {
      await openCapture(tester, path: '/food', language: 'th');
      expect(
        find.text(
          'ผลจากภาพไม่สามารถยืนยันความปลอดภัยของอาหารได้ หากสงสัยไม่ควรรับประทาน',
        ),
        findsOneWidget,
      );
      for (final id in ['mango', 'banana', 'papaya', 'avocado', 'pork']) {
        expect(find.byKey(Key('foodType_$id')), findsOneWidget);
      }
      expect(find.text('กล้วย'), findsOneWidget);
      await tester.tap(find.byKey(const Key('foodType_banana')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('foodDisclaimer')), findsOneWidget);
      expect(find.byKey(const Key('foodAimBox')), findsOneWidget);
      expect(find.textContaining('กล้วย'), findsWidgets);
    });

    testWidgets('กล้วยเขียว เหลือง มีจุดดำ ได้ระดับต่างกัน + บันทึก', (
      tester,
    ) async {
      var h = await openCapture(
        tester,
        path: '/food/banana',
        galleryImage: skin([(green, 1)]),
      );
      await pickPhoto(tester);
      expect(stage(tester), 'Unripe');
      expect(find.byKey(const Key('stage_unripe_on')), findsOneWidget);

      h = await openCapture(
        tester,
        path: '/food/banana',
        galleryImage: skin([(yellow, 1)]),
      );
      await pickPhoto(tester);
      expect(stage(tester), 'Ripe');
      expect(find.byKey(const Key('share_yellow')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('share_yellow'))).data,
        '100%',
      );
      expect(find.byKey(const Key('ripenessRule')), findsOneWidget);
      expect(h.tts.spoken.last.text, startsWith('Banana: Ripe.'));
      expect(h.tts.spoken.last.text, contains('cannot confirm'));

      await tester.dragUntilVisible(
        find.byKey(const Key('saveButton')),
        find.byKey(const Key('foodResultList')),
        const Offset(0, -150),
      );
      await tester.ensureVisible(find.byKey(const Key('saveButton')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('saveButton')));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      final rows = await tester.runAsync(
        () => h.db.select(h.db.foodAnalysis).get(),
      );
      expect(rows!.single.foodType, 'banana');
      expect(rows.single.stage, 'ripe');
      expect(rows.single.explanation, contains('"yellow":1.0'));
      final history = await tester.runAsync(
        () => h.db.select(h.db.analysisHistory).get(),
      );
      expect(history!.single.feature, 'food');
      expect(history.single.summaryTh, 'กล้วย: สุก');

      await openCapture(
        tester,
        path: '/food/banana',
        galleryImage: skin([(yellow, 0.6), (dark, 0.4)]),
      );
      await pickPhoto(tester);
      expect(stage(tester), 'Overripe');
    });

    testWidgets('เนื้อหมู: สีที่วัดได้ (ColorADD) + รายการตรวจเอง + บันทึก', (
      tester,
    ) async {
      final h = await openCapture(
        tester,
        path: '/food/pork',
        galleryImage: skin([(pink, 1)]),
      );
      await pickPhoto(tester);
      expect(find.byKey(const Key('meatResult')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('meatColorLabel')),
          matching: find.byType(ColorAddSymbol),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('ripenessStage')), findsNothing);
      await tester.dragUntilVisible(
        find.byKey(const Key('meatOnlineLater')),
        find.byKey(const Key('foodResultList')),
        const Offset(0, -150),
      );
      for (final t in [
        'Smell:',
        'Texture:',
        'Expiry date:',
        'Storage:',
        'Color:',
      ]) {
        expect(find.textContaining(t), findsOneWidget, reason: t);
      }
      expect(h.tts.spoken.last.text, contains('check the smell'));
      expect(h.tts.spoken.last.text, contains('cannot confirm'));

      await tester.dragUntilVisible(
        find.byKey(const Key('saveButton')),
        find.byKey(const Key('foodResultList')),
        const Offset(0, -150),
      );
      await tester.ensureVisible(find.byKey(const Key('saveButton')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('saveButton')));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      final rows = await tester.runAsync(
        () => h.db.select(h.db.foodAnalysis).get(),
      );
      expect(rows!.single.stage, 'color_only');
    });

    testWidgets('ผลทุกแบบ (ทุกชนิด ทุกระดับ และไม่แน่ใจ) มีข้อความเตือน', (
      tester,
    ) async {
      const samples = {
        'green': [(green, 1.0)],
        'yellow': [(yellow, 1.0)],
        'spotted': [(yellow, 0.6), (dark, 0.4)],
        'mixed': [(yellow, 0.7), (green, 0.3)],
        'dark': [
          ([40, 30, 40], 1.0),
        ],
        'grey': [(grey, 1.0)],
      };
      final seen = <String>{};
      for (final food in loadTestRipeness().foods) {
        for (final sample in samples.entries) {
          await openCapture(
            tester,
            path: '/food/${food.id}',
            galleryImage: skin(sample.value),
          );
          await pickPhoto(tester);
          final reason = '${food.id} ${sample.key}';
          expect(
            find.byKey(const Key('foodDisclaimer')),
            findsOneWidget,
            reason: reason,
          );
          expect(
            find.text(
              'Results from a photo cannot confirm that food is safe. If in doubt, do not eat it.',
            ),
            findsOneWidget,
            reason: reason,
          );
          if (food.kind == FoodKind.fruit) seen.add(stage(tester));
        }
      }
      expect(
        seen,
        containsAll(['Unripe', 'Ripening', 'Ripe', 'Overripe', 'Not sure']),
      );
    });
  });

  group('สถิติการวิเคราะห์ (Phase 15)', () {
    Future<List<AiProcessingLog>> logs(WidgetTester tester, Harness h) async =>
        (await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return h.db.select(h.db.aiProcessingLogs).get();
        }))!;

    testWidgets(
      'เปิดสถิติ: ทุกครั้งที่วิเคราะห์ได้ 1 แถว (ฟีเจอร์ โหมด เวลา สำเร็จ)',
      (tester) async {
        final h = await openCapture(tester, metrics: true);
        await tester.tap(find.byKey(const Key('galleryButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('photoTapArea')));
        await tester.pumpAndSettle();
        final rows = await logs(tester, h);
        expect(rows, hasLength(2));
        for (final r in rows) {
          expect(
            (r.feature, r.mode, r.success),
            ('smart_analysis', 'offline', 1),
          );
          expect(r.durationMs, greaterThanOrEqualTo(0));
          expect(r.historyId, isNull);
        }
      },
    );

    testWidgets('ปิดสถิติ: วิเคราะห์แล้วไม่มีแถวใหม่', (tester) async {
      final h = await openCapture(tester, path: '/traffic');
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      expect(await logs(tester, h), isEmpty);
      final events = await tester.runAsync(
        () => h.db.select(h.db.usageEvents).get(),
      );
      expect(events, isEmpty);
    });
  });

  group('Online AI + offline fallback (Phase 16)', () {
    /// เปิดภาพจากคลัง แล้วปล่อยเวลาให้ส่วนออนไลน์ทำงาน (ไม่ใช้ pumpAndSettle เพราะมีตัวหมุนรอ)
    Future<void> openPhoto(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('galleryButton')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> settleDb(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
    }

    Future<Harness> openOnline(
      WidgetTester tester,
      FakeOnlineAiClient client, {
      String mode = 'online',
      bool consent = true,
      bool online = true,
      String path = '/analyze',
    }) => openCapture(
      tester,
      path: path,
      metrics: true,
      online: online,
      prefs: {'settings.aiMode': mode, 'settings.onlineImageConsent': consent},
      extraOverrides: [
        onlineAiClientProvider.overrideWithValue(client),
        onlineAiConfigProvider.overrideWithValue(testOnlineConfig),
      ],
    );

    testWidgets(
      'mock client ค้างจนหมดเวลา: ได้ผลออฟไลน์ ป้าย "ผลออฟไลน์" และ error_code',
      (tester) async {
        final client = FakeOnlineAiClient.hang();
        final h = await openOnline(tester, client);
        await openPhoto(tester);
        final hexBefore = textOf(tester, 'hexText');
        expect(find.byKey(const Key('onlineLoading')), findsOneWidget);
        expect(client.calls.single.feature, 'color');

        await tester.pump(onlineAiTimeout + const Duration(milliseconds: 100));
        await tester.pump();
        expect(find.byKey(const Key('onlineLoading')), findsNothing);
        expect(find.byKey(const Key('offlineResult')), findsOneWidget);
        expect(find.text('Offline result'), findsOneWidget);
        expect(
          find.text(
            "The AI didn't answer in time, so the on-device result is used.",
          ),
          findsOneWidget,
        );
        expect(
          textOf(tester, 'hexText'),
          hexBefore,
          reason: 'ค่าสีจากในเครื่อง',
        );

        await settleDb(tester);
        final logs = await tester.runAsync(
          () => h.db.select(h.db.aiProcessingLogs).get(),
        );
        final online = logs!.where((l) => l.mode == 'online').single;
        expect(
          (online.feature, online.success, online.errorCode),
          ('smart_analysis', 0, 'timeout'),
        );
        expect(logs.where((l) => l.mode == 'offline'), isNotEmpty);
      },
    );

    testWidgets(
      'สำเร็จ: ป้าย "ผลออนไลน์" ชนิดวัตถุและคำอธิบาย ค่าสียังมาจากในเครื่อง',
      (tester) async {
        final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
        await openOnline(tester, client);
        await openPhoto(tester);
        expect(find.byKey(const Key('onlineResult')), findsOneWidget);
        expect(find.text('Online result'), findsOneWidget);
        expect(find.text('T-shirt'), findsOneWidget);
        expect(find.text('AI confidence 82%'), findsOneWidget);
        expect(find.text('A plain T-shirt.'), findsOneWidget);
        // AI บอกว่าแดง #FF0000 แต่ค่าที่แสดงต้องเป็นค่าที่วัดได้จากภาพ
        expect(textOf(tester, 'hexText'), isNot('#FF0000'));
        expect(client.calls.single.language, 'en');
      },
    );

    testWidgets('ภาพที่ส่งถูกย่อ ด้านยาวไม่เกิน 768px', (tester) async {
      final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
      await openOnline(tester, client);
      await openPhoto(tester);
      expect(client.calls, hasLength(1));
      final big = img.Image(width: 2000, height: 1000);
      final jpeg = img.decodeJpg(prepareOnlineJpeg(big))!;
      expect((jpeg.width, jpeg.height), (768, 384));
      expect((big.width, big.height), (2000, 1000), reason: 'ไม่แก้ภาพต้นฉบับ');
    });

    for (final error in [
      OnlineAiError.noNetwork,
      OnlineAiError.serverError,
      OnlineAiError.invalidJson,
    ]) {
      testWidgets('${error.code}: ใช้ผลออฟไลน์และบันทึก error_code', (
        tester,
      ) async {
        final h = await openOnline(tester, FakeOnlineAiClient.fail(error));
        await openPhoto(tester);
        expect(find.byKey(const Key('offlineResult')), findsOneWidget);
        expect(find.byKey(const Key('hexText')), findsOneWidget);
        await settleDb(tester);
        final logs = await tester.runAsync(
          () => h.db.select(h.db.aiProcessingLogs).get(),
        );
        expect(
          logs!.where((l) => l.mode == 'online').single.errorCode,
          error.code,
        );
      });
    }

    testWidgets('ครั้งแรกถามความยินยอม: ไม่อนุญาต = ไม่ส่งภาพ กลับไปออฟไลน์', (
      tester,
    ) async {
      final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
      final h = await openOnline(tester, client, consent: false);
      await openPhoto(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('onlineConsentPage')), findsOneWidget);
      expect(find.textContaining('proxy.example.test'), findsOneWidget);
      expect(find.text('Photos are not kept on the server'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('onlineConsentDeny')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onlineConsentDeny')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('onlineConsentPage')), findsNothing);
      expect(client.calls, isEmpty);
      final s = h.container.read(settingsProvider);
      expect((s.aiMode, s.onlineImageConsent), (AiMode.offline, false));
      expect(
        find.text('Photo not sent. Using the on-device result.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('hexText')), findsOneWidget);
    });

    testWidgets('ครั้งแรกถามความยินยอม: อนุญาต = ส่งภาพและไม่ถามซ้ำ', (
      tester,
    ) async {
      final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
      final h = await openOnline(tester, client, consent: false);
      await openPhoto(tester);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('onlineConsentAllow')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onlineConsentAllow')));
      await tester.pumpAndSettle();
      expect(client.calls, hasLength(1));
      expect(h.container.read(settingsProvider).onlineImageConsent, isTrue);
      expect(find.byKey(const Key('onlineResult')), findsOneWidget);
    });

    testWidgets('โหมดอัตโนมัติ + ไม่มีเน็ต: ไม่เรียก server ใช้ผลออฟไลน์', (
      tester,
    ) async {
      final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
      await openOnline(tester, client, mode: 'auto', online: false);
      await openPhoto(tester);
      expect(client.calls, isEmpty);
      expect(
        find.text('No internet, so the on-device result is used.'),
        findsOneWidget,
      );
    });

    testWidgets('โหมดออฟไลน์: ไม่เรียก server และไม่มีป้ายเพิ่ม', (
      tester,
    ) async {
      final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
      await openOnline(tester, client, mode: 'offline');
      await openPhoto(tester);
      expect(client.calls, isEmpty);
      expect(find.byKey(const Key('offlineResult')), findsNothing);
      expect(find.byKey(const Key('onlineResult')), findsNothing);
    });

    testWidgets('อาหาร (ออฟไลน์ได้บางส่วน): แสดงข้อจำกัดตาม OfflineSupport', (
      tester,
    ) async {
      final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
      await openOnline(tester, client, mode: 'offline', path: '/food/pork');
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('offlineLimitation')),
        find.byType(Scrollable).first,
        const Offset(0, -150),
      );
      expect(
        find.text(
          'AI assessment of pork needs the internet. Fruit works offline.',
        ),
        findsOneWidget,
      );
      expect(client.calls, isEmpty);
    });
  });
}

/// ผิวสังเคราะห์: แถบแนวตั้งซ้ำตามสัดส่วน [parts] (สัดส่วนในทุกกรอบเท่ากัน)
img.Image skinImage(List<(List<int>, double)> parts, {int size = 120}) {
  final image = img.Image(width: size, height: size);
  for (final p in image) {
    final pos = (p.x % 20) / 20;
    var acc = 0.0;
    for (final (c, f) in parts) {
      acc += f;
      if (pos < acc - 1e-9 || identical(parts.last.$1, c)) {
        p.setRgb(c[0], c[1], c[2]);
        break;
      }
    }
  }
  return image;
}
