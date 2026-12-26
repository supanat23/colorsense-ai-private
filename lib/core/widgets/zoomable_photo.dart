import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/gestures.dart' show kDoubleTapSlop, kDoubleTapTimeout;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/color_tokens.dart';
import '../ui/motion.dart';
import '../vision/vision_simulation.dart';

/// ซูมต่ำสุด/สูงสุดของภาพนิ่ง
const double kPhotoMinZoom = 1;
const double kPhotoMaxZoom = 8;

/// ระดับซูมเมื่อแตะสองครั้งที่ภาพ (ขณะยังไม่ซูม)
const double kPhotoDoubleTapZoom = 3;

/// ถือว่า "ซูมอยู่" เมื่อสเกลเกินค่านี้ (กันค่าทศนิยมคลาดเล็กน้อย)
const double _zoomedEpsilon = 1.01;

/// แปลงจุดที่แตะบนกรอบแสดงภาพ เป็นพิกัดสัดส่วน 0..1 ของภาพ
///
/// ภาพแสดงแบบ [BoxFit.contain] กลางกรอบ คืน null ถ้าแตะนอกภาพ
Offset? tapToImageFraction(Offset local, Size box, Size image) {
  final rect = containRect(box, image);
  if (!rect.contains(local)) return null;
  return Offset(
    ((local.dx - rect.left) / rect.width).clamp(0.0, 1.0),
    ((local.dy - rect.top) / rect.height).clamp(0.0, 1.0),
  );
}

/// ตำแหน่งของภาพในกรอบเมื่อแสดงแบบ [BoxFit.contain] กึ่งกลาง
Rect containRect(Size box, Size image) {
  final fitted = applyBoxFit(BoxFit.contain, image, box).destination;
  return Alignment.center.inscribe(fitted, Offset.zero & box);
}

/// แปลงจุดบนจอ (พิกัดในกรอบ) ขณะซูม/เลื่อนด้วย [transform] เป็นสัดส่วน 0..1 ของภาพ
///
/// ย้อน matrix ของ [InteractiveViewer] ก่อน (เหมือน `toScene`) แล้วใช้
/// [tapToImageFraction] เดิม ภาพ [image] คือขนาดหลังหมุนตาม EXIF แล้ว
Offset? viewportToImageFraction(
  Offset viewport,
  Matrix4 transform,
  Size box,
  Size image,
) {
  final scene = MatrixUtils.transformPoint(
    Matrix4.inverted(transform),
    viewport,
  );
  return tapToImageFraction(scene, box, image);
}

/// matrix ซูมเป็น [scale] โดยให้จุดบนจอ [focal] ยังชี้ที่จุดเดิมของภาพ
///
/// ตัดค่าเลื่อนไม่ให้เห็นพื้นที่นอกกรอบ [box] (เหมือนขอบเขตของ InteractiveViewer)
Matrix4 zoomMatrixAt(Matrix4 current, Offset focal, double scale, Size box) {
  final s = scale.clamp(kPhotoMinZoom, kPhotoMaxZoom);
  final scene = MatrixUtils.transformPoint(Matrix4.inverted(current), focal);
  final tx = (focal.dx - s * scene.dx).clamp(box.width * (1 - s), 0.0);
  final ty = (focal.dy - s * scene.dy).clamp(box.height * (1 - s), 0.0);
  return Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(tx, ty, 0);
}

/// ตำแหน่งของภาพบนจอขณะซูม ส่งให้ [ZoomablePhoto.overlayBuilder]
@immutable
class PhotoViewport {
  const PhotoViewport({required this.imageRect, required this.scale});

  /// กรอบภาพบนจอ (ใหญ่ขึ้นตามซูม อาจเลยกรอบแสดงผล)
  final Rect imageRect;

  /// ระดับซูมปัจจุบัน (1 = ไม่ซูม)
  final double scale;

  /// จุดบนจอของพิกัดสัดส่วน [fraction] ของภาพ
  Offset at(Offset fraction) => Offset(
    imageRect.left + fraction.dx * imageRect.width,
    imageRect.top + fraction.dy * imageRect.height,
  );
}

typedef PhotoOverlayBuilder = List<Widget> Function(
  BuildContext context,
  PhotoViewport viewport,
);

/// ภาพนิ่งที่ซูม/เลื่อนดูใกล้ ๆ ได้ และแตะเลือกจุดได้ถูกพิกเซลแม้ขณะซูม
///
/// - บีบนิ้วซูม ลากเลื่อน แตะสองครั้งซูมเข้าที่จุดนั้น/ซูมออก (1×–8×)
/// - แตะครั้งเดียวเลือกจุดทันที (การลากหรือบีบนิ้วไม่นับเป็นการแตะ)
/// - ปุ่มซูมเข้า/ซูมออกสำหรับผู้ที่บีบนิ้วไม่ได้ ปุ่มรีเซ็ตแสดงเฉพาะตอนซูมอยู่
/// - เครื่องหมายต่าง ๆ วาดนอกภาพที่ซูม จึงมีขนาดบนจอคงที่ ([overlayBuilder])
/// - ไม่แก้พิกเซลภาพ: ซูมแค่การแสดงผล การวัดสีใช้ภาพต้นฉบับเสมอ
class ZoomablePhoto extends StatefulWidget {
  const ZoomablePhoto({
    super.key,
    required this.tapAreaKey,
    required this.bytes,
    required this.imageSize,
    required this.semanticLabel,
    required this.onSelect,
    required this.overlayBuilder,
    this.simulateVision = true,
  });

  /// key ของพื้นที่แตะ (ใช้ใน test และคงชื่อเดิมของแต่ละหน้า)
  final Key tapAreaKey;

  /// ไฟล์ภาพต้นฉบับ (Flutter หมุนตาม EXIF ให้เองตอนแสดง)
  final Uint8List bytes;

  /// ขนาดภาพหลังหมุนตาม EXIF (ตรงกับภาพที่ใช้วัดสี)
  final Size imageSize;
  final String semanticLabel;

  /// เลือกจุดใหม่: พิกัดสัดส่วน 0..1 ของภาพ
  final ValueChanged<Offset> onSelect;
  final PhotoOverlayBuilder overlayBuilder;

  /// แสดงภาพจำลองมุมมองตาบอดสีเมื่อเปิดไว้ในการตั้งค่า (false = สีจริงเสมอ)
  final bool simulateVision;

  @override
  State<ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<ZoomablePhoto>
    with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _anim = AnimationController(vsync: this)
    ..addListener(_onAnimate);
  Matrix4Tween? _tween;
  Size _box = Size.zero;

  /// แตะครั้งก่อน (รอดูว่าเป็นแตะสองครั้งหรือไม่)
  Offset? _lastTap;
  Timer? _doubleTapTimer;

  /// ระดับซูมที่บอกโปรแกรมอ่านหน้าจอ (เปลี่ยนเมื่อหยุดซูม ไม่ใช่ทุกเฟรม)
  double _settledScale = 1;

  double get _scale => _transform.value.getMaxScaleOnAxis();
  bool get _zoomed => _scale > _zoomedEpsilon;

  @override
  void didUpdateWidget(ZoomablePhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bytes, widget.bytes)) {
      // ภาพใหม่: เริ่มที่ทั้งภาพ
      _anim.stop();
      _transform.value = Matrix4.identity();
      _settledScale = 1;
    }
  }

  @override
  void dispose() {
    _doubleTapTimer?.cancel();
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _onAnimate() {
    final tween = _tween;
    if (tween == null) return;
    _transform.value = tween.transform(Motion.enter.transform(_anim.value));
  }

  /// ไปที่ [target] แบบนุ่มนวล หรือทันทีเมื่อผู้ใช้ขอลดการเคลื่อนไหว
  void _animateTo(Matrix4 target) {
    _anim.stop();
    final duration = Motion.of(context, Motion.medium);
    if (duration == Duration.zero) {
      _tween = null;
      _transform.value = target;
      _settle();
      return;
    }
    _tween = Matrix4Tween(begin: _transform.value.clone(), end: target);
    _anim
      ..duration = duration
      ..forward(from: 0).whenCompleteOrCancel(() {
        if (mounted) _settle();
      });
  }

  void _zoomTo(double scale, Offset focal) =>
      _animateTo(zoomMatrixAt(_transform.value, focal, scale, _box));

  void _zoomBy(double factor) {
    var target = _scale * factor;
    if (target < _zoomedEpsilon) target = 1;
    _zoomTo(target, _box.center(Offset.zero));
  }

  void _reset() => _animateTo(Matrix4.identity());

  /// หยุดซูมแล้ว: อัปเดตค่าที่อ่านออกเสียง (และประกาศบน iOS ที่ไม่มี liveRegion)
  void _settle() {
    final scale = double.parse(_scale.toStringAsFixed(1));
    if (scale == _settledScale) return;
    setState(() => _settledScale = scale);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      final l10n = AppLocalizations.of(context);
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          l10n.photoZoomLevel(_format(scale)),
          Directionality.of(context),
        ),
      );
    }
  }

  void _onTapUp(TapUpDetails d) {
    final p = d.localPosition;
    final last = _lastTap;
    if (last != null && (p - last).distance <= kDoubleTapSlop) {
      // แตะสองครั้ง: ซูมเข้าที่จุดนั้น หรือกลับไปทั้งภาพ
      _doubleTapTimer?.cancel();
      _lastTap = null;
      if (_zoomed) {
        _reset();
      } else {
        _zoomTo(kPhotoDoubleTapZoom, p);
      }
      return;
    }
    // แตะครั้งเดียว: เลือกจุดทันที (ไม่ต้องรอดูว่าจะแตะซ้ำหรือไม่)
    _lastTap = p;
    _doubleTapTimer?.cancel();
    _doubleTapTimer = Timer(kDoubleTapTimeout, () => _lastTap = null);
    final f = viewportToImageFraction(
      p,
      _transform.value,
      _box,
      widget.imageSize,
    );
    if (f != null) widget.onSelect(f);
  }

  static String _format(double scale) => scale.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        if (_box != box) {
          final hadBox = _box != Size.zero;
          _box = box;
          // ขนาดกรอบเปลี่ยน (เช่น หมุนจอ): matrix เดิมใช้ไม่ได้แล้ว
          if (hadBox) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _anim.stop();
              _transform.value = Matrix4.identity();
              _settle();
            });
          }
        }
        final rect = containRect(box, widget.imageSize);
        return GestureDetector(
          key: widget.tapAreaKey,
          behavior: HitTestBehavior.opaque,
          onTapUp: _onTapUp,
          child: ClipRect(
            child: Stack(
              children: [
                VisionSimulationView(
                  enabled: widget.simulateVision,
                  child: InteractiveViewer(
                    key: const Key('photoZoomViewer'),
                    transformationController: _transform,
                    minScale: kPhotoMinZoom,
                    maxScale: kPhotoMaxZoom,
                    onInteractionStart: (_) => _anim.stop(),
                    onInteractionEnd: (_) => _settle(),
                    child: SizedBox.fromSize(
                      size: box,
                      child: Stack(
                        children: [
                          Positioned.fromRect(
                            rect: rect,
                            child: Semantics(
                              image: true,
                              label: widget.semanticLabel,
                              hint: AppLocalizations.of(context).photoZoomHint,
                              child: Image.memory(
                                widget.bytes,
                                fit: BoxFit.fill,
                                gaplessPlayback: true,
                                // ซูมแล้วยังเห็นพิกเซลชัด ไม่เบลอจนเลือกจุดผิด
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: _transform,
                  builder: (context, _) {
                    final m = _transform.value;
                    final viewport = PhotoViewport(
                      imageRect: MatrixUtils.transformRect(m, rect),
                      scale: m.getMaxScaleOnAxis(),
                    );
                    return Stack(
                      children: [
                        ...widget.overlayBuilder(context, viewport),
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: _ZoomControls(
                            scale: viewport.scale,
                            settledScale: _settledScale,
                            format: _format,
                            onZoomIn: () => _zoomBy(2),
                            onZoomOut: () => _zoomBy(0.5),
                            onReset: _reset,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (widget.simulateVision)
                  const Positioned(
                    left: 8,
                    right: 8,
                    top: 8,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: VisionSimulationBadge(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ปุ่มซูมเข้า/ออก ป้ายระดับซูม และปุ่มรีเซ็ต (มุมล่างขวาของภาพ)
class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.scale,
    required this.settledScale,
    required this.format,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final double scale;
  final double settledScale;
  final String Function(double) format;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final zoomed = scale > _zoomedEpsilon;
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        if (zoomed)
          _ZoomButton(
            key: const Key('photoZoomReset'),
            icon: Icons.fit_screen_outlined,
            tooltip: l10n.photoZoomReset,
            onPressed: onReset,
          ),
        _ZoomButton(
          key: const Key('photoZoomOut'),
          icon: Icons.zoom_out,
          tooltip: l10n.photoZoomOut,
          onPressed: zoomed ? onZoomOut : null,
        ),
        Semantics(
          key: const Key('photoZoomLevel'),
          container: true,
          liveRegion: true,
          label: l10n.photoZoomLevel(format(settledScale)),
          excludeSemantics: true,
          child: Container(
            // ไม่ใช้ alignment: ป้ายต้องกว้างเท่าข้อความ ไม่ยืดเต็มแถว
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: t.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: t.border),
            ),
            child: Text(
              l10n.photoZoomValue(format(scale)),
              key: const Key('photoZoomValueText'),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: t.textPrimary, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        _ZoomButton(
          key: const Key('photoZoomIn'),
          icon: Icons.zoom_in,
          tooltip: l10n.photoZoomIn,
          onPressed: scale < kPhotoMaxZoom - 0.01 ? onZoomIn : null,
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface.withValues(alpha: 0.92),
      shape: CircleBorder(side: BorderSide(color: t.border)),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        icon: Icon(icon),
        color: t.textPrimary,
        disabledColor: t.disabled,
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onPressed,
      ),
    );
  }
}
