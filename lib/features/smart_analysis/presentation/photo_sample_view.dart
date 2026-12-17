import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/pixel_sampler.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';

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

/// ภาพนิ่งที่ผู้ใช้แตะเลือกจุดวัดสีได้ (ค่าเริ่มต้นคือจุดกลาง)
///
/// ตอนนี้แสดงเฉพาะ RGB ที่วัดได้ การตั้งชื่อสีอยู่ใน Phase 5
class PhotoSampleView extends StatefulWidget {
  const PhotoSampleView({
    super.key,
    required this.bytes,
    required this.image,
    required this.onRetake,
    required this.onPickAnother,
  });

  /// ไฟล์ภาพต้นฉบับ (ใช้แสดงผล Flutter หมุนตาม EXIF ให้เอง)
  final Uint8List bytes;

  /// ภาพที่ถอดรหัสและหมุนตาม EXIF แล้ว (ใช้วัดสี)
  final img.Image image;
  final VoidCallback onRetake;
  final VoidCallback onPickAnother;

  @override
  State<PhotoSampleView> createState() => _PhotoSampleViewState();
}

class _PhotoSampleViewState extends State<PhotoSampleView> {
  Offset _point = const Offset(0.5, 0.5);
  late RgbSample _sample = _measure(_point);

  RgbSample _measure(Offset p) => samplePatchAt(widget.image, p.dx, p.dy);

  @override
  void didUpdateWidget(PhotoSampleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.image, widget.image)) {
      _point = const Offset(0.5, 0.5);
      _sample = _measure(_point);
    }
  }

  void _select(Offset fraction) => setState(() {
        _point = fraction;
        _sample = _measure(fraction);
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final imageSize = Size(
      widget.image.width.toDouble(),
      widget.image.height.toDouble(),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoTitle)),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final box = constraints.biggest;
                final rect = containRect(box, imageSize);
                final marker = Offset(
                  rect.left + _point.dx * rect.width,
                  rect.top + _point.dy * rect.height,
                );
                return GestureDetector(
                  key: const Key('photoTapArea'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) {
                    final f = tapToImageFraction(d.localPosition, box, imageSize);
                    if (f != null) _select(f);
                  },
                  child: Stack(
                    children: [
                      Positioned.fromRect(
                        rect: rect,
                        child: Semantics(
                          image: true,
                          label: l10n.photoTapHint,
                          child: Image.memory(
                            widget.bytes,
                            fit: BoxFit.fill,
                            gaplessPlayback: true,
                          ),
                        ),
                      ),
                      Positioned(
                        left: marker.dx - 18,
                        top: marker.dy - 18,
                        child: IgnorePointer(
                          child: Container(
                            key: const Key('sampleMarker'),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: t.surface, width: 5),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: t.textPrimary, width: 2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.45,
            ),
            child: Material(
              color: t.surface,
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.touch_app_outlined, color: t.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.photoTapHint,
                              style: text.bodyMedium?.copyWith(color: t.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        label: l10n.photoRgb(_sample.r, _sample.g, _sample.b),
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            // ช่องสีแสดงค่าจริงที่วัดได้ (ข้อยกเว้นของกฎห้าม hardcode สี)
                            Container(
                              key: const Key('measuredSwatch'),
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Color.fromARGB(255, _sample.r, _sample.g, _sample.b),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border, width: 1.5),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l10n.photoMeasured, style: text.labelLarge),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.photoRgb(_sample.r, _sample.g, _sample.b),
                                    key: const Key('rgbText'),
                                    style: text.titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          AppButton(
                            key: const Key('retakeButton'),
                            label: l10n.photoRetake,
                            icon: Icons.photo_camera_outlined,
                            onPressed: widget.onRetake,
                          ),
                          AppButton(
                            key: const Key('pickAnotherButton'),
                            label: l10n.photoPickAnother,
                            icon: Icons.photo_library_outlined,
                            variant: AppButtonVariant.secondary,
                            onPressed: widget.onPickAnother,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
