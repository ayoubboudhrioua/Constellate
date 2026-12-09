import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/edge_type.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/core/domain/source.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime t0 = DateTime(2026, 12, 1, 9);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> addConcept(String id, String name) => db.into(db.concepts).insert(
        ConceptsCompanion.insert(
          id: id,
          name: name,
          normalizedName: name.trim().toLowerCase(),
          createdAt: t0,
        ),
      );

  Future<void> addReviewItem(String id, String conceptId) =>
      db.into(db.reviewItems).insert(
            ReviewItemsCompanion.insert(id: id, conceptId: conceptId, prompt: 'p', answer: 'a'),
          );

  test('schema version is 3 (courses.examDate) and foreign keys are enforced', () async {
    expect(db.schemaVersion, 3);
    final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(row.data.values.single, 1);
  });

  test('a concept name is unique once normalized', () async {
    await addConcept('a', 'OSPF');
    expect(() => addConcept('b', ' ospf '), throwsA(isA<SqliteException>()));
  });

  test('deleting a concept cascades only course links and evidence links', () async {
    await db.into(db.courses).insert(CoursesCompanion.insert(id: 'c', name: 'Réseaux', createdAt: t0));
    await addConcept('a', 'OSPF');
    await db.into(db.courseConcepts).insert(CourseConceptsCompanion.insert(courseId: 'c', conceptId: 'a'));
    await db.into(db.sources).insert(SourcesCompanion.insert(id: 's', type: SourceType.manual, createdAt: t0));
    await db.into(db.evidenceLinks).insert(
          EvidenceLinksCompanion.insert(id: 'e', conceptId: 'a', sourceId: 's', excerpt: 'x'),
        );

    await (db.delete(db.concepts)..where((c) => c.id.equals('a'))).go();

    expect(await db.select(db.courseConcepts).get(), isEmpty);
    expect(await db.select(db.evidenceLinks).get(), isEmpty);
    expect(await db.select(db.courses).get(), hasLength(1)); // the course stays
    expect(await db.select(db.sources).get(), hasLength(1)); // the source stays
  });

  test('a concept that still has a review item cannot be deleted (no cascade)', () async {
    await addConcept('a', 'OSPF');
    await addReviewItem('r', 'a');
    expect(
      () => (db.delete(db.concepts)..where((c) => c.id.equals('a'))).go(),
      throwsA(isA<SqliteException>()),
    );
  });

  test('review_events is append-only: an UPDATE is refused', () async {
    await addConcept('a', 'OSPF');
    await addReviewItem('r', 'a');
    await db.into(db.reviewEvents).insert(
          ReviewEventsCompanion.insert(id: 'e1', reviewItemId: 'r', grade: Grade.good, reviewedAt: t0),
        );

    expect(
      () => (db.update(db.reviewEvents)..where((e) => e.id.equals('e1')))
          .write(const ReviewEventsCompanion(grade: Value(Grade.easy))),
      throwsA(isA<SqliteException>()),
    );
  });

  test('a relation to itself or a duplicate relation is refused', () async {
    await addConcept('a', 'OSPF');
    await addConcept('b', 'RIP');
    ConceptEdgesCompanion edge(String id, String from, String to) => ConceptEdgesCompanion.insert(
          id: id, fromConceptId: from, toConceptId: to, type: EdgeType.contrastsWith, createdAt: t0);

    await db.into(db.conceptEdges).insert(edge('e1', 'a', 'b'));
    expect(() => db.into(db.conceptEdges).insert(edge('e2', 'a', 'b')), throwsA(isA<SqliteException>()));
    expect(() => db.into(db.conceptEdges).insert(edge('e3', 'a', 'a')), throwsA(isA<SqliteException>()));
  });

  test('box must stay between 1 and 5', () async {
    await addConcept('a', 'OSPF');
    await addReviewItem('r', 'a');
    expect(
      () => db.into(db.scheduleStates).insert(ScheduleStatesCompanion.insert(
            reviewItemId: 'r', box: 6, dueAt: t0, algoVersion: 'leitner-v1')),
      throwsA(isA<SqliteException>()),
    );
  });
}
