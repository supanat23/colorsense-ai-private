import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../api/online_ai_client.dart';
import '../theme/color_tokens.dart';
import 'app_button.dart';

/// หน้าขอความยินยอมก่อนส่งภาพออกนอกเครื่องครั้งแรก
///
/// คืน true เมื่ออนุญาต, false เมื่อปฏิเสธหรือปิดหน้า
Future<bool> showOnlineConsentPage(BuildContext context) async {
  final allow = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const OnlineConsentPage(),
    ),
  );
  return allow ?? false;
}

class OnlineConsentPage extends ConsumerWidget {
  const OnlineConsentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final host = ref.watch(onlineAiConfigProvider).host;

    Widget point(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: t.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(body, style: text.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      key: const Key('onlineConsentPage'),
      appBar: AppBar(
        title: Text(l10n.onlineConsentTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.onlineConsentIntro, style: text.bodyLarge),
              const SizedBox(height: 20),
              point(
                Icons.cloud_upload_outlined,
                l10n.onlineConsentWhereTitle,
                l10n.onlineConsentWhereBody(host),
              ),
              point(
                Icons.photo_size_select_small,
                l10n.onlineConsentWhatTitle,
                l10n.onlineConsentWhatBody,
              ),
              point(
                Icons.delete_outline,
                l10n.onlineConsentKeepTitle,
                l10n.onlineConsentKeepBody,
              ),
              point(
                Icons.palette_outlined,
                l10n.onlineConsentColorsTitle,
                l10n.onlineConsentColorsBody,
              ),
              point(
                Icons.toggle_off_outlined,
                l10n.onlineConsentChoiceTitle,
                l10n.onlineConsentChoiceBody,
              ),
              const SizedBox(height: 8),
              AppButton(
                key: const Key('onlineConsentAllow'),
                label: l10n.onlineConsentAllow,
                icon: Icons.check,
                expand: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 12),
              AppButton(
                key: const Key('onlineConsentDeny'),
                label: l10n.onlineConsentDeny,
                icon: Icons.phone_android,
                expand: true,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
