import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/color_name_label.dart';
import '../../../core/accessibility/tts_service.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/ai/offline/light_correction.dart';
import '../../../core/ai/offline/live_target.dart';
import '../../../core/device/camera_service.dart';
import '../../../core/device/live_frame_feature.dart';
import '../../../core/device/permission_service.dart';
import '../../../core/storage/settings_store.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/style_tokens.dart';
import '../../../core/theme/theme_providers.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/press_scale.dart';
import '../../../core/ui/shutter_flash.dart';
import '../../../core/vision/vision_simulation.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/image_decoder.dart';
import '../application/light_type_provider.dart';
import '../application/live_color_controller.dart';
import 'light_picker.dart';
import 'photo_sample_view.dart';

/// ธีมของหน้ากล้อง (สร้างครั้งเดียว ไม่สร้างใหม่ทุกเฟรมขณะซูม)
final cameraThemeProvider = Provider<ThemeData>(
  (ref) => buildAppTheme(
    ref.watch(colorTokensProvider(Brightness.dark)),
    fontScale: ref.watch(settingsProvider.select((s) => s.fontScale)),
    style: ref.watch(styleTokensProvider(Brightness.dark)),
  ),
);

enum _CameraStage { checking, needPermission, blocked, ready, unavailable }

/// Screen 05 ส่วนรับภาพ: กล้องสดพร้อมเป้าเล็ง ถ่ายภาพ แกลเลอรี ไฟฉาย
/// แล้วแสดงภาพนิ่งให้แตะเลือกจุดที่จะวัดสี
/// สร้างหน้าผลหลังได้ภาพ (ให้ฟีเจอร์อื่นใช้หน้ากล้องเดียวกันได้ เช่น จับคู่สีเสื้อผ้า)
typedef CaptureResultBuilder = Widget Function(
  Uint8List bytes,
  img.Image image,
  VoidCallback onRetake,
  VoidCallback onPickAnother,
);

class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({
    super.key,
    this.title,
    this.resultBuilder,
    this.hint,
    this.aim,
    this.banner,
    this.liveColor = false,
    this.liveFeature,
    this.simulateVision = true,
  });

  /// แสดงภาพสดแบบจำลองมุมมองตาบอดสีเมื่อเปิดไว้ในการตั้งค่า
  /// (false = สีจริงเสมอ เช่น หน้าไฟจราจร)
  final bool simulateVision;

  /// งานวิเคราะห์เฟรมภาพสดของฟีเจอร์ (เช่น ล็อกไฟจราจรแบบสด)
  /// เมื่อเปิดอยู่จะได้สตรีมเฟรมแทนโหมดสีสด (กล้องส่งเฟรมได้ทีละผู้รับ)
  final LiveFeatureSpec? liveFeature;

  /// เปิดโหมดสีสดบนหน้านี้ได้ (บอกชื่อสี + ColorSym ของจุดเล็งโดยไม่ต้องถ่าย)
  /// ผู้ใช้เปิด/ปิดได้ด้วยสวิตช์บนหน้ากล้อง ค่าเก็บใน `settings.liveColor`
  final bool liveColor;

  /// ข้อความแนะนำบนภาพสด (ค่าเริ่มต้น: เล็งวงกลมไปที่สี)
  final String Function(AppLocalizations l10n)? hint;

  /// เป้าเล็งกลางจอ (ค่าเริ่มต้น: วงกลมเล็ง)
  final WidgetBuilder? aim;

  /// แถบที่แสดงตลอดเหนือหน้ากล้อง เช่น คำเตือนของผู้ช่วยจราจร
  final Widget? banner;

  /// ชื่อหน้า (ค่าเริ่มต้น: วิเคราะห์สี)
  final String Function(AppLocalizations l10n)? title;

  /// หน้าผล (ค่าเริ่มต้น: PhotoSampleView ของการวิเคราะห์สี)
  final CaptureResultBuilder? resultBuilder;

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  CameraService? _camera;
  _CameraStage _stage = _CameraStage.checking;

  /// เลขรอบของการเปิดกล้อง รอบเก่าที่เปิดเสร็จทีหลังต้องปิดกล้องของตัวเอง
  int _cameraRun = 0;

  /// งานเปิด/ปิดกล้องทำทีละงาน ไม่ให้เปิดซ้อนกับตัวที่ยังปิดไม่เสร็จ
  Future<void> _cameraWork = Future.value();

  /// แอปไม่ได้อยู่หน้าจอ (กลับมาแล้วค่อยเปิดกล้อง)
  bool _away = false;

  /// กล่องขอสิทธิ์ของระบบเปิดอยู่ (ทำให้แอป inactive แล้ว resumed เช่นกัน)
  bool _requesting = false;
  bool _busy = false;
  bool _decodeFailed = false;

  Uint8List? _photoBytes;
  img.Image? _photo;

  /// ระดับซูมที่ผู้ใช้เลือกล่าสุด (แสดงทันทีขณะกล้องกำลังปรับ)
  double? _zoomTarget;
  double? _pendingZoom;
  bool _zoomRunning = false;

  /// เส้นตาราง 3x3 ช่วยจัดภาพ (จำไว้ขณะอยู่ในหน้านี้)
  bool _grid = false;

  /// โหมดสีสด (null ถ้าหน้านี้ไม่ใช้)
  LiveColorController? _live;

  /// งานวิเคราะห์เฟรมภาพสดของฟีเจอร์ (null ถ้าหน้านี้ไม่ใช้)
  LiveFrameFeature? _feature;

  /// การเลื่อนซูมอัตโนมัติที่ฟีเจอร์ขอ (เช่น ล็อกไฟแล้วซูมเข้า) ทีละขั้นตาม frame
  late final AnimationController _autoZoom = AnimationController(
    vsync: this,
    duration: Motion.cameraZoom,
  )..addListener(_onAutoZoomTick);
  double _autoZoomFrom = 1;
  double _autoZoomTo = 1;

  /// จำนวนครั้งที่ผู้ใช้ซูมเอง (ฟีเจอร์ดูว่าผู้ใช้คุมซูมเองแล้วหรือยัง)
  int _manualZoomCount = 0;
  late final _PageZoomHost _zoomHost = _PageZoomHost(this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _feature = widget.liveFeature?.create(ref);
    if (widget.liveColor) {
      final live = _live = LiveColorController(
        classifier: ref.read(colorClassifierProvider),
        config: ref.read(liveColorConfigProvider),
      );
      live
        ..sampleSize = ref.read(settingsProvider).liveSampleSize
        ..light = ref.read(lightTypeProvider);
    }
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoZoom.dispose();
    _live?.dispose();
    _feature?.dispose();
    _camera?.dispose();
    super.dispose();
  }

  bool get _liveEnabled =>
      widget.liveColor && ref.read(settingsProvider).liveColor;

  bool get _featureEnabled {
    final spec = widget.liveFeature;
    return _feature != null && spec != null && ref.read(spec.enabled);
  }

  /// หยุดทุกสตรีมเฟรม (ก่อนถ่ายภาพ หรือก่อนปิดกล้อง)
  Future<void> _stopStreams() async {
    await _live?.stop();
    await _feature?.stop();
  }

  /// เริ่ม/หยุดสตรีมเฟรม (สีสด หรืองานของฟีเจอร์) ให้ตรงกับสถานะหน้าจอ
  /// งานของฟีเจอร์ได้เฟรมก่อนเมื่อเปิดอยู่ หยุดตัวหนึ่งก่อนเริ่มอีกตัวเสมอ
  Future<void> _syncLive() async {
    final live = _live;
    final feature = _feature;
    if ((live == null && feature == null) || !mounted) return;
    final camera = _camera;
    final canStream =
        _photo == null &&
        !_busy &&
        _stage == _CameraStage.ready &&
        camera != null &&
        camera.isReady;
    final featureWanted = canStream && _featureEnabled;
    final liveWanted = canStream && !featureWanted && _liveEnabled;
    if (!featureWanted) await feature?.stop();
    if (!liveWanted) await live?.stop();
    if (!mounted || !identical(camera, _camera)) return;
    if (featureWanted) {
      await feature!.start(camera, zoom: _zoomHost);
    } else if (liveWanted) {
      await live!.start(camera);
    }
  }

  Future<void> _setLiveEnabled(bool on) async {
    await ref.read(settingsProvider.notifier).setLiveColor(on);
    if (!mounted) return;
    setState(() {});
    await _syncLive();
  }

  Future<void> _setSampleSize(LiveSampleSize size) async {
    _live?.sampleSize = size;
    setState(() {});
    await ref.read(settingsProvider.notifier).setLiveSampleSize(size);
  }

  Future<void> _pickLight() async {
    final type = await showLightPicker(context, ref.read(lightTypeProvider));
    if (type == null || !mounted) return;
    ref.read(lightTypeProvider.notifier).set(type);
  }

  /// อ่านชื่อสีสดออกเสียงเมื่อผู้ใช้แตะเท่านั้น (ไม่อ่านเองต่อเนื่อง)
  Future<void> _speakLive() async {
    final match = _live?.value.match;
    if (match == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final name = ColorNameLabel.nameOf(
      l10n,
      match.reference,
      approximate: match.isApproximate,
    );
    final outcome = await speakWithSettings(
      ref,
      name,
      languageCode: l10n.localeName,
    );
    if (outcome == SpeakOutcome.missingVoice && l10n.localeName == 'th') {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.orbVoiceMissing)));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _away = true;
      _releaseCamera();
    } else if (state == AppLifecycleState.resumed) {
      _away = false;
      // ผู้ใช้อาจกลับมาจากหน้าตั้งค่าของระบบหลังเปิดสิทธิ์แล้ว
      // (ถ้ากำลังขอสิทธิ์อยู่ รอบที่ขอจะเปิดกล้องต่อเอง)
      if (_photo == null && !_requesting) _startCamera();
    }
  }

  /// ต่อคิวงานเปิด/ปิดกล้อง
  Future<void> _queueCamera(Future<void> Function() work) =>
      _cameraWork = _cameraWork.then((_) => work()).catchError((Object _) {});

  Future<void> _releaseCamera() async {
    // รอบที่กำลังเปิดอยู่จะเห็นว่าเลขรอบเปลี่ยน แล้วปิดกล้องของตัวเอง
    _cameraRun++;
    final c = _camera;
    _camera = null;
    // เปลี่ยนสถานะทันที ไม่รอปิดเสร็จ เพราะรอบใหม่อาจเปิดพร้อมแล้วตอนนั้น
    if (mounted && _stage == _CameraStage.ready) {
      setState(() => _stage = _CameraStage.checking);
    }
    _autoZoom.stop();
    _zoomTarget = null;
    _pendingZoom = null;
    _live?.zoom = 1;
    await _queueCamera(() async {
      // หยุดสตรีมเฟรมก่อนปิดกล้องเสมอ
      try {
        await _stopStreams();
      } finally {
        await c?.dispose();
      }
    });
  }

  Future<void> _startCamera({bool request = false}) async {
    final permissions = ref.read(permissionServiceProvider);
    var run = ++_cameraRun;
    final CameraPermission status;
    if (request) {
      if (_requesting) return;
      _requesting = true;
      try {
        status = await permissions.requestCamera();
      } finally {
        _requesting = false;
      }
      // กล่องขอสิทธิ์ทำให้แอป inactive ชั่วครู่ คำตอบของผู้ใช้ยังใช้ได้
      run = ++_cameraRun;
    } else {
      status = await permissions.cameraStatus();
    }
    if (!mounted || run != _cameraRun) return;
    if (status != CameraPermission.granted) {
      setState(() {
        _stage = status == CameraPermission.denied
            ? _CameraStage.needPermission
            : _CameraStage.blocked;
      });
      return;
    }
    // ยังไม่กลับมาที่แอป: resumed จะเปิดกล้องให้
    if (_away) return;
    await _queueCamera(() => _openCamera(run));
    if (mounted && run == _cameraRun) await _syncLive();
  }

  Future<void> _openCamera(int run) async {
    bool current() => mounted && run == _cameraRun;
    if (!current()) return;
    if (_camera?.isReady ?? false) {
      setState(() => _stage = _CameraStage.ready);
      return;
    }
    final camera = ref.read(cameraServiceFactoryProvider)();
    var ok = false;
    try {
      ok = await camera.initialize();
    } on Object {
      ok = false;
    }
    if (!ok || !current()) await camera.dispose();
    if (!current()) return;
    setState(() {
      _camera = ok ? camera : null;
      _stage = ok ? _CameraStage.ready : _CameraStage.unavailable;
    });
  }

  Future<void> _usePhoto(Uint8List bytes) async {
    setState(() {
      _busy = true;
      _decodeFailed = false;
    });
    final decoded = await ref.read(imageDecoderProvider)(bytes);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (decoded == null) {
        _decodeFailed = true;
      } else {
        _photoBytes = bytes;
        _photo = decoded;
      }
    });
    if (decoded != null) {
      await _releaseCamera();
    } else {
      // หน้าข้อความ (เช่น ยังไม่ได้สิทธิ์กล้อง) แสดงข้อผิดพลาดในหน้าอยู่แล้ว
      final shownInPage =
          _photo == null &&
          _stage != _CameraStage.ready &&
          _stage != _CameraStage.checking;
      if (!shownInPage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('photoDecodeError'),
            content: Text(AppLocalizations.of(context).photoDecodeError),
          ),
        );
      }
      await _syncLive();
    }
  }

  Future<void> _takePicture() async {
    final camera = _camera;
    if (camera == null || !camera.isReady || _busy) return;
    setState(() => _busy = true);
    // หยุดสตรีมเฟรมก่อนถ่าย (บางเครื่องถ่ายภาพระหว่างสตรีมไม่ได้)
    await _stopStreams();
    try {
      final bytes = await camera.takePicture();
      if (camera.torchOn) await camera.setTorch(false);
      await _usePhoto(bytes);
    } on Object {
      if (mounted) {
        setState(() => _busy = false);
        await _syncLive();
      }
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    final bytes = await ref.read(galleryPickerProvider).pickImage();
    if (bytes != null && mounted) await _usePhoto(bytes);
  }

  Future<void> _toggleTorch() async {
    final camera = _camera;
    if (camera == null || !camera.isReady) return;
    try {
      await camera.setTorch(!camera.torchOn);
    } on Object {
      // บางเครื่องไม่มีไฟฉาย
    }
    if (mounted) setState(() {});
  }

  /// ผู้ใช้ซูมเอง (บีบนิ้ว/สไลเดอร์): หยุดการเลื่อนซูมอัตโนมัติ แล้วทำตามผู้ใช้
  void _onUserZoom(double level) {
    _autoZoom.stop();
    _manualZoomCount++;
    _setZoom(level);
  }

  /// ผู้ใช้แตะปุ่มระดับซูม: เลื่อนไประดับนั้นอย่างนุ่มนวล
  void _onUserZoomPreset(double level) {
    _manualZoomCount++;
    _animateZoomTo(level);
  }

  /// เลื่อนซูมไปที่ [level] อย่างนุ่มนวลเป็นขั้นเล็ก ๆ (ease) ตามจังหวะ frame
  /// ส่งให้กล้องเท่าที่กล้องรับทัน (รวมคำสั่งถี่ ๆ ใน [_setZoom])
  /// ผู้ใช้ลดการเคลื่อนไหว: ตั้งซูมทันทีครั้งเดียว
  void _animateZoomTo(double level) {
    final camera = _camera;
    if (camera == null || !camera.isReady || !mounted) return;
    final target = level.clamp(camera.minZoom, camera.maxZoom);
    _autoZoom.stop();
    final from = _zoomTarget ?? camera.zoom;
    if (Motion.reduced(context) || (target - from).abs() < 0.01) {
      _setZoom(target);
      return;
    }
    _autoZoomFrom = from;
    _autoZoomTo = target;
    _autoZoom.forward(from: 0);
  }

  void _onAutoZoomTick() {
    final t = Motion.cameraZoomCurve.transform(_autoZoom.value);
    _setZoom(_autoZoomFrom + (_autoZoomTo - _autoZoomFrom) * t);
  }

  /// ตั้งซูม รวมคำสั่งที่มาถี่ ๆ ให้เหลือค่าล่าสุด (ไม่ต่อคิวรอกล้อง)
  Future<void> _setZoom(double level) async {
    final camera = _camera;
    if (camera == null || !camera.isReady) return;
    final target = level.clamp(camera.minZoom, camera.maxZoom);
    setState(() => _zoomTarget = target);
    // กรอบวัดสีสดย่อตามซูม (มีผลกับเฟรมถัดไป)
    _live?.zoom = target;
    _pendingZoom = target;
    if (_zoomRunning) return;
    _zoomRunning = true;
    try {
      while (_pendingZoom != null && identical(camera, _camera)) {
        final next = _pendingZoom!;
        _pendingZoom = null;
        await camera.setZoom(next);
      }
    } on Object {
      // กล้องปิดไประหว่างซูม หรือเครื่องไม่รองรับ
      _pendingZoom = null;
      if (mounted) setState(() => _zoomTarget = null);
    } finally {
      _zoomRunning = false;
    }
  }

  void _backToCamera() {
    setState(() {
      _photo = null;
      _photoBytes = null;
      _stage = _CameraStage.checking;
    });
    _startCamera();
  }

  @override
  Widget build(BuildContext context) {
    // เปลี่ยนได้ทั้งจากหน้ากล้องและหน้าผลภาพถ่าย
    ref.listen(lightTypeProvider, (_, type) => _live?.light = type);
    if (_photo != null && widget.resultBuilder != null) {
      return widget.resultBuilder!(
        _photoBytes!,
        _photo!,
        _backToCamera,
        _pickFromGallery,
      );
    }
    if (_photo != null) {
      return PhotoSampleView(
        bytes: _photoBytes!,
        image: _photo!,
        onRetake: _backToCamera,
        onPickAnother: _pickFromGallery,
      );
    }
    final l10n = AppLocalizations.of(context);
    final spec = widget.liveFeature;
    var featureOn = false;
    if (spec != null) {
      featureOn = ref.watch(spec.enabled);
      ref.listen<bool>(spec.enabled, (_, _) => _syncLive());
    }
    return Scaffold(
      appBar: _stage == _CameraStage.ready
          ? null
          : AppBar(title: Text(widget.title?.call(l10n) ?? l10n.screenAnalyze)),
      body: _withBanner(
        context,
        Stack(
          children: [
            Positioned.fill(child: _buildStage(context, l10n)),
            if (featureOn &&
                !_busy &&
                _stage == _CameraStage.ready &&
                _feature != null)
              // แสดงผลอย่างเดียว ไม่รับการแตะ (ปุ่มกล้องด้านล่างยังกดได้)
              Positioned.fill(
                child: IgnorePointer(child: spec!.overlay(context, _feature!)),
              ),
            if (_busy)
              Positioned.fill(
                child: ColoredBox(
                  color: context.tokens.background.withValues(alpha: 0.7),
                  child: Center(
                    child: Semantics(
                      liveRegion: true,
                      label: l10n.photoProcessing,
                      child: const CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// แถบถาวรด้านบน (ถ้ามี) แล้วเนื้อหาด้านล่าง
  Widget _withBanner(BuildContext context, Widget child) {
    final banner = widget.banner;
    if (banner == null) return child;
    final fullScreen = _photo == null && _stage == _CameraStage.ready;
    return Column(
      children: [
        if (fullScreen) SafeArea(bottom: false, child: banner) else banner,
        Expanded(
          child: fullScreen
              ? MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: child,
                )
              : child,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, AppLocalizations l10n) {
    switch (_stage) {
      case _CameraStage.checking:
        return const Center(child: CircularProgressIndicator());
      case _CameraStage.ready:
        final liveOn =
            _live != null &&
            ref.watch(settingsProvider.select((s) => s.liveColor));
        // หน้ากล้องพื้นมืดเสมอเหมือนแอปกล้องของมือถือ (สีจากชุดธีมมืดของผู้ใช้)
        return Theme(
          data: ref.watch(cameraThemeProvider),
          child: _CameraView(
            camera: _camera!,
            busy: _busy,
            onShutter: _takePicture,
            hint:
                widget.hint?.call(l10n) ??
                (liveOn ? l10n.liveTapHint : l10n.captureHint),
            aim: widget.aim,
            simulateVision: widget.simulateVision,
            onGallery: _pickFromGallery,
            onTorch: _toggleTorch,
            zoom: _zoomTarget ?? _camera!.zoom,
            onZoom: _onUserZoom,
            onZoomPreset: _onUserZoomPreset,
            grid: _grid,
            onGrid: () => setState(() => _grid = !_grid),
            live: _live == null
                ? null
                : _LiveProps(
                    controller: _live!,
                    enabled: liveOn,
                    onToggle: _setLiveEnabled,
                    onSpeak: _speakLive,
                    onSampleSize: _setSampleSize,
                    light: ref.watch(lightTypeProvider),
                    onLight: _pickLight,
                  ),
          ),
        );
      case _CameraStage.needPermission:
        return _MessageView(
          key: const Key('cameraPermissionView'),
          icon: Icons.photo_camera_outlined,
          title: l10n.cameraPermissionTitle,
          body: l10n.cameraPermissionBody,
          decodeFailed: _decodeFailed,
          actions: [
            AppButton(
              key: const Key('allowCameraButton'),
              label: l10n.cameraPermissionAllow,
              icon: Icons.check,
              expand: true,
              onPressed: () => _startCamera(request: true),
            ),
          ],
          onGallery: _pickFromGallery,
        );
      case _CameraStage.blocked:
        return _MessageView(
          key: const Key('cameraBlockedView'),
          icon: Icons.no_photography_outlined,
          title: l10n.cameraPermissionTitle,
          body: l10n.cameraPermissionDeniedBody,
          decodeFailed: _decodeFailed,
          actions: [
            AppButton(
              key: const Key('openSettingsButton'),
              label: l10n.cameraPermissionOpenSettings,
              icon: Icons.settings_outlined,
              expand: true,
              onPressed: () =>
                  ref.read(permissionServiceProvider).openSystemSettings(),
            ),
            const SizedBox(height: 12),
            AppButton(
              key: const Key('retryCameraButton'),
              label: l10n.cameraPermissionRetry,
              icon: Icons.refresh,
              expand: true,
              variant: AppButtonVariant.secondary,
              onPressed: () => _startCamera(),
            ),
          ],
          onGallery: _pickFromGallery,
        );
      case _CameraStage.unavailable:
        return _MessageView(
          key: const Key('cameraUnavailableView'),
          icon: Icons.no_photography_outlined,
          title: l10n.cameraUnavailableTitle,
          body: l10n.cameraUnavailableBody,
          decodeFailed: _decodeFailed,
          actions: const [],
          onGallery: _pickFromGallery,
        );
    }
  }
}

/// ให้ฟีเจอร์ขอซูมผ่านหน้ากล้อง (หน้ากล้องยังเป็นเจ้าของกล้องและแถบซูม)
class _PageZoomHost implements LiveZoomHost {
  _PageZoomHost(this._page);

  final _CapturePageState _page;

  @override
  double get zoom => _page._camera?.zoom ?? 1;

  @override
  double get minZoom => _page._camera?.minZoom ?? 1;

  @override
  double get maxZoom => _page._camera?.maxZoom ?? 1;

  @override
  int get manualZoomCount => _page._manualZoomCount;

  @override
  void animateZoomTo(double level) => _page._animateZoomTo(level);
}

/// ภาพสดจากกล้องเต็มจอ + เป้าเล็งกลางจอ + แถบซูม + แถบปุ่มด้านล่าง
class _CameraView extends StatefulWidget {
  const _CameraView({
    required this.camera,
    required this.busy,
    required this.onShutter,
    required this.onGallery,
    required this.onTorch,
    required this.hint,
    required this.zoom,
    required this.onZoom,
    required this.onZoomPreset,
    required this.grid,
    required this.onGrid,
    required this.simulateVision,
    this.aim,
    this.live,
  });

  /// โหมดสีสด (null = หน้านี้ไม่มี)
  final _LiveProps? live;

  final String hint;
  final bool simulateVision;
  final WidgetBuilder? aim;
  final CameraService camera;
  final bool busy;
  final VoidCallback onShutter;
  final VoidCallback onGallery;
  final VoidCallback onTorch;

  /// ระดับซูมที่แสดงอยู่
  final double zoom;
  final ValueChanged<double> onZoom;

  /// แตะปุ่มระดับซูม (เลื่อนไปอย่างนุ่มนวล)
  final ValueChanged<double> onZoomPreset;

  /// เส้นตาราง 3x3
  final bool grid;
  final VoidCallback onGrid;

  @override
  State<_CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<_CameraView> {
  double _pinchBaseZoom = 1;

  /// เครื่องมือที่เปิดค้างอยู่ (ซ่อนไว้ก่อนให้จอโล่ง)
  bool _showSampleSizes = false;
  bool _showZoomSlider = false;

  /// จำนวนครั้งที่กดถ่าย (เปลี่ยนแล้ว [ShutterFlash] วาบหนึ่งครั้ง)
  int _shots = 0;

  /// ตัวบอกระดับซูมกลางจอ: แสดงขณะซูม แล้วจางหายหลังหยุดซูม
  bool _showZoomIndicator = false;
  Timer? _zoomIndicatorTimer;

  bool get _canZoom => widget.camera.maxZoom > widget.camera.minZoom;

  /// คำแนะนำ "สีปนกัน" ประกาศให้โปรแกรมอ่านหน้าจอห่างกันอย่างน้อยเท่านี้
  static const _mixedAnnounceGap = Duration(seconds: 12);
  bool _wasMixed = false;
  final Stopwatch _sinceMixedAnnounce = Stopwatch();

  @override
  void initState() {
    super.initState();
    widget.live?.controller.addListener(_onLiveChanged);
    _watchPreview();
  }

  /// สัดส่วนภาพสดเปลี่ยนเมื่อหมุนเครื่อง (แนวตั้ง ↔ แนวนอน)
  Listenable? _preview;
  double? _aspect;

  void _watchPreview() {
    _preview?.removeListener(_onPreviewChanged);
    _preview = widget.camera.previewChanges..addListener(_onPreviewChanged);
    _aspect = widget.camera.previewAspectRatio;
  }

  void _onPreviewChanged() {
    final aspect = widget.camera.previewAspectRatio;
    if (!mounted || aspect == _aspect) return;
    // หมุนแล้วจุดเดิมไม่ใช่ของชิ้นเดิม และอาจหลุดขอบจอ: กลับไปวัดกลางจอ
    widget.live?.controller.resetPoint();
    setState(() => _aspect = aspect);
  }

  @override
  void didUpdateWidget(_CameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.camera, widget.camera)) _watchPreview();
    if (oldWidget.zoom != widget.zoom) _revealZoom();
    final before = oldWidget.live?.controller;
    final after = widget.live?.controller;
    if (!identical(before, after)) {
      before?.removeListener(_onLiveChanged);
      after?.addListener(_onLiveChanged);
    }
  }

  @override
  void dispose() {
    widget.live?.controller.removeListener(_onLiveChanged);
    _preview?.removeListener(_onPreviewChanged);
    _zoomIndicatorTimer?.cancel();
    super.dispose();
  }

  void _announce(String message) {
    if (!mounted) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  /// กรอบเริ่มปนหลายสี: ประกาศคำแนะนำครั้งเดียว แล้วเว้นระยะ ไม่พูดซ้ำถี่ ๆ
  void _onLiveChanged() {
    final live = widget.live;
    if (live == null) return;
    final mixed = live.controller.value.mixed;
    if (mixed && !_wasMixed && live.enabled) {
      final quiet =
          !_sinceMixedAnnounce.isRunning ||
          _sinceMixedAnnounce.elapsed >= _mixedAnnounceGap;
      if (quiet) {
        _sinceMixedAnnounce
          ..reset()
          ..start();
        _announce(AppLocalizations.of(context).liveMixedHint);
      }
    }
    _wasMixed = mixed;
  }

  /// ตำแหน่งของจุดวัดบนจอ (ตาราง 3x3) เป็นคำ
  String _positionName(AppLocalizations l10n, Offset point, Size viewport) {
    final region = regionOf(
      point.dx / viewport.width,
      point.dy / viewport.height,
    );
    return switch (region) {
      LivePointRegion.topLeft => l10n.livePosTopLeft,
      LivePointRegion.top => l10n.livePosTop,
      LivePointRegion.topRight => l10n.livePosTopRight,
      LivePointRegion.left => l10n.livePosLeft,
      LivePointRegion.center => l10n.livePosCenter,
      LivePointRegion.right => l10n.livePosRight,
      LivePointRegion.bottomLeft => l10n.livePosBottomLeft,
      LivePointRegion.bottom => l10n.livePosBottom,
      LivePointRegion.bottomRight => l10n.livePosBottomRight,
    };
  }

  bool get _liveTargeting {
    final live = widget.live;
    return live != null && live.enabled && widget.aim == null;
  }

  /// แตะภาพสด: ย้ายกรอบวัดสีไปที่จุดนั้น (แปลงจุดบนจอเป็นจุดบนเฟรม คิดส่วนที่ภาพถูกตัด)
  void _onPreviewTap(Offset local, Size viewport) {
    final live = widget.live;
    if (live == null || !_liveTargeting || widget.busy) return;
    final aspect = widget.camera.previewAspectRatio;
    final (fx, fy) = previewToUpright(local, viewport, aspect);
    // ให้กรอบอยู่ในส่วนที่มองเห็นบนจอเสมอ
    final visible = visibleUprightRect(viewport, aspect);
    final mx = math.min(0.02, visible.width / 2);
    final my = math.min(0.02, visible.height / 2);
    live.controller.moveTo(
      fx.clamp(visible.left + mx, visible.right - mx),
      fy.clamp(visible.top + my, visible.bottom - my),
    );
    HapticFeedback.selectionClick();
    setState(() {});
    _announceMoved(viewport);
  }

  void _resetPoint(Size viewport) {
    widget.live?.controller.resetPoint();
    setState(() {});
    _announceMoved(viewport);
  }

  void _announceMoved(Size viewport) {
    final c = widget.live?.controller;
    if (c == null) return;
    final l10n = AppLocalizations.of(context);
    final at = uprightToPreview(
      c.pointX,
      c.pointY,
      viewport,
      widget.camera.previewAspectRatio,
    );
    _announce(l10n.liveTargetMoved(_positionName(l10n, at, viewport)));
  }

  /// กรอบวัดสี + เป้าเล็ง ณ จุดที่ผู้ใช้เลือก (ขนาดกรอบตรงกับพื้นที่ที่วัดจริง)
  Widget _liveMarker(BuildContext context, Size viewport) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final c = widget.live!.controller;
    final aspect = widget.camera.previewAspectRatio;
    final at = uprightToPreview(c.pointX, c.pointY, viewport, aspect);
    final box = math.max(
      8.0,
      sampleBoxOnScreen(c.sampleFraction, viewport, aspect),
    );
    final ring = math.max(88.0, box + 44);
    const labelWidth = 200.0;
    final marker = Semantics(
      key: const Key('liveTarget'),
      container: true,
      label: l10n.liveTargetSemantics(_positionName(l10n, at, viewport)),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              key: const Key('crosshair'),
              size: Size.square(ring),
              painter: CrosshairPainter(
                light: t.surface,
                dark: t.textPrimary,
                sampleMarker: true,
                sampleSide: box,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: t.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.border),
              ),
              child: Text(
                l10n.liveTargetLabel,
                key: const Key('liveTargetLabel'),
                maxLines: 1,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: t.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final left = at.dx - labelWidth / 2;
    final top = at.dy - ring / 2;
    final child = IgnorePointer(
      child: SizedBox(
        width: labelWidth,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: marker,
        ),
      ),
    );
    // ลดการเคลื่อนไหว: ย้ายทันที ไม่เลื่อน
    if (Motion.reduced(context)) {
      return Positioned(
        key: const Key('liveTargetPosition'),
        left: left,
        top: top,
        width: labelWidth,
        height: ring,
        child: child,
      );
    }
    return AnimatedPositioned(
      key: const Key('liveTargetPosition'),
      duration: Motion.fast,
      curve: Motion.enter,
      left: left,
      top: top,
      width: labelWidth,
      height: ring,
      child: child,
    );
  }

  void _revealZoom() {
    _zoomIndicatorTimer?.cancel();
    _zoomIndicatorTimer = Timer(Motion.zoomIndicatorHold, () {
      if (mounted) setState(() => _showZoomIndicator = false);
    });
    if (!_showZoomIndicator) setState(() => _showZoomIndicator = true);
  }

  void _shutter() {
    HapticFeedback.lightImpact();
    setState(() => _shots++);
    widget.onShutter();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final camera = widget.camera;
    final aim = widget.aim;
    final busy = widget.busy;
    final zoom = widget.zoom.clamp(camera.minZoom, camera.maxZoom);

    return LayoutBuilder(
      builder: (context, constraints) => _buildView(
        context,
        l10n,
        t,
        text,
        camera,
        aim,
        busy,
        zoom,
        constraints.biggest,
      ),
    );
  }

  Widget _buildView(
    BuildContext context,
    AppLocalizations l10n,
    ColorTokens t,
    TextTheme text,
    CameraService camera,
    WidgetBuilder? aim,
    bool busy,
    double zoom,
    Size viewport,
  ) {
    // มือถือแนวนอนจอเตี้ย: ย้ายปุ่มไปสองข้าง ไม่ให้บังเป้าเล็งกลางจอ
    final sideways = viewport.width > viewport.height && viewport.height < 480;
    final sideWidth = math.min(300.0, (viewport.width - 120) / 2);
    final topControls = SafeArea(
      right: !sideways,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _RoundIconButton(
                  icon: Icons.arrow_back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                if (_liveTargeting && !busy) ...[
                  _RoundIconButton(
                    key: const Key('sampleSizeButton'),
                    icon: Icons.crop_free,
                    tooltip: l10n.captureSampleSizeButton,
                    selected: _showSampleSizes,
                    onPressed: () =>
                        setState(() => _showSampleSizes = !_showSampleSizes),
                  ),
                  const SizedBox(width: 8),
                ],
                _RoundIconButton(
                  key: const Key('gridButton'),
                  icon: widget.grid ? Icons.grid_on : Icons.grid_off,
                  tooltip: widget.grid
                      ? l10n.captureGridOn
                      : l10n.captureGridOff,
                  selected: widget.grid,
                  onPressed: widget.onGrid,
                ),
                const SizedBox(width: 8),
                _RoundIconButton(
                  key: const Key('torchButton'),
                  icon: camera.torchOn ? Icons.flash_on : Icons.flash_off,
                  tooltip: camera.torchOn
                      ? l10n.captureTorchOn
                      : l10n.captureTorchOff,
                  selected: camera.torchOn,
                  onPressed: busy ? null : widget.onTorch,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.simulateVision)
              const VisionSimulationBadge(padding: EdgeInsets.only(bottom: 8)),
            // อยู่เหนือคำแนะนำ: ตัวอักษรใหญ่บนจอเล็กจะได้ไม่ถูกแถบชื่อสีบัง
            if (widget.live case final live? when _liveTargeting && !busy)
              _LightButton(live: live),
            // แตะทะลุไปที่ภาพได้ (ย้ายกรอบวัดสี)
            IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: t.surface.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(
                    context.appStyle.panelRadius,
                  ),
                ),
                child: Text(
                  widget.hint,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium,
                ),
              ),
            ),
            if (widget.live case final live?) ...[
              _LiveUnavailableSlot(live: live),
              if (_liveTargeting && !busy)
                _LiveTargetControls(
                  live: live,
                  showSizes: _showSampleSizes,
                  onReset: () => _resetPoint(viewport),
                ),
            ],
          ],
        ),
      ),
    );
    final bottomControls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.live case final live?)
          _LiveColorBannerSlot(live: live, busy: busy),
        if (_canZoom) _zoomBar(context, l10n, zoom),
        Container(
          color: t.surface.withValues(alpha: 0.92),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _LabeledIconButton(
                      key: const Key('galleryButton'),
                      icon: Icons.photo_library_outlined,
                      label: l10n.captureGallery,
                      onPressed: busy ? null : widget.onGallery,
                    ),
                  ),
                  _ShutterButton(onTap: busy ? null : _shutter),
                  Expanded(
                    child: widget.live == null
                        ? const SizedBox.shrink()
                        : _LiveToggle(live: widget.live!, busy: busy),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            key: const Key('cameraPreviewGesture'),
            behavior: HitTestBehavior.opaque,
            // แตะตำแหน่งบนภาพไม่มีความหมายสำหรับโปรแกรมอ่านหน้าจอ
            // (ใช้ปุ่มกลับกลางจอ/ขนาดกรอบ และประกาศตำแหน่งของกรอบแทน)
            excludeFromSemantics: true,
            onTapUp: _liveTargeting && !busy
                ? (d) => _onPreviewTap(d.localPosition, viewport)
                : null,
            onScaleStart: _canZoom && !busy
                ? (_) => _pinchBaseZoom = widget.zoom
                : null,
            onScaleUpdate: _canZoom && !busy
                ? (d) {
                    if (d.pointerCount < 2) return;
                    widget.onZoom(_pinchBaseZoom * d.scale);
                  }
                : null,
            child: VisionSimulationView(
              enabled: widget.simulateVision,
              child: ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: 1000,
                    height: 1000 / camera.previewAspectRatio,
                    child: camera.buildPreview(),
                  ),
                ),
              ),
            ),
          ),
          if (widget.grid)
            IgnorePointer(
              child: CustomPaint(
                key: const Key('cameraGrid'),
                painter: _GridPainter(light: t.textPrimary, dark: t.surface),
              ),
            ),
          if (aim != null)
            IgnorePointer(child: Center(child: aim(context)))
          else if (_liveTargeting)
            _liveMarker(context, viewport)
          else
            IgnorePointer(
              child: Center(
                child: Semantics(
                  label: l10n.captureCrosshair,
                  child: CustomPaint(
                    key: const Key('crosshair'),
                    size: const Size.square(88),
                    painter: CrosshairPainter(
                      light: t.surface,
                      dark: t.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          if (sideways)
            Positioned(
              left: 0,
              top: 0,
              width: sideWidth,
              // สูงเท่าปุ่ม ที่ว่างข้างล่างยังแตะเลือกจุดบนภาพได้
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: viewport.height),
                child: SingleChildScrollView(child: topControls),
              ),
            )
          else
            topControls,
          if (_canZoom) _zoomIndicator(context, l10n, zoom),
          if (sideways)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: sideWidth,
              child: SafeArea(
                left: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SingleChildScrollView(
                    reverse: true,
                    child: bottomControls,
                  ),
                ),
              ),
            )
          else
            Align(alignment: Alignment.bottomCenter, child: bottomControls),
          ShutterFlash(trigger: _shots),
        ],
      ),
    );
  }

  /// ตัวเลขระดับซูมตัวใหญ่กลางจอ ค่าเปลี่ยนแบบนุ่มนวล จางหายหลังหยุดซูม ~1.5 วินาที
  /// (สไลเดอร์ด้านล่างยังบอกค่าอยู่ตลอด สำหรับโปรแกรมอ่านหน้าจอ)
  Widget _zoomIndicator(
    BuildContext context,
    AppLocalizations l10n,
    double zoom,
  ) {
    final t = context.tokens;
    final value = l10n.captureZoomValue(zoom.toStringAsFixed(1));
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: const Alignment(0, -0.45),
          child: AnimatedOpacity(
            key: const Key('zoomIndicator'),
            opacity: _showZoomIndicator ? 1 : 0,
            duration: Motion.of(context, Motion.medium),
            curve: _showZoomIndicator ? Motion.enter : Motion.exit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: t.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in, color: t.textPrimary),
                  const SizedBox(width: 6),
                  AnimatedSwitcher(
                    duration: Motion.of(context, Motion.fast),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.85, end: 1.0).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Text(
                      value,
                      key: ValueKey(value),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ปุ่มระดับซูมแบบแอปกล้อง (ปุ่มที่ใช้อยู่บอกค่าจริง) + ปุ่มเปิดสไลเดอร์ปรับละเอียด
  Widget _zoomBar(BuildContext context, AppLocalizations l10n, double zoom) {
    final t = context.tokens;
    final camera = widget.camera;
    String format(double v) => l10n.captureZoomValue(v.toStringAsFixed(1));
    final presets = zoomPresets(camera.minZoom, camera.maxZoom);
    // ปุ่มที่ใช้อยู่ = ระดับที่มากที่สุดที่ไม่เกินซูมปัจจุบัน
    final active = presets.lastWhere(
      (p) => p <= zoom + 0.05,
      orElse: () => presets.first,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showZoomSlider)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: t.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(
                  context.appStyle.panelRadius,
                ),
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(Icons.zoom_out, color: t.textPrimary),
                  ),
                  Expanded(
                    child: Semantics(
                      label: l10n.captureZoom,
                      child: Slider(
                        key: const Key('zoomSlider'),
                        value: zoom,
                        min: camera.minZoom,
                        max: camera.maxZoom,
                        semanticFormatterCallback: format,
                        onChanged: widget.busy ? null : widget.onZoom,
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Icon(Icons.zoom_in, color: t.textPrimary),
                  ),
                ],
              ),
            ),
          Container(
            key: const Key('zoomBar'),
            decoration: BoxDecoration(
              color: t.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in presets)
                  _ZoomPresetButton(
                    key: Key('zoomPreset_${zoomPresetLabel(p)}'),
                    label: p == active ? format(zoom) : zoomPresetLabel(p),
                    textKey: p == active ? const Key('zoomValueText') : null,
                    semanticsLabel: p == active
                        ? l10n.captureZoomTo(zoom.toStringAsFixed(1))
                        : l10n.captureZoomTo(zoomPresetLabel(p)),
                    selected: p == active,
                    onTap: widget.busy
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            widget.onZoomPreset(p);
                          },
                  ),
                IconButton(
                  key: const Key('zoomSliderToggle'),
                  icon: Icon(
                    _showZoomSlider ? Icons.expand_more : Icons.tune,
                    color: t.textPrimary,
                  ),
                  tooltip: l10n.captureZoomSliderShow,
                  isSelected: _showZoomSlider,
                  onPressed: () =>
                      setState(() => _showZoomSlider = !_showZoomSlider),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ระดับซูมที่มีปุ่มให้แตะ เท่าที่กล้องรองรับ (มุมกว้างสุดก่อนถ้าต่ำกว่า 1x)
List<double> zoomPresets(double min, double max) => [
  if (min < 0.95) min,
  for (final p in const [1.0, 2.0, 5.0, 10.0])
    if (p >= min - 0.05 && p <= max + 0.001) p,
];

/// 0.5 เป็น "0.5" และ 2.0 เป็น "2"
String zoomPresetLabel(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// ปุ่มวงกลมบอกระดับซูม (พื้นที่แตะ 48) ปุ่มที่ใช้อยู่มีขอบหนาและบอกค่าพร้อม x
class _ZoomPresetButton extends StatelessWidget {
  const _ZoomPresetButton({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.onTap,
    this.textKey,
  });

  final String label;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback? onTap;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: selected ? 44 : 34,
              height: selected ? 44 : 34,
              padding: const EdgeInsets.all(4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.surfaceVariant,
                border: selected
                    ? Border.all(color: t.textPrimary, width: 2)
                    : null,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  key: textKey,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: t.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ปุ่มชัตเตอร์วงกลมสองชั้นแบบแอปกล้องมือถือ
class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = onTap == null ? t.disabled : t.textPrimary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: AppLocalizations.of(context).captureTakePhoto,
      onTap: onTap,
      excludeSemantics: true,
      child: PressScale(
        key: const Key('shutterPressScale'),
        enabled: onTap != null,
        child: Material(
          key: const Key('shutterButton'),
          color: t.surface,
          shape: CircleBorder(side: BorderSide(color: color, width: 4)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 78,
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// เส้นตาราง 3x3 สองชั้น (มืด + สว่าง) ให้เห็นบนภาพทุกสี
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.light, required this.dark});

  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (color, width) in [
      (dark.withValues(alpha: 0.5), 3.0),
      (light.withValues(alpha: 0.8), 1.0),
    ]) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = width;
      for (final f in const [1 / 3, 2 / 3]) {
        canvas
          ..drawLine(
            Offset(size.width * f, 0),
            Offset(size.width * f, size.height),
            paint,
          )
          ..drawLine(
            Offset(0, size.height * f),
            Offset(size.width, size.height * f),
            paint,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.light != light || oldDelegate.dark != dark;
}

/// เป้าเล็งวงกลม 2 ชั้น (สว่าง + มืด) ให้เห็นชัดบนภาพทุกสี
class CrosshairPainter extends CustomPainter {
  const CrosshairPainter({
    required this.light,
    required this.dark,
    this.sampleMarker = false,
    this.sampleSide = 12,
  });

  /// สีชั้นนอก (มักเป็น surface) และชั้นใน (มักเป็น textPrimary) จากธีม
  final Color light;
  final Color dark;

  /// กรอบสี่เหลี่ยมกลางวง: พื้นที่ที่โหมดสีสดวัดสี (ขนาดตามที่วัดจริง)
  /// มีเส้นกากบาทจากขอบวงเข้าหากรอบ ช่วยหากรอบเล็ก ๆ ได้ง่าย
  final bool sampleMarker;

  /// ด้านของกรอบวัด (logical px)
  final double sampleSide;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = light,
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = dark,
      );
    // ขีดสั้นสี่ทิศช่วยให้เห็นจุดกลาง โดยไม่บังสีตรงกลาง
    for (final d in [
      const Offset(1, 0),
      const Offset(-1, 0),
      const Offset(0, 1),
      const Offset(0, -1),
    ]) {
      final a = c + d * (r - 10);
      final b = c + d * (r + 2);
      canvas
        ..drawLine(
          a,
          b,
          Paint()
            ..strokeWidth = 6
            ..color = light,
        )
        ..drawLine(
          a,
          b,
          Paint()
            ..strokeWidth = 2.5
            ..color = dark,
        );
    }
    if (sampleMarker) {
      // กากบาทจากขอบวงถึงใกล้กรอบ (เว้นช่องไว้ ไม่บังสีในกรอบ)
      final gap = sampleSide / 2 + 4;
      final outer = r - 10;
      if (outer > gap + 4) {
        for (final d in [
          const Offset(1, 0),
          const Offset(-1, 0),
          const Offset(0, 1),
          const Offset(0, -1),
        ]) {
          final a = c + d * gap;
          final b = c + d * outer;
          canvas
            ..drawLine(
              a,
              b,
              Paint()
                ..strokeWidth = 4
                ..color = light,
            )
            ..drawLine(
              a,
              b,
              Paint()
                ..strokeWidth = 1.5
                ..color = dark,
            );
        }
      }
      // กรอบกลวง 2 ชั้น (สว่าง + มืด) เห็นได้บนภาพทุกสี ไม่บังสีตรงกลาง
      final box = Rect.fromCenter(
        center: c,
        width: sampleSide,
        height: sampleSide,
      );
      canvas
        ..drawRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = light,
        )
        ..drawRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = dark,
        );
    }
  }

  @override
  bool shouldRepaint(CrosshairPainter oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.dark != dark ||
      oldDelegate.sampleMarker != sampleMarker ||
      oldDelegate.sampleSide != sampleSide;
}

/// ข้อมูลโหมดสีสดที่หน้ากล้องส่งให้ภาพสด
class _LiveProps {
  const _LiveProps({
    required this.controller,
    required this.enabled,
    required this.onToggle,
    required this.onSpeak,
    required this.onSampleSize,
    required this.light,
    required this.onLight,
  });

  final LiveColorController controller;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final VoidCallback onSpeak;
  final ValueChanged<LiveSampleSize> onSampleSize;
  final LightType light;
  final VoidCallback onLight;
}

/// ข้อความเมื่อเครื่องใช้สีสดไม่ได้ (ใช้ได้ = ไม่แสดงอะไร)
class _LiveUnavailableSlot extends StatelessWidget {
  const _LiveUnavailableSlot({required this.live});

  final _LiveProps live;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LiveColorState>(
      valueListenable: live.controller,
      builder: (context, state, _) =>
          state.status == LiveColorStatus.unavailable
          ? const Padding(
              padding: EdgeInsets.only(top: 8),
              child: _LiveUnavailableNote(),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// ตำแหน่งของป้ายสีสด: ใต้เป้าเล็ง เหนือแถบซูม/ปุ่มถ่าย
class _LiveColorBannerSlot extends StatelessWidget {
  const _LiveColorBannerSlot({required this.live, required this.busy});

  final _LiveProps live;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    if (!live.enabled || busy) return const SizedBox.shrink();
    return ValueListenableBuilder<LiveColorState>(
      valueListenable: live.controller,
      builder: (context, state, _) {
        if (state.status == LiveColorStatus.unavailable) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.mixed) ...[
                const _LiveMixedHint(),
                const SizedBox(height: 8),
              ],
              _LiveColorBanner(match: state.match, onSpeak: live.onSpeak),
            ],
          ),
        );
      },
    );
  }
}

/// ป้ายลอยบอกสีของจุดเล็ง: ตัวอย่างสีที่วัดได้ + ColorSym + ชื่อสี + ไอคอนลำโพง
/// แตะเพื่อฟังชื่อสี (เป็น semantics node เดียว ไม่ใช้ liveRegion
/// เพื่อไม่ให้โปรแกรมอ่านหน้าจอพูดทุกครั้งที่สีเปลี่ยน)
class _LiveColorBanner extends StatelessWidget {
  const _LiveColorBanner({required this.match, required this.onSpeak});

  final ColorMatch? match;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final match = this.match;
    final name = match == null
        ? null
        : ColorNameLabel.nameOf(
            l10n,
            match.reference,
            approximate: match.isApproximate,
          );
    final style = text.titleMedium?.copyWith(
      color: t.textPrimary,
      fontWeight: FontWeight.w700,
    );

    final Widget content;
    if (match == null) {
      content = Row(
        key: const ValueKey('searching'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.colorize, color: t.textPrimary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              l10n.liveColorSearching,
              key: const Key('liveColorSearching'),
              style: text.bodyMedium?.copyWith(color: t.textPrimary),
            ),
          ),
        ],
      );
    } else {
      final rgb = match.rgb;
      content = Row(
        key: ValueKey('${match.reference.id}|${match.isApproximate}'),
        mainAxisSize: MainAxisSize.min,
        children: [
          // ค่าสีจริงที่วัดได้ (ข้อยกเว้นของกฎห้าม hardcode สี) มีชื่อสีกำกับเสมอ
          Container(
            key: const Key('liveColorSwatch'),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: Color.fromARGB(255, rgb.r, rgb.g, rgb.b),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.border, width: 1.5),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: ColorNameLabel.match(
              match,
              key: const Key('liveColorLabel'),
              textKey: const Key('liveColorName'),
              style: style,
              // ใหญ่กว่าปกติ เพราะดูขณะถือกล้องเล็ง
              symbolSize: MediaQuery.textScalerOf(context).scale(
                (style?.fontSize ?? 16) * 2.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.volume_up, color: t.textPrimary),
        ],
      );
    }

    return Semantics(
      key: const Key('liveColorBanner'),
      container: true,
      button: match != null,
      label: name == null
          ? l10n.liveColorSearchingSemantics
          : l10n.liveColorSemantics(name),
      onTap: match == null ? null : onSpeak,
      excludeSemantics: true,
      child: Material(
        color: t.surface.withValues(alpha: 0.94),
        shape: StadiumBorder(side: BorderSide(color: t.border, width: 1.5)),
        child: InkWell(
          key: const Key('liveColorTap'),
          customBorder: const StadiumBorder(),
          onTap: match == null ? null : onSpeak,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: AnimatedSwitcher(
                // ลดการเคลื่อนไหว: เปลี่ยนทันทีไม่มี transition
                duration: Motion.of(context, Motion.fast),
                switchInCurve: Motion.enter,
                switchOutCurve: Motion.exit,
                layoutBuilder: (current, previous) => Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [...previous, ?current],
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ปุ่มเปิด/ปิดโหมดสีสดข้างชัตเตอร์ ป้ายบอก เปิด/ปิด (ไม่สื่อด้วยสีอย่างเดียว)
/// ซ่อนถ้าเครื่องใช้สีสดไม่ได้
class _LiveToggle extends StatelessWidget {
  const _LiveToggle({required this.live, required this.busy});

  final _LiveProps live;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<LiveColorState>(
      valueListenable: live.controller,
      builder: (context, state, _) {
        if (state.status == LiveColorStatus.unavailable) {
          return const SizedBox.shrink();
        }
        final on = live.enabled;
        final onTap = busy
            ? null
            : () {
                HapticFeedback.selectionClick();
                live.onToggle(!on);
              };
        return Semantics(
          key: const Key('liveColorSwitch'),
          container: true,
          button: true,
          toggled: on,
          enabled: !busy,
          label: l10n.liveColorSwitchLabel,
          onTap: onTap,
          excludeSemantics: true,
          child: _LabeledIconButton(
            icon: Icons.colorize,
            label: on ? l10n.liveColorOn : l10n.liveColorOff,
            selected: on,
            onPressed: onTap,
          ),
        );
      },
    );
  }
}

/// คำแนะนำเมื่อกรอบวัดปนหลายสี (ไอคอน + ข้อความ ไม่สื่อด้วยสีอย่างเดียว)
/// โปรแกรมอ่านหน้าจอได้ยินผ่านการประกาศที่เว้นระยะแล้ว จึงไม่ใช้ liveRegion ซ้ำ
class _LiveMixedHint extends StatelessWidget {
  const _LiveMixedHint();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    return Container(
      key: const Key('liveMixedHint'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: t.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
        border: Border.all(color: t.border, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.center_focus_weak, color: t.textPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.liveMixedHint,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: t.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// ปุ่มเลือกชนิดแสง บอกแสงที่ใช้อยู่ตลอดเวลา
class _LightButton extends StatelessWidget {
  const _LightButton({required this.live});

  final _LiveProps live;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = lightName(l10n, live.light);
    return ValueListenableBuilder<LiveColorState>(
      valueListenable: live.controller,
      builder: (context, state, button) =>
          state.status == LiveColorStatus.unavailable
          ? const SizedBox.shrink()
          : button!,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _PillButton(
          key: const Key('liveLightButton'),
          icon: lightIcon(live.light),
          label: l10n.lightButton(name),
          semanticsLabel: l10n.lightButtonSemantics(name),
          onTap: live.onLight,
        ),
      ),
    );
  }
}

/// ปุ่มกลับกลางจอ (เมื่อย้ายจุดแล้ว) + ตัวเลือกขนาดกรอบ เล็ก/กลาง/ใหญ่
class _LiveTargetControls extends StatelessWidget {
  const _LiveTargetControls({
    required this.live,
    required this.showSizes,
    required this.onReset,
  });

  /// แสดงตัวเลือกขนาดกรอบ (เปิดจากปุ่มแถบบน)
  final bool showSizes;

  final _LiveProps live;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = live.controller;
    return ValueListenableBuilder<LiveColorState>(
      valueListenable: c,
      builder: (context, state, _) {
        if (state.status == LiveColorStatus.unavailable ||
            (c.isCentered && !showSizes)) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!c.isCentered)
                _PillButton(
                  key: const Key('liveTargetReset'),
                  icon: Icons.filter_center_focus,
                  label: l10n.liveTargetReset,
                  semanticsLabel: l10n.liveTargetResetSemantics,
                  onTap: onReset,
                ),
              if (showSizes)
                _SampleSizeSelector(
                  value: c.sampleSize,
                  onChanged: live.onSampleSize,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// เลือกขนาดกรอบ: ปุ่มข้อความ 3 ปุ่ม ปุ่มที่เลือกมีไอคอนเครื่องหมายถูก + ขอบหนา
/// (ไม่สื่อด้วยสีอย่างเดียว) และ semantics บอกว่าเลือกอยู่
class _SampleSizeSelector extends StatelessWidget {
  const _SampleSizeSelector({required this.value, required this.onChanged});

  final LiveSampleSize value;
  final ValueChanged<LiveSampleSize> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    String name(LiveSampleSize s) => switch (s) {
      LiveSampleSize.small => l10n.liveSampleSizeSmall,
      LiveSampleSize.medium => l10n.liveSampleSizeMedium,
      LiveSampleSize.large => l10n.liveSampleSizeLarge,
    };
    return Wrap(
      key: const Key('liveSampleSize'),
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.end,
      children: [
        for (final size in LiveSampleSize.values)
          Semantics(
            button: true,
            selected: size == value,
            inMutuallyExclusiveGroup: true,
            label: l10n.liveSampleSizeSemantics(name(size)),
            onTap: size == value ? null : () => onChanged(size),
            excludeSemantics: true,
            child: Material(
              color: t.surface.withValues(alpha: 0.94),
              shape: StadiumBorder(
                side: size == value
                    ? BorderSide(color: t.focus, width: 3)
                    : BorderSide(color: t.border, width: 1.5),
              ),
              child: InkWell(
                key: Key('liveSampleSize_${size.name}'),
                customBorder: const StadiumBorder(),
                onTap: size == value
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        onChanged(size);
                      },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          size == value ? Icons.check : Icons.crop_free,
                          color: t.textPrimary,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          name(size),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: t.textPrimary,
                                fontWeight: size == value
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// ปุ่มทรงแคปซูลบนภาพสด (ไอคอน + ข้อความ สูงอย่างน้อย 48)
class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: t.surface.withValues(alpha: 0.94),
        shape: StadiumBorder(side: BorderSide(color: t.border, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: t.textPrimary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ข้อความสั้น ๆ เมื่อเครื่องใช้สีสดไม่ได้ (ไม่บังการถ่ายภาพ)
class _LiveUnavailableNote extends StatelessWidget {
  const _LiveUnavailableNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    return Container(
      key: const Key('liveColorUnavailable'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: t.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: t.textPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.liveColorUnavailable,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: t.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// เปิดอยู่หรือไม่ (null = ไม่ใช่ปุ่มเปิด/ปิด) เปิดแล้วมีขอบหนา
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface.withValues(alpha: 0.8),
      shape: CircleBorder(
        side: selected ?? false
            ? BorderSide(color: t.textPrimary, width: 2)
            : BorderSide.none,
      ),
      child: IconButton(
        icon: Icon(icon, color: onPressed == null ? t.disabled : t.textPrimary),
        isSelected: selected,
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}

class _LabeledIconButton extends StatelessWidget {
  const _LabeledIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = onPressed == null ? t.disabled : t.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(context.appStyle.panelRadius),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? t.focus : t.border,
                      width: selected ? 3 : 1.5,
                    ),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// หน้าข้อความ (ขอสิทธิ์/ไม่มีกล้อง) ที่ยังมีปุ่มเลือกจากแกลเลอรีเสมอ
class _MessageView extends StatelessWidget {
  const _MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
    required this.onGallery,
    required this.decodeFailed,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;
  final VoidCallback onGallery;
  final bool decodeFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(icon, size: 64, color: t.primary),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Text(body, style: text.bodyLarge),
        if (decodeFailed) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.disabled_by_default, color: t.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.photoDecodeError,
                  style: text.bodyMedium?.copyWith(color: t.error),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        ...actions,
        const SizedBox(height: 12),
        AppButton(
          key: const Key('galleryFallbackButton'),
          label: l10n.captureGallery,
          icon: Icons.photo_library_outlined,
          expand: true,
          variant: AppButtonVariant.secondary,
          onPressed: onGallery,
        ),
      ],
    );
  }
}
