import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../ai/ai_mode_selector.dart';
import '../api/online_ai_client.dart';
import '../navigation/feature_module.dart';
import '../navigation/feature_registry.dart';
import '../storage/settings_store.dart';
import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';
import 'online_consent_page.dart';
import 'status_badge.dart';
import '../ui/skeleton.dart';

/// สถานะของส่วนผลออนไลน์
sealed class _InsightState {
  const _InsightState();
}

class _Idle extends _InsightState {
  const _Idle();
}

class _Loading extends _InsightState {
  const _Loading();
}

class _Online extends _InsightState {
  const _Online(this.result);

  final OnlineAiResult result;
}

/// ใช้ผลออฟไลน์ พร้อมข้อความเหตุผล (null = ผู้ใช้เลือกออฟไลน์เอง ไม่ต้องแสดงป้าย)
class _Offline extends _InsightState {
  const _Offline(this.reason, {this.warn = false});

  final String Function(AppLocalizations l10n)? reason;
  final bool warn;
}

/// ส่วนเสริมใต้ผลวิเคราะห์ในเครื่อง: ขอผลจาก Online AI ตามโหมดที่ตั้งไว้
///
/// - ผลในเครื่อง (สี HEX/RGB) แสดงไปก่อนเสมอ ส่วนนี้เสริมชนิดวัตถุและคำอธิบาย
/// - ครั้งแรกที่จะส่งภาพ ถามความยินยอมด้วย [OnlineConsentPage]
/// - ล้มเหลวทุกแบบ (หมดเวลา ไม่มีเน็ต server error JSON ผิด) แสดงป้าย "ผลออฟไลน์"
/// - ฟีเจอร์ที่ออฟไลน์ได้ไม่เต็มที่ แสดงข้อจำกัดจาก [OfflineSupport] ของ module
class OnlineInsightSection extends ConsumerStatefulWidget {
  const OnlineInsightSection({
    super.key,
    required this.featureId,
    required this.image,
  });

  /// id ของ FeatureModule (smart_analysis / fashion / food / traffic)
  final String featureId;

  /// ภาพที่ถอดรหัสแล้ว (ส่งสำเนาที่ย่อแล้วเท่านั้น ไม่แก้ต้นฉบับ)
  final img.Image image;

  @override
  ConsumerState<OnlineInsightSection> createState() =>
      _OnlineInsightSectionState();
}

class _OnlineInsightSectionState extends ConsumerState<OnlineInsightSection> {
  _InsightState _state = const _Idle();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didUpdateWidget(OnlineInsightSection old) {
    super.didUpdateWidget(old);
    if (!identical(old.image, widget.image)) {
      _state = const _Idle();
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  void _set(_InsightState s) {
    if (mounted) setState(() => _state = s);
  }

  Future<void> _start() async {
    if (!mounted) return;
    final image = widget.image;
    final language = AppLocalizations.of(context).localeName;
    var decision = await ref.read(aiModeSelectorProvider).decide();
    if (!mounted) return;

    if (decision is NeedsConsent) {
      final allow = await showOnlineConsentPage(context);
      await ref.read(settingsProvider.notifier).setOnlineImageConsent(allow);
      if (!mounted) return;
      if (!allow) {
        _set(_Offline((l) => l.offlineReasonDeclined));
        return;
      }
      decision = const UseOnline();
    }

    switch (decision) {
      case UseOffline(:final reason, :final requestedOnline):
        _set(
          _Offline(switch (reason) {
            OfflineReason.userChoice => null,
            OfflineReason.notConfigured => (l) => l.offlineReasonNotConfigured,
            OfflineReason.noNetwork => (l) => l.offlineReasonNoNetwork,
          }, warn: requestedOnline),
        );
      case NeedsConsent():
        break;
      case UseOnline():
        _set(const _Loading());
        final outcome = await ref
            .read(onlineAnalysisServiceProvider)
            .run(
              featureId: widget.featureId,
              image: image,
              language: language,
            );
        // ผู้ใช้เลือกภาพอื่นไปแล้ว ผลนี้เป็นของภาพเก่า
        if (!mounted || !identical(image, widget.image)) return;
        _set(switch (outcome) {
          OnlineSucceeded(:final result) => _Online(result),
          OnlineFailed(:final error) => _Offline(
            (l) => offlineReasonText(l, error),
            warn: true,
          ),
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final limitation = _limitation(l10n);

    final children = <Widget>[
      switch (_state) {
        _Idle() => const SizedBox.shrink(),
        _Loading() => Column(
          key: const Key('onlineLoading'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ข้อความ + ไอคอนบอกว่ากำลังรอ แล้วโครงการ์ดผลแทนวงหมุน
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(Icons.cloud_sync_outlined, color: t.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l10n.onlineLoading, style: text.bodyLarge),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const SkeletonBlock(lines: 3, leading: true),
          ],
        ),
        _Online(:final result) => _OnlineCard(result: result),
        _Offline(reason: null) => const SizedBox.shrink(),
        _Offline(:final reason?, :final warn) => Column(
          key: const Key('offlineResult'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(
              kind: warn ? StatusKind.warning : StatusKind.info,
              label: l10n.offlineBadge,
            ),
            const SizedBox(height: 6),
            Text(
              reason(l10n),
              style: text.bodyMedium?.copyWith(color: t.textSecondary),
            ),
          ],
        ),
      },
      if (limitation != null && _state is! _Online && _state is! _Loading)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            key: const Key('offlineLimitation'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.wifi_off, size: 20, color: t.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  limitation,
                  style: text.bodyMedium?.copyWith(color: t.textSecondary),
                ),
              ),
            ],
          ),
        ),
    ];
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  /// ข้อจำกัดเมื่อใช้งานออฟไลน์ (จาก OfflineSupport ของ module)
  String? _limitation(AppLocalizations l10n) {
    final support = ref
        .read(featureRegistryProvider)
        .byId(widget.featureId)
        ?.offlineSupport;
    if (support == null || support.level == OfflineLevel.full) return null;
    return support.limitation?.call(l10n);
  }
}

/// ข้อความเหตุผลที่ใช้ผลออฟไลน์ ตามชนิดความผิดพลาด
String offlineReasonText(AppLocalizations l10n, OnlineAiError error) =>
    switch (error) {
      OnlineAiError.timeout => l10n.offlineReasonTimeout,
      OnlineAiError.noNetwork => l10n.offlineReasonNoNetwork,
      OnlineAiError.notConfigured => l10n.offlineReasonNotConfigured,
      OnlineAiError.rateLimited => l10n.offlineReasonRateLimited,
      OnlineAiError.invalidJson ||
      OnlineAiError.serverError ||
      OnlineAiError.unauthorized ||
      OnlineAiError.rejected => l10n.offlineReasonServer,
    };

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.result});

  final OnlineAiResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Container(
      key: const Key('onlineResult'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surfaceVariant,
        borderRadius: BorderRadius.circular(context.appStyle.largePanelRadius),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(kind: StatusKind.success, label: l10n.onlineBadge),
          const SizedBox(height: 12),
          Text(l10n.onlineObjectType, style: text.labelLarge),
          Text(result.objectType, style: text.titleLarge),
          Text(
            l10n.onlineConfidence((result.confidence * 100).round()),
            style: text.bodyMedium?.copyWith(color: t.textSecondary),
          ),
          if (result.explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(result.explanation, style: text.bodyLarge),
          ],
          if (result.labels.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final label in result.labels)
                  Chip(
                    label: Text(label),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: t.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.onlineSupplementNote,
                  style: text.bodySmall?.copyWith(color: t.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
