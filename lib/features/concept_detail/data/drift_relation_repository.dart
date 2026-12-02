import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/row_mappers.dart';
import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/edge_type.dart';
import '../domain/relation_repository.dart';

class DriftRelationRepository implements RelationRepository {
  DriftRelationRepository(this._db, {DateTime Function()? now, String Function()? newId})
      : _now = now ?? DateTime.now,
        _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final DateTime Function() _now;
  final String Function() _newId;

  @override
  Stream<List<ConceptRelation>> watchAll() => _db
      .select(_db.conceptEdges)
      .watch()
      .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<List<ConceptRelation>> getAll() async =>
      [for (final row in await _db.select(_db.conceptEdges).get()) row.toDomain()];

  @override
  Future<AddRelationResult> add({
    required String fromConceptId,
    required String toConceptId,
    required EdgeType type,
  }) =>
      _db.transaction(() async {
        if (fromConceptId == toConceptId) return AddRelationResult.selfRelation;
        final existing = await getAll();
        if (existing.any((r) =>
            isSameRelation(r, from: fromConceptId, to: toConceptId, type: type))) {
          return AddRelationResult.duplicate;
        }
        await _db.into(_db.conceptEdges).insert(ConceptEdgesCompanion.insert(
              id: _newId(),
              fromConceptId: fromConceptId,
              toConceptId: toConceptId,
              type: type,
              createdAt: _now(),
            ));
        return AddRelationResult.added;
      });

  @override
  Future<void> remove(String relationId) =>
      (_db.delete(_db.conceptEdges)..where((e) => e.id.equals(relationId))).go();
}
