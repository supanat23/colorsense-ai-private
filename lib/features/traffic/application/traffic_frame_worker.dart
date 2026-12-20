import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../../core/ai/offline/live_frame.dart';
import 'lit_blob.dart';
import 'traffic_light_model.dart';
import 'traffic_signal_classifier.dart';

/// ผลวิเคราะห์เฟรมภาพสดหนึ่งเฟรมของการล็อกไฟจราจร (ส่งข้าม isolate ได้)
@immutable
class TrafficFrameAnalysis {
  const TrafficFrameAnalysis({
    required this.probabilities,
    required this.colorCheck,
    required this.uprightWidth,
    required this.uprightHeight,
    this.blob,
    this.workMicros = 0,
  });

  /// ความน่าจะเป็นของโมเดล ตามลำดับ [TrafficLightClass.values]
  final List<double> probabilities;

  /// ผลของตัววิเคราะห์สีเดิมในกรอบเล็งของเฟรมเดียวกัน
  final TrafficSignal colorCheck;

  /// ดวงไฟสีเดียวกับที่โมเดลให้คะแนนสูงสุด ถ้าหาเจออย่างมั่นใจ
  /// พิกัดเป็นสัดส่วนของภาพเต็มที่ตั้งตรงแล้ว ([LitBlob.cx], [LitBlob.cy])
  /// และรัศมีเป็นสัดส่วนของด้านสั้น (null = ไม่รู้ตำแหน่ง ห้ามเดา)
  final LitBlob? blob;

  /// ขนาดของเฟรมเต็มแบบตั้งตรง (ใช้แปลงพิกัดเป็นตำแหน่งบนจอ)
  final int uprightWidth;
  final int uprightHeight;

  /// เวลาที่ใช้วิเคราะห์ใน worker (ไมโครวินาที)
  final int workMicros;

  TrafficLightModelResult get model =>
      TrafficLightModelRunner.interpret(probabilities);
}

/// งานวิเคราะห์เฟรมของการล็อกไฟจราจร (ไม่มี UI ไม่ผูกกับ isolate ใด)
///
/// ใช้บัฟเฟอร์เดิมซ้ำทุกเฟรม: ตารางพิกัดของการย่อภาพ ภาพ RGB 224x224
/// อินพุตของโมเดล และภาพสำหรับตัววิเคราะห์สี (ไม่จองหน่วยความจำใหม่ต่อเฟรม)
class TrafficFrameProcessor {
  TrafficFrameProcessor(
    this.model, {
    this.classifier = const TrafficSignalClassifier(),
  });

  static const int size = TrafficLightModelRunner.inputSize;

  final TrafficLightModel model;
  final TrafficSignalClassifier classifier;
  final LiveSquareSampler _sampler = LiveSquareSampler(size);
  final Float32List _input = Float32List(size * size * 3);
  final img.Image _image = img.Image(width: size, height: size);

  /// วิเคราะห์ [frame] คืน null ถ้าเฟรมเสีย
  ///
  /// [aim] ขนาดกรอบเล็งของตัววิเคราะห์สี (สัดส่วนของด้านสั้น)
  /// [sourceWidth]/[sourceHeight] ขนาดเฟรมเต็มก่อนตัด (เมื่อ [frame] เป็นส่วนกลางที่ตัดมา)
  TrafficFrameAnalysis? process(
    LiveFrame frame, {
    double aim = TrafficSignalClassifier.aimFraction,
    int? sourceWidth,
    int? sourceHeight,
  }) {
    final sw = Stopwatch()..start();
    if (!_sampler.sample(frame)) return null;
    final rgb = _sampler.rgb;
    TrafficLightModelRunner.normalizeInto(rgb, _input);
    final probabilities = model.predict(_input);
    final result = TrafficLightModelRunner.interpret(probabilities);

    _image.buffer.asUint8List().setAll(0, rgb);
    final check = classifier.classify(_image, aim: aim).signal;

    final w = sourceWidth ?? frame.width;
    final h = sourceHeight ?? frame.height;
    final rotated = frame.rotation % 180 != 0;
    final uw = rotated ? h : w;
    final uh = rotated ? w : h;

    LitBlob? blob;
    final target = switch (result.top) {
      TrafficLightClass.red => TrafficSignal.red,
      TrafficLightClass.yellow => TrafficSignal.yellow,
      TrafficLightClass.green => TrafficSignal.green,
      TrafficLightClass.noLight => null,
    };
    if (target != null) {
      final found = findLitBlob(rgb, size, target);
      if (found != null) {
        // จากสัดส่วนของจัตุรัสกลางภาพ เป็นสัดส่วนของภาพเต็มที่ตั้งตรง
        final side = uw < uh ? uw : uh;
        blob = LitBlob(
          signal: found.signal,
          cx: ((uw - side) / 2 + found.cx * side) / uw,
          cy: ((uh - side) / 2 + found.cy * side) / uh,
          radius: found.radius,
          share: found.share,
          cells: found.cells,
        );
      }
    }
    return TrafficFrameAnalysis(
      probabilities: List<double>.unmodifiable(probabilities),
      colorCheck: check,
      uprightWidth: uw,
      uprightHeight: uh,
      blob: blob,
      workMicros: sw.elapsedMicroseconds,
    );
  }
}

/// ตัววิเคราะห์เฟรมที่ตัวควบคุมการล็อกเรียกใช้
abstract interface class TrafficFrameAnalyzer {
  /// วิเคราะห์ [frame] (คัดลอกสิ่งที่ต้องใช้ทันทีก่อนคืนค่า เพราะเฟรมใช้ได้
  /// เฉพาะใน callback ของกล้อง) คืน null เมื่อเฟรมเสีย หรือถูกทิ้งเพราะ
  /// เฟรมก่อนยังไม่เสร็จ (ไม่ต่อคิว)
  Future<TrafficFrameAnalysis?> analyze(LiveFrame frame, {double aim});

  /// เวลาที่เธรดหลักใช้ในการส่งเฟรมล่าสุด (ไมโครวินาที ใช้วัดผล)
  int get lastSubmitMicros;

  Future<void> close();
}

/// วิเคราะห์บน isolate ที่เรียก (เทสต์ หรือสำรองเมื่อเปิด worker ไม่ได้)
/// ทำงานจบในตัว ผลจึงพร้อมทันที ([SynchronousFuture])
class InlineTrafficFrameAnalyzer implements TrafficFrameAnalyzer {
  InlineTrafficFrameAnalyzer(TrafficLightModel model)
    : _processor = TrafficFrameProcessor(model);

  final TrafficFrameProcessor _processor;

  @override
  int lastSubmitMicros = 0;

  @override
  Future<TrafficFrameAnalysis?> analyze(
    LiveFrame frame, {
    double aim = TrafficSignalClassifier.aimFraction,
  }) {
    final sw = Stopwatch()..start();
    TrafficFrameAnalysis? result;
    try {
      result = _processor.process(frame, aim: aim);
    } on Object {
      result = null;
    }
    lastSubmitMicros = sw.elapsedMicroseconds;
    return SynchronousFuture(result);
  }

  /// โมเดลเป็นของผู้สร้าง (เช่น provider) จึงไม่ปิดที่นี่
  @override
  Future<void> close() async {}
}

/// วิเคราะห์บน worker isolate ที่อยู่ตลอดอายุของหน้ากล้อง
///
/// - worker สร้างโมเดลของตัวเองครั้งเดียว และใช้บัฟเฟอร์เดิมซ้ำทุกเฟรม
/// - เธรดหลักทำแค่คัดลอกจัตุรัสกลางภาพ ([LiveFramePacket]) แล้วส่งไป
/// - รับทีละเฟรม: ระหว่างที่ worker ยังทำเฟรมก่อน เฟรมใหม่ถูกทิ้งทันที (ไม่ต่อคิว)
class IsolateTrafficFrameAnalyzer implements TrafficFrameAnalyzer {
  IsolateTrafficFrameAnalyzer._(this._port, this._inbox, this._subscription);

  final SendPort _port;
  final ReceivePort _inbox;
  final StreamSubscription<Object?> _subscription;
  Completer<TrafficFrameAnalysis?>? _pending;
  int _nextId = 0;
  bool _closed = false;

  @override
  int lastSubmitMicros = 0;

  /// เปิด worker [createModel] ถูกเรียกใน worker และต้องส่งข้าม isolate ได้
  /// (เช่น closure ที่จับแค่ไบต์ของโมเดล) โยน exception ถ้าเปิด worker
  /// หรือสร้างโมเดลไม่ได้
  static Future<IsolateTrafficFrameAnalyzer> spawn(
    TrafficLightModel Function() createModel,
  ) async {
    final inbox = ReceivePort();
    final ready = Completer<Object?>();
    IsolateTrafficFrameAnalyzer? analyzer;
    final subscription = inbox.listen((message) {
      if (!ready.isCompleted) {
        ready.complete(message);
      } else {
        analyzer?._onMessage(message);
      }
    });
    try {
      await Isolate.spawn(
        _workerMain,
        (inbox.sendPort, createModel),
        debugName: 'traffic-frame-worker',
        // worker จบ (ปกติหรือ crash): ได้ null ทางช่องเดียวกัน
        onExit: inbox.sendPort,
      );
    } on Object {
      await subscription.cancel();
      inbox.close();
      rethrow;
    }
    // ข้อความแรก: SendPort ของ worker หรือข้อความผิดพลาด
    final first = await ready.future;
    if (first is! SendPort) {
      await subscription.cancel();
      inbox.close();
      throw StateError('traffic frame worker failed: $first');
    }
    return analyzer = IsolateTrafficFrameAnalyzer._(first, inbox, subscription);
  }

  /// worker ยังทำเฟรมก่อนอยู่
  bool get busy => _pending != null;

  @override
  Future<TrafficFrameAnalysis?> analyze(
    LiveFrame frame, {
    double aim = TrafficSignalClassifier.aimFraction,
  }) {
    if (_closed || _pending != null) return SynchronousFuture(null);
    final sw = Stopwatch()..start();
    final packet = LiveFramePacket.centerSquare(frame);
    if (packet == null) return SynchronousFuture(null);
    final completer = Completer<TrafficFrameAnalysis?>();
    _pending = completer;
    _port.send((++_nextId, packet, aim));
    lastSubmitMicros = sw.elapsedMicroseconds;
    return completer.future;
  }

  void _onMessage(Object? message) {
    final pending = _pending;
    if (message case (int _, final TrafficFrameAnalysis? result)) {
      _pending = null;
      pending?.complete(result);
    } else if (message == null) {
      // worker จบไปแล้ว: ปิดตัวเอง เฟรมถัดไปจะถูกทิ้ง
      _closed = true;
      _pending = null;
      pending?.complete(null);
    }
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    // worker ปิดโมเดลแล้วจบเอง (ไม่ kill เพื่อให้คืนหน่วยความจำของโมเดล)
    _port.send(null);
    final pending = _pending;
    _pending = null;
    pending?.complete(null);
    await _subscription.cancel();
    _inbox.close();
  }
}

void _workerMain((SendPort, TrafficLightModel Function()) args) {
  final (out, createModel) = args;
  final TrafficFrameProcessor processor;
  try {
    processor = TrafficFrameProcessor(createModel());
  } on Object catch (e) {
    out.send('$e');
    return;
  }
  final commands = ReceivePort();
  out.send(commands.sendPort);
  commands.listen((message) {
    if (message == null) {
      processor.model.close();
      commands.close();
      return;
    }
    if (message case (
      final int id,
      final LiveFramePacket packet,
      final double aim,
    )) {
      TrafficFrameAnalysis? result;
      try {
        result = processor.process(
          packet.open(),
          aim: aim,
          sourceWidth: packet.sourceWidth,
          sourceHeight: packet.sourceHeight,
        );
      } on Object {
        result = null;
      }
      out.send((id, result));
    }
  });
}

/// สร้างโมเดล LiteRT จากไบต์ (closure จับเฉพาะไบต์ ส่งไปสร้างใน worker ได้)
TrafficLightModel Function() liteRtModelFactory(Uint8List bytes) =>
    () => LiteRtTrafficLightModel.fromBuffer(bytes);

/// สร้างตัววิเคราะห์เฟรมให้การล็อกสด (เรียกครั้งเดียวต่อหน้ากล้อง ผู้เรียกเป็นผู้ปิด)
typedef TrafficFrameAnalyzerFactory = Future<TrafficFrameAnalyzer?> Function();

/// ค่าเริ่มต้น: worker isolate ที่โหลดโมเดลของตัวเอง ถ้าเปิด worker ไม่ได้
/// ใช้โมเดลบน isolate หลักแทน ถ้าโหลดโมเดลไม่ได้เลย คืน null (ฟีเจอร์ใช้ไม่ได้)
final trafficFrameAnalyzerFactoryProvider =
    Provider<TrafficFrameAnalyzerFactory>((ref) {
      return () async {
        try {
          final data = await rootBundle.load(trafficLightModelAsset);
          final bytes = Uint8List.fromList(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
          return await IsolateTrafficFrameAnalyzer.spawn(
            liteRtModelFactory(bytes),
          );
        } on Object catch (e) {
          debugPrint('traffic frame worker unavailable: $e');
        }
        final model = await ref.read(trafficLightModelProvider.future);
        return model == null ? null : InlineTrafficFrameAnalyzer(model);
      };
    });
