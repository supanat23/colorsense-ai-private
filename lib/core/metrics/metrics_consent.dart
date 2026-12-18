import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../storage/settings_store.dart';
import 'metrics_service.dart';

/// ถามความยินยอมเก็บสถิติในเครื่องครั้งแรก (ครั้งเดียว) ถ้ายังไม่เคยถาม
///
/// ปิด/เปิดภายหลังได้ที่หน้าตั้งค่า
Future<void> askMetricsConsentIfNeeded(
  BuildContext context,
  WidgetRef ref,
) async {
  final s = ref.read(settingsProvider);
  if (s.metricsConsentAsked || !s.onboardingDone) return;
  final l10n = AppLocalizations.of(context);
  final allow = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      key: const Key('metricsConsentDialog'),
      icon: const Icon(Icons.insights_outlined),
      title: Text(l10n.metricsConsentTitle),
      content: SingleChildScrollView(child: Text(l10n.metricsConsentBody)),
      actions: [
        TextButton(
          key: const Key('metricsConsentDeny'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.metricsConsentDeny),
        ),
        TextButton(
          key: const Key('metricsConsentAllow'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.metricsConsentAllow),
        ),
      ],
    ),
  );
  await ref.read(settingsProvider.notifier).setMetricsEnabled(allow ?? false);
  if (allow == true) {
    final metrics = ref.read(metricsServiceProvider);
    await metrics.logEvent(MetricsEvent.appOpen);
    await metrics.recordDeviceOnce();
  }
}

/// ห่อหน้าหลัก: ถามความยินยอมหลังวาดหน้าแรกเสร็จ (ครั้งเดียว)
class MetricsConsentGate extends ConsumerStatefulWidget {
  const MetricsConsentGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MetricsConsentGate> createState() => _MetricsConsentGateState();
}

class _MetricsConsentGateState extends ConsumerState<MetricsConsentGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) askMetricsConsentIfNeeded(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
