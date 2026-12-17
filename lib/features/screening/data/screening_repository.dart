import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/database_seeder.dart';
import '../application/screening_scorer.dart';

/// บันทึกผลคัดกรองลงตาราง vision_screening_results
class ScreeningRepository {
  ScreeningRepository(this._db);

  final AppDatabase _db;

  Future<int> save(ScreeningResult result, {DateTime? at}) async {
    final userId = await localUserId(_db);
    return _db
        .into(_db.visionScreeningResults)
        .insert(
          VisionScreeningResultsCompanion.insert(
            userId: userId,
            totalPlates: result.total,
            correct: result.correct,
            suggestedProfile: result.suggestedProfile?.name ?? 'none',
            answersJson: jsonEncode({
              'outcome': result.outcome.name,
              'answers': [for (final a in result.answers) a.toJson()],
            }),
            createdAt: (at ?? DateTime.now()).millisecondsSinceEpoch,
          ),
        );
  }

  Future<List<VisionScreeningResult>> all() => (_db.select(
    _db.visionScreeningResults,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
}

final screeningRepositoryProvider = Provider<ScreeningRepository>(
  (ref) => ScreeningRepository(ref.watch(appDatabaseProvider)),
);
