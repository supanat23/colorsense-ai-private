import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show Uint8List;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/ai/offline/pixel_sampler.dart';

/// ถอดรหัสภาพ + หมุนตาม EXIF ใน isolate แยก (ภาพกล้องใหญ่ ใช้เวลานาน)
typedef ImageDecoder = Future<img.Image?> Function(Uint8List bytes);

final imageDecoderProvider = Provider<ImageDecoder>(
  (ref) => (bytes) => compute(decodeOriented, bytes),
);
