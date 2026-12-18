import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../api/online_ai_client.dart';
import '../device/network_status.dart';
import '../metrics/metrics_service.dart';
import '../storage/settings_store.dart';
import 'ai_mode.dart';

/// เหตุผลที่ใช้ผลออฟไลน์
enum OfflineReason {
  /// ผู้ใช้เลือกโหมดออฟไลน์
  userChoice,

  /// ยังไม่ได้ตั้งค่า AI proxy ในแอปรุ่นนี้
  notConfigured,

  /// ไม่มีการเชื่อมต่อเครือข่าย
  noNetwork,
}

/// ผลการตัดสินโหมดสำหรับการวิเคราะห์หนึ่งครั้ง
sealed class AiModeDecision {
  const AiModeDecision();
}

/// ใช้ผลออฟไลน์อย่างเดียว
class UseOffline extends AiModeDecision {
  const UseOffline(this.reason, {required this.requestedOnline});

  final OfflineReason reason;

  /// ผู้ใช้ตั้งโหมดออนไลน์ไว้ (ต่างจากโหมดอัตโนมัติที่สลับเองเงียบ ๆ)
  final bool requestedOnline;
}

/// ส่งภาพได้ แต่ต้องถามความยินยอมก่อน (ครั้งแรก)
class NeedsConsent extends AiModeDecision {
  const NeedsConsent();
}

/// ส่งภาพไปวิเคราะห์ออนไลน์ได้
class UseOnline extends AiModeDecision {
  const UseOnline();
}

/// ตัดสินโหมดจากการตั้งค่า (online/offline/auto) + สถานะเน็ต + ความยินยอม
class AiModeSelector {
  AiModeSelector(this._ref);

  final Ref _ref;

  Future<AiModeDecision> decide() async {
    final s = _ref.read(settingsProvider);
    final requestedOnline = s.aiMode == AiMode.online;
    if (s.aiMode == AiMode.offline) {
      return const UseOffline(OfflineReason.userChoice, requestedOnline: false);
    }
    if (!_ref.read(onlineAiConfigProvider).isConfigured) {
      return UseOffline(
        OfflineReason.notConfigured,
        requestedOnline: requestedOnline,
      );
    }
    final online = await _ref.read(networkStatusProvider).isOnline();
    if (!online) {
      return UseOffline(
        OfflineReason.noNetwork,
        requestedOnline: requestedOnline,
      );
    }
    if (!s.onlineImageConsent) return const NeedsConsent();
    return const UseOnline();
  }
}

final aiModeSelectorProvider = Provider<AiModeSelector>(AiModeSelector.new);

/// ชื่อฟีเจอร์ฝั่ง proxy ของแต่ละฟีเจอร์ในแอป
String onlineFeatureFor(String featureId) => switch (featureId) {
  'fashion' => 'fashion',
  'food' => 'food',
  'traffic' => 'traffic',
  _ => 'color',
};

/// ผลของการขอผลออนไลน์
sealed class OnlineOutcome {
  const OnlineOutcome();
}

class OnlineSucceeded extends OnlineOutcome {
  const OnlineSucceeded(this.result);

  final OnlineAiResult result;
}

class OnlineFailed extends OnlineOutcome {
  const OnlineFailed(this.error);

  final OnlineAiError error;
}

/// เรียก AI proxy แบบมีเวลาจำกัด ล้มเหลวทุกแบบคืน [OnlineFailed] (ไม่โยนต่อ)
/// และบันทึกเวลาและ error_code ใน ai_processing_logs (เมื่อเปิดสถิติ)
class OnlineAnalysisService {
  OnlineAnalysisService(this._ref);

  final Ref _ref;

  Future<OnlineOutcome> run({
    required String featureId,
    required img.Image image,
    required String language,
  }) async {
    final sw = Stopwatch()..start();
    OnlineOutcome outcome;
    try {
      final jpeg = prepareOnlineJpeg(image);
      final result = await _ref
          .read(onlineAiClientProvider)
          .analyze(
            jpeg: jpeg,
            feature: onlineFeatureFor(featureId),
            language: language,
          )
          .timeout(onlineAiTimeout);
      outcome = OnlineSucceeded(result);
    } on TimeoutException {
      outcome = const OnlineFailed(OnlineAiError.timeout);
    } on OnlineAiException catch (e) {
      outcome = OnlineFailed(e.error);
    } catch (_) {
      outcome = const OnlineFailed(OnlineAiError.serverError);
    }
    unawaited(
      _ref
          .read(metricsServiceProvider)
          .logAnalysis(
            feature: featureId,
            mode: AiMode.online.name,
            durationMs: sw.elapsedMilliseconds,
            success: outcome is OnlineSucceeded,
            errorCode: switch (outcome) {
              OnlineFailed(:final error) => error.code,
              _ => null,
            },
          ),
    );
    return outcome;
  }
}

final onlineAnalysisServiceProvider = Provider<OnlineAnalysisService>(
  OnlineAnalysisService.new,
);
