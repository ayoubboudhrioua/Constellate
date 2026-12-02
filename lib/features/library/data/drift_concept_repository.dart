import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/row_mappers.dart';
import '../../../core/domain/concept.dart';
import '../../../core/domain/concept_relation.dart';
import '../../review/domain/leitner_scheduler.dart';
import '../domain/concept_repository.dart';

/// Concepts in SQLite. Every write that touches several tables runs in one
/// transaction: either everything is saved, or nothing is.
class DriftConceptRepository implements ConceptRepository {
  DriftConceptRepository(this._db, {String Function()? newId})
      : _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  SimpleSelectStatement<$ConceptsTable, ConceptRow> _allSorted() =>
      _db.select(_db.concepts)..orderBy([(c) => OrderingTerm.asc(c.normalizedName)]);

  @override
  Future<List<Concept>> getAll() async =>
      [for (final row in await _allSorted().get()) row.toDomain()];

  @override
  Stream<List<Concept>> watchAll() =>
      _allSorted().watch().map((rows) => [for (final row in rows) row.toDomain()]);

  SimpleSelectStatement<$ConceptsTable, ConceptRow> _byId(String id) =>
      _db.select(_db.concepts)..where((c) => c.id.equals(id));

  @override
  Future<Concept?> getById(String id) async => (await _byId(id).getSingleOrNull())?.toDomain();

  @override
  Stream<Concept?> watchById(String id) =>
      _byId(id).watchSingleOrNull().map((row) => row?.toDomain());

  @override
  Future<Concept?> findByName(String name) async {
    final row = await (_db.select(_db.concepts)
          ..where((c) => c.normalizedName.equals(normalizeConceptName(name))))
        .getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<void> add(Concept concept) => _db.transaction(() async {
        final existing = await findByName(concept.name);
        if (existing != null) throw DuplicateConceptException(existing);

        await _db.into(_db.concepts).insert(ConceptsCompanion.insert(
              id: concept.id,
              name: concept.name.trim(),
              normalizedName: concept.normalizedName,
              definition: Value(concept.definition),
              createdAt: concept.createdAt,
            ));

        // Its review card: the name on the front, the definition on the back.
        final reviewItemId = _newId();
        await _db.into(_db.reviewItems).insert(ReviewItemsCompanion.insert(
              id: reviewItemId,
              conceptId: concept.id,
              prompt: concept.name.trim(),
              answer: concept.definition,
            ));

        // A new concept starts in box 1, due at its creation time.
        final start = LeitnerScheduler(now: () => concept.createdAt).start(reviewItemId);
        await _db.into(_db.scheduleStates).insert(ScheduleStatesCompanion.insert(
              reviewItemId: reviewItemId,
              box: start.box,
              dueAt: start.dueAt,
              algoVersion: start.algoVersion,
            ));
      });

  @override
  Future<void> update(Concept concept) => _db.transaction(() async {
        final existing = await findByName(concept.name);
        if (existing != null && existing.id != concept.id) {
          throw DuplicateConceptException(existing);
        }
        final changed = await (_db.update(_db.concepts)..where((c) => c.id.equals(concept.id)))
            .write(ConceptsCompanion(
          name: Value(concept.name.trim()),
          normalizedName: Value(concept.normalizedName),
          definition: Value(concept.definition),
        ));
        if (changed == 0) throw StateError('No concept with id ${concept.id}');

        // Keep the review card in sync with the concept.
        await (_db.update(_db.reviewItems)..where((r) => r.conceptId.equals(concept.id)))
            .write(ReviewItemsCompanion(
          prompt: Value(concept.name.trim()),
          answer: Value(concept.definition),
        ));
      });

  @override
  Future<void> delete(String id) => _db.transaction(() => _deleteConcept(id));

  /// The rows that reference a concept without cascading (review card, its
  /// schedule and history, relations) are removed first; then deleting the
  /// concept cascades to its course links and evidence links.
  Future<void> _deleteConcept(String id) async {
    final itemIds = await (_db.selectOnly(_db.reviewItems)
          ..addColumns([_db.reviewItems.id])
          ..where(_db.reviewItems.conceptId.equals(id)))
        .map((row) => row.read(_db.reviewItems.id)!)
        .get();
    await (_db.delete(_db.scheduleStates)..where((s) => s.reviewItemId.isIn(itemIds))).go();
    await (_db.delete(_db.reviewEvents)..where((e) => e.reviewItemId.isIn(itemIds))).go();
    await (_db.delete(_db.reviewItems)..where((r) => r.conceptId.equals(id))).go();
    await (_db.delete(_db.conceptEdges)
          ..where((e) => e.fromConceptId.equals(id) | e.toConceptId.equals(id)))
        .go();
    await (_db.delete(_db.concepts)..where((c) => c.id.equals(id))).go();
  }

  @override
  Future<void> merge({required String keepId, required String removeId}) {
    if (keepId == removeId) return Future.value();
    return _db.transaction(() async {
      final keep = await getById(keepId);
      final remove = await getById(removeId);
      if (keep == null || remove == null) throw StateError('Unknown concept');

      await _moveCourseLinks(keepId, removeId);

      // Evidence: same passages, now justifying the kept concept.
      await (_db.update(_db.evidenceLinks)..where((e) => e.conceptId.equals(removeId)))
          .write(EvidenceLinksCompanion(conceptId: Value(keepId)));

      await _moveRelations(keepId, removeId);

      if (keep.definition.isEmpty && remove.definition.isNotEmpty) {
        await update(keep.copyWith(definition: remove.definition));
      }
      await _deleteConcept(removeId);
    });
  }

  /// Links the kept concept to every course of the removed one (keeping the
  /// higher importance when both were in the same course).
  Future<void> _moveCourseLinks(String keepId, String removeId) async {
    final links = await _db.select(_db.courseConcepts).get();
    final keptImportance = {
      for (final l in links)
        if (l.conceptId == keepId) l.courseId: l.importance,
    };
    for (final link in links.where((l) => l.conceptId == removeId)) {
      final importance = max(link.importance, keptImportance[link.courseId] ?? 0);
      await _db.into(_db.courseConcepts).insertOnConflictUpdate(CourseConceptsCompanion.insert(
            courseId: link.courseId,
            conceptId: keepId,
            importance: Value(importance),
          ));
    }
  }

  /// Re-points every relation of the removed concept to the kept one, skipping
  /// relations that would become "kept → kept" or duplicate an existing one.
  Future<void> _moveRelations(String keepId, String removeId) async {
    final all = [for (final row in await _db.select(_db.conceptEdges).get()) row.toDomain()];
    final kept = all.where((r) => !r.touches(removeId)).toList();
    for (final relation in all.where((r) => r.touches(removeId))) {
      final from = relation.fromConceptId == removeId ? keepId : relation.fromConceptId;
      final to = relation.toConceptId == removeId ? keepId : relation.toConceptId;
      final duplicate = kept.any((k) => isSameRelation(k, from: from, to: to, type: relation.type));
      if (from == to || duplicate) continue; // dropped with the removed concept
      await (_db.update(_db.conceptEdges)..where((e) => e.id.equals(relation.id)))
          .write(ConceptEdgesCompanion(fromConceptId: Value(from), toConceptId: Value(to)));
      kept.add(ConceptRelation(
        id: relation.id,
        fromConceptId: from,
        toConceptId: to,
        type: relation.type,
        createdAt: relation.createdAt,
      ));
    }
  }
}
