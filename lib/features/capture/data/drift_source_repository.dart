import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/row_mappers.dart';
import '../../../core/domain/source.dart';
import '../domain/source_repository.dart';

class DriftSourceRepository implements SourceRepository {
  DriftSourceRepository(this._db, {DateTime Function()? now, String Function()? newId})
      : _now = now ?? DateTime.now,
        _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final DateTime Function() _now;
  final String Function() _newId;

  @override
  Future<Source> create({required SourceType type, String? localPath, String? rawText}) async {
    final source = Source(
      id: _newId(),
      type: type,
      createdAt: _now(),
      localPath: localPath,
      rawText: rawText,
    );
    await _db.into(_db.sources).insert(SourcesCompanion.insert(
          id: source.id,
          type: type,
          localPath: Value(localPath),
          rawText: Value(rawText),
          createdAt: source.createdAt,
        ));
    return source;
  }

  @override
  Future<void> addEvidence({
    required String conceptId,
    required String sourceId,
    required String excerpt,
  }) =>
      _db.into(_db.evidenceLinks).insert(EvidenceLinksCompanion.insert(
            id: _newId(),
            conceptId: conceptId,
            sourceId: sourceId,
            excerpt: excerpt,
          ));

  /// evidence_links JOIN sources, for one concept.
  JoinedSelectStatement<HasResultSet, dynamic> _evidenceQuery(String conceptId) =>
      (_db.select(_db.evidenceLinks)..where((e) => e.conceptId.equals(conceptId))).join([
        innerJoin(_db.sources, _db.sources.id.equalsExp(_db.evidenceLinks.sourceId)),
      ])
        ..orderBy([OrderingTerm.desc(_db.sources.createdAt)]);

  List<Evidence> _toEvidence(List<TypedResult> rows) => [
        for (final row in rows)
          Evidence(
            id: row.readTable(_db.evidenceLinks).id,
            conceptId: row.readTable(_db.evidenceLinks).conceptId,
            excerpt: row.readTable(_db.evidenceLinks).excerpt,
            source: row.readTable(_db.sources).toDomain(),
          ),
      ];

  @override
  Stream<List<Evidence>> watchEvidence(String conceptId) =>
      _evidenceQuery(conceptId).watch().map(_toEvidence);

  @override
  Future<List<Evidence>> getEvidence(String conceptId) async =>
      _toEvidence(await _evidenceQuery(conceptId).get());
}
