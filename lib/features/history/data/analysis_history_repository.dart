import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show immutable;

import '../../../core/ai/analysis_pipeline.dart';
import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/database_seeder.dart';
import 'history_image_store.dart';

/// ค่าสีที่บันทึกไว้ของรายการวิเคราะห์สี (ค่าจริงจากภาพ ไม่ผ่านธีม)
@immutable
class SavedColor {
  const SavedColor({
    required this.r,
    required this.g,
    required this.b,
    required this.hex,
    required this.deltaE,
    required this.confidence,
    required this.referenceKey,
  });

  final int r;
  final int g;
  final int b;
  final String hex;
  final double deltaE;
  final double confidence;

  /// id ของสีอ้างอิง เช่น `dark_red` (null ถ้าสีอ้างอิงถูกลบไปแล้ว)
  final String? referenceKey;

  ConfidenceLevel get level => confidenceLevelFor(deltaE);
}

/// รายการหนึ่งในประวัติ
@immutable
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.feature,
    required this.imagePath,
    required this.summaryTh,
    required this.summaryEn,
    required this.createdAt,
    this.color,
  });

  final int id;
  final String feature;
  final String? imagePath;
  final String summaryTh;
  final String summaryEn;
  final DateTime createdAt;
  final SavedColor? color;

  /// สีอ้างอิงของรายการ (ถ้าไม่พบใน [references] ใช้ชื่อที่บันทึกไว้)
  ColorReference referenceIn(List<ColorReference> references) {
    final key = color?.referenceKey;
    for (final r in references) {
      if (r.id == key) return r;
    }
    return ColorReference(
      id: key ?? 'unknown',
      nameTh: summaryTh,
      nameEn: summaryEn,
      hex: color?.hex ?? '#000000',
      family: 'unknown',
      colorSymCode: 'unknown',
    );
  }

  HistoryEntry withImagePath(String path) => HistoryEntry(
    id: id,
    feature: feature,
    imagePath: path,
    summaryTh: summaryTh,
    summaryEn: summaryEn,
    createdAt: createdAt,
    color: color,
  );
}

/// บันทึก ค้นหา และลบประวัติการวิเคราะห์
class AnalysisHistoryRepository {
  AnalysisHistoryRepository(this._db, this._images);

  final AppDatabase _db;
  final HistoryImageStore _images;

  /// บันทึกผลวิเคราะห์สี
  ///
  /// ภาพถูกบันทึกลงเครื่องเฉพาะเมื่อ [saveImage] = true และมี [imageBytes]
  Future<int> saveColorAnalysis(
    AnalysisResult result, {
    required bool saveImage,
    Uint8List? imageBytes,
    DateTime? at,
    Future<void> Function(int historyId)? details,
    String? summaryTh,
    String? summaryEn,
  }) async {
    final imagePath = saveImage && imageBytes != null
        ? await _images.save(imageBytes)
        : null;
    final now = (at ?? DateTime.now()).millisecondsSinceEpoch;
    try {
      return await _db.transaction(() async {
        final userId = await localUserId(_db);
        final ref = result.match.reference;
        final refRow = await (_db.select(
          _db.colorReferences,
        )..where((t) => t.key.equals(ref.id))).getSingleOrNull();
        final id = await _db
            .into(_db.analysisHistory)
            .insert(
              AnalysisHistoryCompanion.insert(
                userId: userId,
                feature: result.feature,
                imagePath: Value(imagePath),
                summaryTh: summaryTh ?? ref.nameTh,
                summaryEn: summaryEn ?? ref.nameEn,
                createdAt: now,
              ),
            );
        final m = result.match;
        await _db
            .into(_db.colorAnalysis)
            .insert(
              ColorAnalysisCompanion.insert(
                historyId: Value(id),
                r: m.rgb.r,
                g: m.rgb.g,
                b: m.rgb.b,
                hex: m.hex,
                labL: m.lab.l,
                labA: m.lab.a,
                labB: m.lab.b,
                referenceId: Value(refRow?.id),
                deltaE: m.deltaE,
                confidence: m.confidence,
                source: result.source,
              ),
            );
        if (details != null) await details(id);
        return id;
      });
    } catch (_) {
      // บันทึกไม่สำเร็จ: ไม่ทิ้งไฟล์ภาพค้างไว้
      await _images.delete(imagePath);
      rethrow;
    }
  }

  /// บันทึกผลจับคู่สีเสื้อผ้า: สีที่วัดได้ (color_analysis) และคำแนะนำ (fashion_analysis)
  Future<int> saveFashionAnalysis(
    AnalysisResult result, {
    required String harmonyRules,
    required String suggestionsJson,
    required bool saveImage,
    Uint8List? imageBytes,
    DateTime? at,
  }) => saveColorAnalysis(
    result,
    saveImage: saveImage,
    imageBytes: imageBytes,
    at: at,
    details: (id) => _db
        .into(_db.fashionAnalysis)
        .insert(
          FashionAnalysisCompanion.insert(
            historyId: Value(id),
            mainHex: result.match.hex,
            mainName: result.match.reference.id,
            suggestionsJson: suggestionsJson,
            harmonyRule: harmonyRules,
          ),
        ),
  );

  /// บันทึกผลอาหาร: สีที่วัดได้ (color_analysis) และผลประเมิน (food_analysis)
  Future<int> saveFoodAnalysis(
    AnalysisResult result, {
    required String foodType,
    required String stage,
    required double confidence,
    required String explanation,
    required String summaryTh,
    required String summaryEn,
    required bool saveImage,
    Uint8List? imageBytes,
    DateTime? at,
  }) => saveColorAnalysis(
    result,
    saveImage: saveImage,
    imageBytes: imageBytes,
    at: at,
    summaryTh: summaryTh,
    summaryEn: summaryEn,
    details: (id) => _db
        .into(_db.foodAnalysis)
        .insert(
          FoodAnalysisCompanion.insert(
            historyId: Value(id),
            foodType: foodType,
            stage: stage,
            confidence: confidence,
            explanation: explanation,
            source: result.source,
          ),
        ),
  );

  /// บันทึกผลผู้ช่วยจราจรลง traffic_analysis
  ///
  /// [signal] คือ red / yellow / green / unknown สำหรับไฟจราจร
  /// หรือ curb_<เครื่องหมาย> สำหรับขอบทางเท้า เช่น curb_redWhite
  Future<int> saveTrafficAnalysis({
    required String signal,
    required double confidence,
    required String source,
    required String summaryTh,
    required String summaryEn,
    required bool saveImage,
    Uint8List? imageBytes,
    DateTime? at,
  }) async {
    final imagePath = saveImage && imageBytes != null
        ? await _images.save(imageBytes)
        : null;
    final now = (at ?? DateTime.now()).millisecondsSinceEpoch;
    try {
      return await _db.transaction(() async {
        final userId = await localUserId(_db);
        final id = await _db
            .into(_db.analysisHistory)
            .insert(
              AnalysisHistoryCompanion.insert(
                userId: userId,
                feature: 'traffic',
                imagePath: Value(imagePath),
                summaryTh: summaryTh,
                summaryEn: summaryEn,
                createdAt: now,
              ),
            );
        await _db
            .into(_db.trafficAnalysis)
            .insert(
              TrafficAnalysisCompanion.insert(
                historyId: Value(id),
                signal: signal,
                confidence: confidence,
                source: source,
              ),
            );
        return id;
      });
    } catch (_) {
      await _images.delete(imagePath);
      rethrow;
    }
  }

  /// ประวัติเรียงล่าสุดก่อน
  ///
  /// [query] ค้นจากชื่อสี (ไทย/อังกฤษ) [features] คือฟีเจอร์ที่ชื่อตรงกับ [query]
  /// (ให้ค้นด้วยประเภทฟีเจอร์ได้) [feature] กรองเฉพาะฟีเจอร์เดียว
  Stream<List<HistoryEntry>> watch({
    String query = '',
    Set<String> features = const {},
    String? feature,
  }) => _query(
    query: query,
    features: features,
    feature: feature,
  ).watch().asyncMap(_resolveImages);

  Future<List<HistoryEntry>> search({
    String query = '',
    Set<String> features = const {},
    String? feature,
  }) async => _resolveImages(
    await _query(query: query, features: features, feature: feature).get(),
  );

  /// รายการล่าสุดที่มีค่าสี (null = ยังไม่มี)
  Stream<HistoryEntry?> watchLastColor() => _query(
    query: '',
    features: const {},
    feature: null,
    lastColorOnly: true,
  ).watchSingleOrNull();

  /// เปลี่ยน path ภาพที่บันทึกไว้เป็นที่อยู่ปัจจุบันของไฟล์
  Future<List<HistoryEntry>> _resolveImages(List<HistoryEntry> entries) async =>
      [
        for (final e in entries)
          if (e.imagePath case final path?)
            e.withImagePath(await _images.resolve(path))
          else
            e,
      ];

  Selectable<HistoryEntry> _query({
    required String query,
    required Set<String> features,
    required String? feature,
    bool lastColorOnly = false,
  }) {
    final h = _db.analysisHistory;
    final c = _db.colorAnalysis;
    final ref = _db.colorReferences;
    final q = _db.select(h).join([
      leftOuterJoin(c, c.historyId.equalsExp(h.id)),
      leftOuterJoin(ref, ref.id.equalsExp(c.referenceId)),
    ]);
    if (feature != null) q.where(h.feature.equals(feature));
    final text = query.trim();
    if (text.isNotEmpty) {
      final pattern = '%${_escapeLike(text)}%';
      Expression<bool> cond =
          h.summaryTh.like(pattern, escapeChar: r'\') |
          h.summaryEn.like(pattern, escapeChar: r'\');
      if (features.isNotEmpty) cond = cond | h.feature.isIn(features);
      q.where(cond);
    }
    q.orderBy([OrderingTerm.desc(h.createdAt), OrderingTerm.desc(h.id)]);
    if (lastColorOnly) {
      q
        ..where(c.historyId.isNotNull())
        ..limit(1);
    }
    return q.map((row) {
      final hr = row.readTable(h);
      final cr = row.readTableOrNull(c);
      final rr = row.readTableOrNull(ref);
      return HistoryEntry(
        id: hr.id,
        feature: hr.feature,
        imagePath: hr.imagePath,
        summaryTh: hr.summaryTh,
        summaryEn: hr.summaryEn,
        createdAt: DateTime.fromMillisecondsSinceEpoch(hr.createdAt),
        color: cr == null
            ? null
            : SavedColor(
                r: cr.r,
                g: cr.g,
                b: cr.b,
                hex: cr.hex,
                deltaE: cr.deltaE,
                confidence: cr.confidence,
                referenceKey: rr?.key,
              ),
      );
    });
  }

  static String _escapeLike(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  /// ลบรายการเดียว พร้อมไฟล์ภาพ (ถ้ามี)
  Future<void> delete(int id) async {
    final row = await (_db.select(
      _db.analysisHistory,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (_db.delete(_db.analysisHistory)..where((t) => t.id.equals(id))).go();
    await _images.delete(row.imagePath);
  }

  /// ลบประวัติทั้งหมด พร้อมไฟล์ภาพทั้งหมด
  Future<void> deleteAll() async {
    final paths =
        await (_db.selectOnly(_db.analysisHistory)
              ..addColumns([_db.analysisHistory.imagePath]))
            .map((r) => r.read(_db.analysisHistory.imagePath))
            .get();
    await _db.delete(_db.analysisHistory).go();
    for (final path in paths) {
      await _images.delete(path);
    }
    await _images.deleteAll();
  }
}

final analysisHistoryRepositoryProvider = Provider<AnalysisHistoryRepository>(
  (ref) => AnalysisHistoryRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(historyImageStoreProvider),
  ),
);
