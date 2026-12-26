import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/thai_voice_help.dart';
import '../../core/accessibility/tts_service.dart';
import '../../core/ai/ai_mode.dart';
import '../../core/ai/offline/color_classifier.dart';
import '../../core/metrics/metrics_service.dart';
import '../../core/storage/app_settings.dart';
import '../../core/storage/data_wipe_service.dart';
import '../../core/storage/settings_store.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/theme_providers.dart';
import '../../core/theme/vision_profile.dart';
import '../../core/theme/vision_profile_l10n.dart';
import '../../core/vision/simulation_matrices.dart';
import '../../core/vision/vision_simulation.dart';
import '../../core/widgets/collapsible_menu.dart';
import '../../core/widgets/section_header.dart';
import '../../l10n/app_localizations.dart';
import '../history/data/analysis_history_repository.dart';
import '../../core/ui/on_off_switch_tile.dart';

/// Screen 10 ตั้งค่า ทุกตัวเลือกบันทึกผ่าน SettingsStore และมีผลทันที
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  SpeakOutcome? _voiceProblem;
  bool _busy = false;

  SettingsNotifier get _settings => ref.read(settingsProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final text = Theme.of(context).textTheme;
    final t = context.tokens;
    final gradientOn = ref.watch(gradientThemeProvider);
    final gradientAvailable = ref
        .watch(themeRepositoryProvider)
        .hasGradientTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenSettings)),
      body: SafeArea(
        child: ListView(
          key: const Key('settingsList'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 128),
          children: [
            // ภาษา
            _Section(
              icon: Icons.translate,
              title: l10n.settingsSectionLanguage,
              children: [
                _Choices<String?>(
                  keyPrefix: 'language',
                  options: {
                    null: l10n.languageSystem,
                    'th': l10n.languageThai,
                    'en': l10n.languageEnglish,
                  },
                  keyOf: (v) => v ?? 'system',
                  selected: s.language,
                  onSelected: _settings.setLanguage,
                ),
              ],
            ),

            // น้องหมึก: อยู่บน ๆ ให้เปิดคืนได้ง่ายหลังซ่อน
            _Section(
              icon: Icons.assistant_outlined,
              title: l10n.settingsSectionOrb,
              children: [
                OnOffSwitchTile(
                  switchKey: const Key('orbVisibleSwitch'),
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    s.orbVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  title: Text(l10n.settingsOrbVisible),
                  subtitle: Text(l10n.settingsOrbVisibleHint),
                  value: s.orbVisible,
                  onChanged: _settings.setOrbVisible,
                ),
              ],
            ),

            // จำลองมุมมองตาบอดสี (เฉพาะภาพที่แสดง ไม่เกี่ยวกับชุดสีของแอป)
            _Section(
              icon: Icons.remove_red_eye_outlined,
              title: l10n.simTitle,
              children: [
                OnOffSwitchTile(
                  switchKey: const Key('simulateVisionSwitch'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.photo_camera_outlined),
                  title: Text(l10n.simTitle),
                  subtitle: Text(l10n.simHint),
                  value: s.simulateVision,
                  onChanged: _settings.setSimulateVision,
                ),
                if (s.simulateVision) const _SimulationOptions(),
              ],
            ),

            // การแสดงผล
            _Section(
              icon: Icons.palette_outlined,
              title: l10n.settingsSectionDisplay,
              children: [
                _Label(l10n.settingsThemeMode),
                _Choices<AppThemeMode>(
                  keyPrefix: 'themeMode',
                  options: {
                    AppThemeMode.light: l10n.themeModeLight,
                    AppThemeMode.dark: l10n.themeModeDark,
                    AppThemeMode.system: l10n.themeModeSystem,
                  },
                  keyOf: (v) => v.name,
                  selected: s.themeMode,
                  onSelected: _settings.setThemeMode,
                ),
                if (gradientAvailable) ...[
                  const SizedBox(height: 8),
                  OnOffSwitchTile(
                    switchKey: const Key('gradientThemeSwitch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.gradient),
                    title: Text(l10n.settingsGradientTheme),
                    subtitle: Text(l10n.settingsGradientThemeHint),
                    value: gradientOn,
                    onChanged: (v) =>
                        ref.read(gradientThemeProvider.notifier).set(v),
                  ),
                  if (gradientOn)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        key: const Key('gradientThemeNote'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: t.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.settingsGradientThemeActiveNote,
                              style: text.bodyMedium?.copyWith(
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 8),
                _NavTile(
                  key: const Key('profileDetailsButton'),
                  icon: Icons.visibility_outlined,
                  title: l10n.visionProfileLabel,
                  subtitle: visionProfileLabel(l10n, s.visionProfile),
                  onTap: () => context.push('/vision-profile'),
                ),
                _Label(l10n.accentLabel),
                if (s.visionProfile == VisionProfile.normal)
                  _Choices<NormalAccent>(
                    keyPrefix: 'accent',
                    options: {
                      NormalAccent.blue: l10n.accentBlue,
                      NormalAccent.teal: l10n.accentTeal,
                      NormalAccent.purple: l10n.accentPurple,
                    },
                    keyOf: (v) => v.name,
                    selected: s.accent,
                    onSelected: _settings.setAccent,
                  )
                else
                  Text(
                    l10n.settingsAccentNormalOnly,
                    key: const Key('accentNormalOnly'),
                    style: text.bodyMedium?.copyWith(color: t.textSecondary),
                  ),
                _Label(l10n.fontScaleLabel),
                _Choices<double>(
                  keyPrefix: 'fontScale',
                  options: {
                    fontScaleOptions[0]: l10n.fontScaleNormal,
                    fontScaleOptions[1]: l10n.fontScaleLarge,
                    fontScaleOptions[2]: l10n.fontScaleExtraLarge,
                  },
                  keyOf: (v) => '$v',
                  selected: s.fontScale,
                  onSelected: _settings.setFontScale,
                ),
              ],
            ),

            // เสียง
            _Section(
              icon: Icons.volume_up_outlined,
              title: l10n.settingsSectionSound,
              children: [
                OnOffSwitchTile(
                  switchKey: const Key('autoSpeakSwitch'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.record_voice_over_outlined),
                  title: Text(l10n.settingsAutoSpeak),
                  value: s.autoSpeak,
                  onChanged: _settings.setAutoSpeak,
                ),
                _VoicePicker(onPicked: () => _testSpeech(l10n)),
                _Label(l10n.settingsSpeechRate),
                Row(
                  children: [
                    Text(l10n.settingsSpeechRateSlow, style: text.bodyMedium),
                    Expanded(
                      child: Slider(
                        key: const Key('speechRateSlider'),
                        value: s.speechRate,
                        divisions: 10,
                        label: s.speechRate.toStringAsFixed(1),
                        semanticFormatterCallback: (v) =>
                            '${l10n.settingsSpeechRate} ${v.toStringAsFixed(1)}',
                        onChanged: (v) {
                          // สั่นเบา ๆ ทุกครั้งที่เลื่อนข้ามขั้น
                          if (v != s.speechRate) {
                            HapticFeedback.selectionClick();
                          }
                          _settings.setSpeechRate(v);
                        },
                      ),
                    ),
                    Text(l10n.settingsSpeechRateFast, style: text.bodyMedium),
                  ],
                ),
                _Label(l10n.settingsSpeechPitch),
                Row(
                  children: [
                    Text(l10n.settingsSpeechPitchLow, style: text.bodyMedium),
                    Expanded(
                      child: Slider(
                        key: const Key('speechPitchSlider'),
                        value: s.speechPitch,
                        min: minSpeechPitch,
                        max: maxSpeechPitch,
                        divisions: 6,
                        label: s.speechPitch.toStringAsFixed(1),
                        semanticFormatterCallback: (v) =>
                            '${l10n.settingsSpeechPitch} ${v.toStringAsFixed(1)}',
                        onChanged: (v) {
                          if (v != s.speechPitch) {
                            HapticFeedback.selectionClick();
                          }
                          _settings.setSpeechPitch(v);
                        },
                      ),
                    ),
                    Text(l10n.settingsSpeechPitchHigh, style: text.bodyMedium),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    key: const Key('testSpeechButton'),
                    icon: const Icon(Icons.volume_up_outlined),
                    label: Text(l10n.settingsTestSpeech),
                    onPressed: () => _testSpeech(l10n),
                  ),
                ),
                if (_voiceProblem case final problem?) ...[
                  const SizedBox(height: 12),
                  VoiceHelp(
                    problem: problem,
                    onDismiss: () => setState(() => _voiceProblem = null),
                  ),
                ],
              ],
            ),

            // AI
            _Section(
              icon: Icons.smart_toy_outlined,
              title: l10n.settingsSectionAi,
              children: [
                for (final (mode, label, hint) in [
                  (AiMode.offline, l10n.aiModeOffline, l10n.aiModeOfflineHint),
                  (AiMode.online, l10n.aiModeOnline, l10n.aiModeOnlineHint),
                  (AiMode.auto, l10n.aiModeAuto, l10n.aiModeAutoHint),
                ])
                  _SelectTile(
                    key: Key('aiMode_${mode.name}'),
                    title: label,
                    subtitle: hint,
                    selected: s.aiMode == mode,
                    onTap: () => _selectAiMode(l10n, mode),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: t.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.aiModeNote,
                          style: text.bodyMedium?.copyWith(
                            color: t.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ความเป็นส่วนตัว
            _Section(
              icon: Icons.lock_outline,
              title: l10n.settingsSectionPrivacy,
              children: [
                OnOffSwitchTile(
                  switchKey: const Key('metricsSwitch'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.insights_outlined),
                  title: Text(l10n.settingsMetrics),
                  subtitle: Text(l10n.settingsMetricsHint),
                  value: s.metricsEnabled,
                  onChanged: (v) async {
                    await _settings.setMetricsEnabled(v);
                    if (v) {
                      await ref.read(metricsServiceProvider).recordDeviceOnce();
                    }
                  },
                ),
                _NavTile(
                  key: const Key('usageStatsTile'),
                  icon: Icons.query_stats,
                  title: l10n.settingsUsageStats,
                  subtitle: l10n.settingsUsageStatsHint,
                  onTap: () => context.push('/settings/stats'),
                ),
                _NavTile(
                  key: const Key('privacyPolicyTile'),
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.settingsPrivacyPolicy,
                  onTap: () => context.push('/privacy'),
                ),
                _NavTile(
                  key: const Key('deleteHistoryTile'),
                  icon: Icons.delete_sweep_outlined,
                  title: l10n.settingsDeleteHistory,
                  subtitle: l10n.settingsDeleteHistoryHint,
                  onTap: _busy ? null : () => _deleteHistory(l10n),
                ),
                _NavTile(
                  key: const Key('wipeAllTile'),
                  icon: Icons.restart_alt,
                  title: l10n.settingsWipeAll,
                  subtitle: l10n.settingsWipeAllHint,
                  onTap: _busy ? null : () => _wipeAll(l10n),
                ),
              ],
            ),

            // ฟีเจอร์ทดลอง
            const SizedBox(height: 16),
            _SectionCard(
              child: CollapsibleMenu(
                title: l10n.settingsSectionExperimental,
                children: [
                  OnOffSwitchTile(
                    switchKey: const Key('liveTrafficLockSwitch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.traffic_outlined),
                    title: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.settingsLiveTrafficLock),
                        const ExperimentalBadge(
                          key: Key('liveTrafficLockBadge'),
                        ),
                      ],
                    ),
                    subtitle: Text(l10n.settingsLiveTrafficLockHint),
                    value: s.liveTrafficLock,
                    onChanged: _settings.setLiveTrafficLock,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Semantics(
                      container: true,
                      child: Row(
                        key: const Key('liveTrafficLockWarning'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 22,
                            color: t.textPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.settingsLiveTrafficLockWarning,
                              style: text.bodyMedium?.copyWith(
                                color: t.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (s.liveTrafficLock)
                    OnOffSwitchTile(
                      switchKey: const Key('liveTrafficLockVoiceSwitch'),
                      contentPadding: const EdgeInsetsDirectional.only(
                        start: 16,
                      ),
                      secondary: const Icon(Icons.campaign_outlined),
                      title: Text(l10n.settingsLiveTrafficLockVoice),
                      value: s.liveTrafficLockVoice,
                      onChanged: _settings.setLiveTrafficLockVoice,
                    ),
                  OnOffSwitchTile(
                    switchKey: const Key('mangoRipenessModelSwitch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.smart_toy_outlined),
                    title: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.settingsMangoModel),
                        const ExperimentalBadge(
                          key: Key('mangoRipenessModelBadge'),
                        ),
                      ],
                    ),
                    subtitle: Text(l10n.settingsMangoModelHint),
                    value: s.mangoRipenessModel,
                    onChanged: _settings.setMangoRipenessModel,
                  ),
                  OnOffSwitchTile(
                    switchKey: const Key('bananaRipenessModelSwitch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.smart_toy_outlined),
                    title: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.settingsBananaModel),
                        const ExperimentalBadge(
                          key: Key('bananaRipenessModelBadge'),
                        ),
                      ],
                    ),
                    subtitle: Text(l10n.settingsBananaModelHint),
                    value: s.bananaRipenessModel,
                    onChanged: _settings.setBananaRipenessModel,
                  ),
                  OnOffSwitchTile(
                    switchKey: const Key('meatFreshnessModelSwitch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.smart_toy_outlined),
                    title: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.settingsMeatModel),
                        const ExperimentalBadge(
                          key: Key('meatFreshnessModelBadge'),
                        ),
                      ],
                    ),
                    subtitle: Text(l10n.settingsMeatModelHint),
                    value: s.meatFreshnessModel,
                    onChanged: _settings.setMeatFreshnessModel,
                  ),
                ],
              ),
            ),

            // เกี่ยวกับ
            _Section(
              icon: Icons.info_outline,
              title: l10n.settingsSectionAbout,
              children: [
                _NavTile(
                  key: const Key('guideTile'),
                  icon: Icons.help_outline,
                  title: l10n.screenGuide,
                  onTap: () => context.push('/guide'),
                ),
                _NavTile(
                  key: const Key('aboutTile'),
                  icon: Icons.info_outline,
                  title: l10n.screenAbout,
                  onTap: () => context.push('/about'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testSpeech(AppLocalizations l10n) async {
    final lang = l10n.localeName;
    final outcome = await speakWithSettings(
      ref,
      l10n.settingsTestSpeechSample,
      languageCode: lang,
    );
    if (!mounted) return;
    // ไม่มีเสียงออก: แสดงสาเหตุและวิธีแก้ พูดได้แล้วก็ซ่อนคำแนะนำ
    setState(
      () => _voiceProblem = outcome == SpeakOutcome.spoken ? null : outcome,
    );
  }

  /// เลือกโหมดเปลี่ยนได้ทันที ความยินยอมส่งภาพถามตอนจะส่งภาพครั้งแรก
  /// (เลือกออนไลน์ใหม่หลังจากเคยปฏิเสธ ถือเป็นการขอให้ถามใหม่)
  Future<void> _selectAiMode(AppLocalizations l10n, AiMode mode) =>
      _settings.setAiMode(mode);

  Future<void> _deleteHistory(AppLocalizations l10n) async {
    final ok = await _confirm(
      title: l10n.historyDeleteAllTitle,
      body: l10n.historyDeleteAllBody,
      confirm: l10n.historyDelete,
      confirmKey: 'confirmDeleteHistoryButton',
      destructive: true,
    );
    if (!ok) return;
    await ref.read(analysisHistoryRepositoryProvider).deleteAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.settingsHistoryDeleted)));
  }

  /// ยืนยัน 2 ขั้น แล้วลบทุกอย่างและกลับไป Screen 01
  Future<void> _wipeAll(AppLocalizations l10n) async {
    final first = await _confirm(
      title: l10n.wipeStep1Title,
      body: l10n.wipeStep1Body,
      confirm: l10n.wipeStep1Continue,
      confirmKey: 'wipeStep1Continue',
    );
    if (!first || !mounted) return;
    final second = await _confirm(
      title: l10n.wipeStep2Title,
      body: l10n.wipeStep2Body,
      confirm: l10n.wipeStep2Confirm,
      confirmKey: 'wipeStep2Confirm',
      destructive: true,
    );
    if (!second || !mounted) return;
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(dataWipeServiceProvider).wipeEverything();
      router.go('/welcome');
    } catch (e) {
      debugPrint('ลบข้อมูลทั้งหมดไม่สำเร็จ: $e');
      messenger.showSnackBar(SnackBar(content: Text(l10n.wipeFailed)));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirm,
    required String confirmKey,
    bool destructive = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            key: const Key('settingsCancelButton'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            key: Key(confirmKey),
            onPressed: () => Navigator.of(context).pop(true),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  destructive
                      ? Icons.delete_forever_outlined
                      : Icons.arrow_forward,
                ),
                const SizedBox(width: 8),
                Flexible(child: Text(confirm)),
              ],
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// ป้าย "ทดลอง" ของฟีเจอร์ทดลอง (ไอคอน + ข้อความ ไม่ใช้สีอย่างเดียว)
class ExperimentalBadge extends StatelessWidget {
  const ExperimentalBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: t.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.textPrimary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.science_outlined, size: 16, color: t.textPrimary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              AppLocalizations.of(context).experimentalBadge,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: t.textPrimary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// ประเภท ความรุนแรง และตัวอย่างสีของการจำลองมุมมองตาบอดสี
class _SimulationOptions extends ConsumerWidget {
  const _SimulationOptions();

  /// สีอ้างอิงที่ใช้เป็นตัวอย่าง (ค่าสีมาจาก color_references.json)
  static const _previewIds = [
    'red',
    'orange',
    'yellow',
    'green',
    'blue',
    'purple',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final settings = ref.read(settingsProvider.notifier);
    final references = ref.watch(colorClassifierProvider).references;
    final value = l10n.simSeverityValue(s.simulationSeverity * 10);
    final swatches = Row(
      children: [
        for (final id in _previewIds)
          for (final r in references.where((r) => r.id == id))
            Expanded(
              child: Container(
                height: 32,
                color: Color.fromARGB(255, r.rgb.r, r.rgb.g, r.rgb.b),
              ),
            ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(l10n.simType),
        _Choices<VisionProfile>(
          keyPrefix: 'simType',
          options: {
            for (final p in simulatedVisionTypes)
              p: visionProfileLabel(l10n, p),
          },
          keyOf: (v) => v.name,
          selected: s.simulatedVision,
          onSelected: settings.setSimulatedVision,
        ),
        _Label('${l10n.simSeverity} $value'),
        Row(
          children: [
            Text(l10n.simSeverityMild, style: text.bodyMedium),
            Expanded(
              child: Slider(
                key: const Key('simulationSeveritySlider'),
                value: s.simulationSeverity.toDouble(),
                min: minSimulationSeverity.toDouble(),
                max: maxSimulationSeverity.toDouble(),
                divisions: maxSimulationSeverity - minSimulationSeverity,
                label: value,
                semanticFormatterCallback: (v) =>
                    '${l10n.simSeverity} '
                    '${l10n.simSeverityValue(v.round() * 10)}',
                onChanged: (v) {
                  final level = v.round();
                  if (level == s.simulationSeverity) return;
                  HapticFeedback.selectionClick();
                  settings.setSimulationSeverity(level);
                },
              ),
            ),
            Text(l10n.simSeverityFull, style: text.bodyMedium),
          ],
        ),
        _Label(l10n.simPreview),
        Text(l10n.simPreviewReal, style: text.bodyMedium),
        const SizedBox(height: 4),
        swatches,
        const SizedBox(height: 8),
        Text(l10n.simPreviewSimulated, style: text.bodyMedium),
        const SizedBox(height: 4),
        SimulatedColors(
          key: const Key('simulationPreview'),
          simulation: (
            type: s.simulatedVision,
            severity: s.simulationSeverity,
          ),
          child: swatches,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 20, color: t.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.simNote,
                style: text.bodyMedium?.copyWith(color: t.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// เลือกเสียงพูดจากเสียงที่เครื่องมี แตะแล้วได้ฟังตัวอย่างทันที
/// ไม่แสดงถ้าเครื่องมีเสียงของภาษานี้ไม่เกินหนึ่งเสียง
class _VoicePicker extends ConsumerWidget {
  const _VoicePicker({required this.onPicked});

  final VoidCallback onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final voices = ref.watch(ttsVoicesProvider(lang)).value ?? const [];
    if (voices.length < 2) return const SizedBox.shrink();
    final saved = ref.watch(settingsProvider.select((s) => s.voiceFor(lang)));
    // เสียงที่เคยเลือกถูกถอนออกจากเครื่องแล้ว = ใช้แบบอัตโนมัติ
    final selected = voices.any((v) => v.name == saved) ? saved : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(l10n.settingsVoice),
        _Choices<String?>(
          keyPrefix: 'voice',
          options: {
            null: l10n.settingsVoiceAuto,
            for (final (i, v) in voices.indexed)
              v.name: v.needsNetwork
                  ? l10n.settingsVoiceOnline(i + 1)
                  : l10n.settingsVoiceNumber(i + 1),
          },
          keyOf: (v) => v ?? 'auto',
          selected: selected,
          onSelected: (name) async {
            await ref.read(settingsProvider.notifier).setVoice(lang, name);
            onPicked();
          },
        ),
        if (voices.any((v) => v.needsNetwork))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.settingsVoiceOnlineNote,
              key: const Key('voiceOnlineNote'),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.tokens.textSecondary),
            ),
          ),
      ],
    );
  }
}

/// หมวดของการตั้งค่า: หัวข้อพร้อมไอคอน และการ์ดที่รวมตัวเลือกของหมวด
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(title, icon: icon),
      _SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ],
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: child,
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// กลุ่มตัวเลือก (ตัวที่เลือกมีเครื่องหมายถูก ไม่ใช้สีอย่างเดียว)
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.keyPrefix,
    required this.options,
    required this.keyOf,
    required this.selected,
    required this.onSelected,
  });

  final String keyPrefix;
  final Map<T, String> options;
  final String Function(T) keyOf;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final e in options.entries)
        ChoiceChip(
          key: Key('${keyPrefix}_${keyOf(e.key)}'),
          label: Text(e.value),
          selected: selected == e.key,
          onSelected: (_) => onSelected(e.key),
        ),
    ],
  );
}

class _SelectTile extends StatelessWidget {
  const _SelectTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    inMutuallyExclusiveGroup: true,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    ),
  );
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
