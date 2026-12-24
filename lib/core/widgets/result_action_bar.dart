import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/color_tokens.dart';
import 'app_button.dart';

/// แถบปุ่มล่างของหน้าผลทุกแบบ เห็นตลอดโดยไม่ต้องเลื่อน และเรียงเหมือนกันทุกหน้า
///
/// ถ่ายใหม่ | บันทึก | อ่านอีกครั้ง (ถ้ามี) | เลือกภาพอื่น
class ResultActionBar extends StatelessWidget {
  const ResultActionBar({
    super.key,
    required this.saved,
    required this.saving,
    required this.onSave,
    required this.onRetake,
    required this.onPickAnother,
    this.onSpeak,
  });

  final bool saved;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onRetake;
  final VoidCallback onPickAnother;
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final labelSize = MediaQuery.textScalerOf(context)
        .scale(Theme.of(context).textTheme.labelLarge?.fontSize ?? 14);
    // ตัวอักษรใหญ่: สองปุ่มต่อแถว ไอคอนอยู่หน้าชื่อ คำจึงไม่ถูกตัดกลาง
    final wide = labelSize > 18;
    final buttons = [
      AppButton(
        key: const Key('retakeButton'),
        label: l10n.photoRetake,
        icon: Icons.photo_camera_outlined,
        stacked: !wide,
        expand: true,
        onPressed: onRetake,
      ),
      AppButton(
        key: const Key('saveButton'),
        label: saved ? l10n.resultSaved : l10n.resultSave,
        icon: saved ? Icons.check : Icons.save_outlined,
        variant: AppButtonVariant.secondary,
        stacked: !wide,
        expand: true,
        onPressed: saved || saving ? null : onSave,
      ),
      if (onSpeak != null)
        AppButton(
          key: const Key('speakAgainButton'),
          label: l10n.resultSpeakAgain,
          icon: Icons.volume_up_outlined,
          variant: AppButtonVariant.secondary,
          stacked: !wide,
          expand: true,
          onPressed: onSpeak,
        ),
      AppButton(
        key: const Key('pickAnotherButton'),
        label: l10n.photoPickAnother,
        icon: Icons.photo_library_outlined,
        variant: AppButtonVariant.secondary,
        stacked: !wide,
        expand: true,
        onPressed: onPickAnother,
      ),
    ];
    final perRow = wide ? 2 : buttons.length;
    return Container(
      key: const Key('resultActionBar'),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < buttons.length; i += perRow) ...[
                if (i > 0) const SizedBox(height: 8),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (
                        var k = i;
                        k < i + perRow && k < buttons.length;
                        k++
                      ) ...[
                        if (k > i) const SizedBox(width: 8),
                        Expanded(child: buttons[k]),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
