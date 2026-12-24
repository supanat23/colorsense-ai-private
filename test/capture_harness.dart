// ตัวช่วยเปิดหน้ากล้อง/ผลวิเคราะห์ด้วยของปลอม (ใช้ร่วมกันหลายไฟล์ test)
import 'dart:typed_data';

import 'package:colorsense_ai/features/food/application/ripeness_rules.dart';
import 'package:colorsense_ai/core/accessibility/tts_service.dart';
import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:colorsense_ai/core/device/camera_service.dart';
import 'package:colorsense_ai/core/device/network_status.dart';
import 'package:colorsense_ai/core/device/speech_input.dart';
import 'package:colorsense_ai/core/storage/app_database.dart';
import 'package:colorsense_ai/features/history/data/history_image_store.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/features/smart_analysis/application/image_decoder.dart';
import 'package:colorsense_ai/features/smart_analysis/application/live_color_controller.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_frame_worker.dart';
import 'package:colorsense_ai/core/ai/offline/tm_image_input.dart';
import 'package:colorsense_ai/features/food/application/mango_ripeness_model.dart';
import 'package:colorsense_ai/features/food/application/banana_ripeness_model.dart';
import 'package:colorsense_ai/features/food/application/meat_freshness_model.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_light_model.dart';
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
  FakeCamera({
    this.available = true,
    this.liveSupported = true,
    this.liveStartThrows = false,
  });

  final bool available;

  /// จำลองว่ากล้องส่งเฟรมภาพสดได้หรือไม่
  final bool liveSupported;

  /// จำลองว่า startImageStream ล้มเหลว
  final bool liveStartThrows;
  void Function(LiveFrame frame)? _onFrame;
  int liveStarts = 0;
  int liveStops = 0;

  /// สตรีมเฟรมอยู่ตอนถ่ายภาพหรือไม่ (ต้องเป็น false เสมอ)
  final List<bool> streamingAtShutter = [];

  bool get streaming => _onFrame != null;

  /// ส่งเฟรมเข้าไปเหมือนกล้องจริง (ไม่ทำอะไรถ้าไม่ได้สตรีมอยู่)
  void emit(LiveFrame frame) => _onFrame?.call(frame);

  @override
  bool get supportsLiveFrames => liveSupported && _ready;

  @override
  Future<void> startLiveFrames(void Function(LiveFrame frame) onFrame) async {
    liveStarts++;
    if (liveStartThrows) throw StateError('stream unsupported');
    _onFrame = onFrame;
  }

  @override
  Future<void> stopLiveFrames() async {
    if (_onFrame != null) liveStops++;
    _onFrame = null;
  }

  bool _ready = false;
  bool _torch = false;
  bool disposed = false;
  double _zoom = 1;
  final List<double> zoomCalls = [];

  @override
  double get minZoom => 1;

  @override
  double get maxZoom => 4;

  @override
  double get zoom => _zoom;

  @override
  Future<double> setZoom(double level) async {
    zoomCalls.add(level);
    return _zoom = level.clamp(minZoom, maxZoom);
  }

  @override
  Future<bool> initialize() async => _ready = available;

  @override
  bool get isReady => _ready;

  @override
  Widget buildPreview() => const SizedBox.expand(key: Key('fakePreview'));

  @override
  double get previewAspectRatio => aspect.value;

  /// สัดส่วนภาพสด (เปลี่ยนเพื่อจำลองการหมุนเครื่อง)
  final ValueNotifier<double> aspect = ValueNotifier(3 / 4);

  @override
  Listenable get previewChanges => aspect;

  @override
  bool get torchOn => _torch;

  @override
  Future<bool> setTorch(bool on) async => _torch = on;

  @override
  Future<Uint8List> takePicture() async {
    streamingAtShutter.add(streaming);
    return stripesPng();
  }

  @override
  Future<void> dispose() async {
    _onFrame = null;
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
  bool liveSupported = true,
  bool liveStartThrows = false,
  bool liveColor = true,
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
  TrafficLightModel? trafficModel,
  TmClassifier? mangoModel,
  TmClassifier? bananaModel,
  TmClassifier? beefModel,
  TmClassifier? chickenPorkModel,
  FakePermissions? fakePermissions,
  FakeGallery? fakeGallery,
  FakeCamera Function()? newCamera,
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
      'settings.liveColor': liveColor,
      ...prefs,
    },
  );
  final permissions =
      fakePermissions ??
      FakePermissions(permission, afterRequest: afterRequest);
  final gallery =
      fakeGallery ??
      (galleryImage == null ? FakeGallery() : FakeGallery(galleryImage));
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
      // ค่าเริ่มต้น: ไม่มีโมเดล (เหมือนเครื่องที่โหลดโมเดลไม่ได้)
      trafficLightModelProvider.overrideWith((ref) async => trafficModel),
      // โมเดลมะม่วง: ค่าเริ่มต้นไม่มี (การ์ดบอกว่าใช้ไม่ได้)
      mangoRipenessModelProvider.overrideWith((ref) async => mangoModel),
      // โมเดลกล้วย: ค่าเริ่มต้นไม่มี (หน้าผลกล้วยใช้กฎสีแทน)
      bananaRipenessModelProvider.overrideWith((ref) async => bananaModel),
      // โมเดลเนื้อสัตว์: ค่าเริ่มต้นไม่มี (การ์ดบอกว่าใช้ไม่ได้)
      beefFreshnessModelProvider.overrideWith((ref) async => beefModel),
      chickenPorkFreshnessModelProvider.overrideWith(
        (ref) async => chickenPorkModel,
      ),
      // ล็อกสดในเทสต์หน้าจอ: วิเคราะห์บน isolate เดียวกัน (ผลพร้อมทันที ทดสอบได้ทีละเฟรม)
      trafficFrameAnalyzerFactoryProvider.overrideWithValue(
        () async => trafficModel == null
            ? null
            : InlineTrafficFrameAnalyzer(trafficModel),
      ),
      ...extraOverrides,
      // เทสต์ส่งเฟรมเองทีละเฟรม: ไม่จำกัดอัตราเฟรม
      liveColorConfigProvider.overrideWithValue(
        const LiveColorConfig(minFrameInterval: Duration.zero),
      ),
      permissionServiceProvider.overrideWithValue(permissions),
      galleryPickerProvider.overrideWithValue(gallery),
      cameraServiceFactoryProvider.overrideWithValue(() {
        final cam =
            newCamera?.call() ??
            FakeCamera(
              available: cameraAvailable,
              liveSupported: liveSupported,
              liveStartThrows: liveStartThrows,
            );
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

/// โมเดลไฟจราจรปลอม คืนความน่าจะเป็นที่กำหนด (ตามลำดับ เขียว แดง เหลือง ไม่พบไฟ)
class FakeTrafficModel implements TrafficLightModel {
  FakeTrafficModel(this.probabilities);

  List<double> probabilities;
  int calls = 0;
  int? lastInputLength;

  @override
  List<double> predict(Float32List input) {
    calls++;
    lastInputLength = input.length;
    return probabilities;
  }

  @override
  void close() {}
}

/// โมเดลมะม่วงปลอม คืนความน่าจะเป็นที่กำหนด
/// (ตามลำดับ ยังไม่สุก เกือบสุก สุกกำลังดี สุกเกินไป เน่าแล้ว ไม่พบมะม่วง)
class FakeMangoModel implements TmClassifier {
  FakeMangoModel(this.probabilities);

  List<double> probabilities;
  int calls = 0;
  int? lastInputLength;

  @override
  List<double> predict(Float32List input) {
    calls++;
    lastInputLength = input.length;
    return probabilities;
  }

  @override
  void close() {}
}

/// เปิดสไลเดอร์ซูมละเอียด (ซ่อนไว้หลังปุ่มระดับซูม)
Future<void> openZoomSlider(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('zoomSliderToggle')));
  await tester.pumpAndSettle();
}

/// เปิดตัวเลือกขนาดกรอบวัดสีจากแถบเครื่องมือด้านบน
Future<void> openSampleSizes(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('sampleSizeButton')));
  await tester.pumpAndSettle();
}
