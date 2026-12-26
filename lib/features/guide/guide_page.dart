import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/color_tokens.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';

/// หัวข้อหนึ่งของคู่มือ: ไม่เกิน 4 บรรทัดสั้น ๆ
@immutable
class GuideTopic {
  const GuideTopic({
    required this.id,
    required this.icon,
    required this.title,
    required this.steps,
    this.stepIcons,
    this.warning,
    this.open,
  });

  final String id;
  final IconData icon;
  final String title;
  final List<String> steps;

  /// ไอคอนหน้าบรรทัดแทนเลขลำดับ (เช่น ปุ่มบนหน้ากล้อง)
  final List<IconData>? stepIcons;
  final String? warning;

  /// ชื่อและเส้นทางของหน้าที่เปิดไปลองได้เลย
  final (String, String)? open;
}

/// เนื้อหาคู่มือ แบ่งเป็น 3 หมวด
List<(String, List<GuideTopic>)> guideSections(AppLocalizations l) => [
  (
    l.guideGroupStart,
    [
      GuideTopic(
        id: 'analyze',
        icon: Icons.center_focus_strong_outlined,
        title: l.guideAnalyzeTitle,
        steps: [
          l.guideAnalyze1,
          l.guideAnalyze2,
          l.guideAnalyze3,
          l.guideAnalyze4,
        ],
        open: (l.screenAnalyze, '/analyze'),
      ),
      GuideTopic(
        id: 'camera',
        icon: Icons.photo_camera_outlined,
        title: l.guideCameraTitle,
        steps: [
          l.guideCameraLive,
          l.guideCameraSize,
          l.guideCameraTorch,
          l.guideCameraGrid,
        ],
        // ไอคอนเดียวกับปุ่มจริงบนหน้ากล้อง
        stepIcons: const [
          Icons.colorize,
          Icons.crop_free,
          Icons.flash_on,
          Icons.grid_on,
        ],
      ),
      GuideTopic(
        id: 'result',
        icon: Icons.fact_check_outlined,
        title: l.guideResultTitle,
        steps: [l.guideResult1, l.guideResult2, l.guideResult3],
      ),
      GuideTopic(
        id: 'orb',
        icon: Icons.assistant_outlined,
        title: l.guideOrbTitle,
        steps: [l.guideOrb1, l.guideOrb2, l.guideOrb3],
        open: (l.screenChat, '/chat'),
      ),
    ],
  ),
  (
    l.guideGroupHelpers,
    [
      GuideTopic(
        id: 'food',
        icon: Icons.restaurant_outlined,
        title: l.screenFood,
        steps: [l.guideFood1, l.guideFood2],
        warning: l.disclaimerFood,
        open: (l.screenFood, '/food'),
      ),
      GuideTopic(
        id: 'fashion',
        icon: Icons.checkroom_outlined,
        title: l.screenFashion,
        steps: [l.guideFashion1, l.guideFashion2],
        open: (l.screenFashion, '/fashion'),
      ),
      GuideTopic(
        id: 'traffic',
        icon: Icons.traffic_outlined,
        title: l.screenTraffic,
        steps: [l.guideTraffic1, l.guideTraffic2],
        warning: l.disclaimerTraffic,
        open: (l.screenTraffic, '/traffic'),
      ),
    ],
  ),
  (
    l.guideGroupMore,
    [
      GuideTopic(
        id: 'settings',
        icon: Icons.settings_outlined,
        title: l.guideSettingsTitle,
        steps: [l.guideSettings1, l.guideSettings2, l.guideSettings3],
        open: (l.screenSettings, '/settings'),
      ),
      GuideTopic(
        id: 'vision',
        icon: Icons.visibility_outlined,
        title: l.screenVisionProfile,
        steps: [l.guideVision1, l.guideVision2],
        warning: l.disclaimerScreening,
        open: (l.screenVisionProfile, '/vision-profile'),
      ),
      GuideTopic(
        id: 'history',
        icon: Icons.history,
        title: l.screenHistory,
        steps: [l.guideHistory1, l.guideHistory2],
        open: (l.screenHistory, '/history'),
      ),
      GuideTopic(
        id: 'learn',
        icon: Icons.local_library_outlined,
        title: l.guideLearnTitle,
        steps: [l.guideLearn1, l.guideLearn2],
        open: (l.screenLibrary, '/library'),
      ),
      GuideTopic(
        id: 'privacy',
        icon: Icons.privacy_tip_outlined,
        title: l.guidePrivacyTitle,
        steps: [l.chatPrivacy],
        open: (l.screenPrivacy, '/privacy'),
      ),
    ],
  ),
];

/// คู่มือ: รายการหัวข้อ แตะแล้วกางอ่านได้ในหน้าเดียว
class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenGuide)),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('guideList'),
          // เว้นท้ายหน้าให้ CS Orb
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 136),
          children: [
            Text(l10n.guideIntro, style: Theme.of(context).textTheme.bodyLarge),
            for (final (title, topics) in guideSections(l10n)) ...[
              SectionHeader(
                title,
                padding: const EdgeInsets.only(top: 18, bottom: 8),
              ),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (i, topic) in topics.indexed) ...[
                      if (i > 0) Divider(height: 1, color: t.border),
                      _TopicTile(topic),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile(this.topic);

  final GuideTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final open = topic.open;
    return ExpansionTile(
      key: Key('guideTopic_${topic.id}'),
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: t.primary,
      collapsedIconColor: t.textSecondary,
      textColor: t.textPrimary,
      collapsedTextColor: t.textPrimary,
      leading: Icon(topic.icon, color: t.primary),
      title: Text(
        topic.title,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, step) in topic.steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (topic.stepIcons != null)
                  Icon(topic.stepIcons![i], size: 24, color: t.textPrimary)
                else if (topic.steps.length > 1)
                  Text(
                    '${i + 1}.',
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (topic.steps.length > 1) const SizedBox(width: 10),
                Expanded(child: Text(step, style: text.bodyLarge)),
              ],
            ),
          ),
        if (topic.warning != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DisclaimerBanner(
              message: topic.warning!,
              icon: Icons.warning_amber_rounded,
            ),
          ),
        if (open != null)
          TextButton.icon(
            key: Key('guideOpen_${topic.id}'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.arrow_forward),
            label: Text(l10n.guideOpen(open.$1)),
            onPressed: () => context.push(open.$2),
          ),
      ],
    );
  }
}
