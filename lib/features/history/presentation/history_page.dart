import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/color_name_label.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/navigation/feature_registry.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/analysis_history_repository.dart';

/// ฟีเจอร์ที่มีผลวิเคราะห์เก็บในประวัติ (ตามลำดับชิปตัวกรอง)
const historyFeatures = ['smart_analysis', 'food', 'fashion', 'traffic'];

/// วันที่แบบตัวเลข เช่น 17/12/2026 10:05
String formatHistoryDate(DateTime d) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}

/// Screen 09 ประวัติ: เรียงล่าสุด ค้นหา กรองตามฟีเจอร์ ลบรายการเดียวหรือทั้งหมด
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _feature;

  /// รายการที่กำลังลบ (ซ่อนทันทีเพื่อให้ Dismissible ออกจาก tree)
  final Set<int> _removing = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Stream<List<HistoryEntry>>? _stream;
  String? _streamKey;

  /// สร้าง stream ใหม่เฉพาะเมื่อคำค้นหรือตัวกรองเปลี่ยน
  /// (สร้างทุก build จะทำให้ subscribe ใหม่วนไม่รู้จบ)
  Stream<List<HistoryEntry>> _streamFor(AppLocalizations l10n) {
    final key = '${l10n.localeName}|$_query|$_feature';
    if (_stream == null || key != _streamKey) {
      _streamKey = key;
      _stream = ref
          .read(analysisHistoryRepositoryProvider)
          .watch(
            query: _query,
            features: _featuresMatching(l10n, _query),
            feature: _feature,
          );
    }
    return _stream!;
  }

  /// ฟีเจอร์ที่ชื่อตรงกับคำค้น (ค้นด้วยประเภทฟีเจอร์ได้)
  Set<String> _featuresMatching(AppLocalizations l10n, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const {};
    final registry = ref.read(featureRegistryProvider);
    return {
      for (final id in historyFeatures)
        if (registry.byId(id)?.title(l10n).toLowerCase().contains(q) ?? false)
          id,
    };
  }

  Future<bool> _confirm(String title, String body) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            key: const Key('cancelDeleteButton'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.historyCancel),
          ),
          TextButton(
            key: const Key('confirmDeleteButton'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.historyDelete),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _delete(HistoryEntry e) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _removing.add(e.id));
    await ref.read(analysisHistoryRepositoryProvider).delete(e.id);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.historyDeleted)));
  }

  Future<void> _deleteWithConfirm(HistoryEntry e) async {
    final l10n = AppLocalizations.of(context);
    if (await _confirm(l10n.historyDeleteTitle, l10n.historyDeleteBody)) {
      await _delete(e);
    }
  }

  Future<void> _deleteAll() async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      l10n.historyDeleteAllTitle,
      l10n.historyDeleteAllBody,
    )) {
      return;
    }
    await ref.read(analysisHistoryRepositoryProvider).deleteAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.historyDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final registry = ref.watch(featureRegistryProvider);
    final stream = _streamFor(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.screenHistory),
        actions: [
          IconButton(
            key: const Key('deleteAllButton'),
            tooltip: l10n.historyDeleteAll,
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _deleteAll,
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<HistoryEntry>>(
          stream: stream,
          builder: (context, snapshot) {
            final entries = (snapshot.data ?? const <HistoryEntry>[])
                .where((e) => !_removing.contains(e.id))
                .toList();
            final filtering = _query.trim().isNotEmpty || _feature != null;
            return CustomScrollView(
              key: const Key('historyList'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      TextField(
                        key: const Key('historySearch'),
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: l10n.historySearchHint,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          ChoiceChip(
                            key: const Key('filter_all'),
                            label: Text(l10n.historyFilterAll),
                            selected: _feature == null,
                            onSelected: (_) => setState(() => _feature = null),
                          ),
                          for (final id in historyFeatures)
                            if (registry.byId(id) case final module?)
                              ChoiceChip(
                                key: Key('filter_$id'),
                                avatar: Icon(module.icon, size: 18),
                                label: Text(module.title(l10n)),
                                selected: _feature == id,
                                onSelected: (_) =>
                                    setState(() => _feature = id),
                              ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.historySwipeHint,
                        style: text.bodySmall?.copyWith(color: t.textSecondary),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                if (snapshot.hasData && entries.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.all(24),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        key: const Key('historyEmpty'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            filtering ? Icons.search_off : Icons.history,
                            color: t.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              filtering
                                  ? l10n.historyNoMatch
                                  : l10n.historyEmpty,
                              style: text.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverList.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, i) => _HistoryTile(
                    entry: entries[i],
                    onConfirmDismiss: () => _confirm(
                      l10n.historyDeleteTitle,
                      l10n.historyDeleteBody,
                    ),
                    onDismissed: () => _delete(entries[i]),
                    onDeletePressed: () => _deleteWithConfirm(entries[i]),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 128)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({
    required this.entry,
    required this.onConfirmDismiss,
    required this.onDismissed,
    required this.onDeletePressed,
  });

  final HistoryEntry entry;
  final Future<bool> Function() onConfirmDismiss;
  final VoidCallback onDismissed;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final color = entry.color;
    final reference = _referenceOf(ref, entry);
    final module = ref.watch(featureRegistryProvider).byId(entry.feature);

    return Dismissible(
      key: ValueKey('history_${entry.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onConfirmDismiss(),
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          border: Border(right: BorderSide(color: t.error, width: 6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, color: t.textPrimary),
            const SizedBox(width: 8),
            Text(
              l10n.historyDelete,
              style: text.labelLarge?.copyWith(color: t.textPrimary),
            ),
          ],
        ),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            key: Key('historyItem_${entry.id}'),
            children: [
              _Thumbnail(entry: entry),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // อาหาร: บอกผล เช่น "กล้วย: สุก" ไม่ใช่แค่ชื่อสี
                    if (entry.feature == 'food' && color != null) ...[
                      Text(
                        l10n.localeName == 'th'
                            ? entry.summaryTh
                            : entry.summaryEn,
                        key: Key('historySummary_${entry.id}'),
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    ColorNameLabel.reference(
                      reference,
                      approximate: color?.level == ConfidenceLevel.low,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (module != null) module.title(l10n),
                        formatHistoryDate(entry.createdAt),
                      ].join(' · '),
                      style: text.bodyMedium?.copyWith(color: t.textSecondary),
                    ),
                    if (color != null)
                      Text(
                        '${l10n.resultHex(color.hex)}  ${l10n.photoRgb(color.r, color.g, color.b)}',
                        style: text.bodySmall?.copyWith(color: t.textSecondary),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: Key('deleteEntry_${entry.id}'),
                tooltip: l10n.historyDeleteOne,
                icon: const Icon(Icons.delete_outline),
                onPressed: onDeletePressed,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// สีอ้างอิงของรายการ (ถ้าไม่พบในชุดปัจจุบัน ใช้ชื่อที่บันทึกไว้)
  static ColorReference _referenceOf(WidgetRef ref, HistoryEntry e) {
    final key = e.color?.referenceKey;
    for (final r in ref.watch(colorClassifierProvider).references) {
      if (r.id == key) return r;
    }
    return ColorReference(
      id: key ?? 'unknown',
      nameTh: e.summaryTh,
      nameEn: e.summaryEn,
      hex: e.color?.hex ?? '#000000',
      family: 'unknown',
      colorSymCode: 'unknown',
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    final color = entry.color;
    // ช่องสีแสดงค่าจริงที่วัดได้ (ข้อยกเว้นของกฎห้าม hardcode สี)
    final swatch = Container(
      key: Key('historySwatch_${entry.id}'),
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color == null
            ? t.surfaceVariant
            : Color.fromARGB(255, color.r, color.g, color.b),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.border, width: 1.5),
      ),
    );
    final path = entry.imagePath;
    if (path == null) return ExcludeSemantics(child: swatch);
    return Semantics(
      image: true,
      label: l10n.historyHasPhoto,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(path),
          key: Key('historyThumb_${entry.id}'),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          cacheWidth: 168,
          errorBuilder: (_, _, _) => swatch,
        ),
      ),
    );
  }
}
