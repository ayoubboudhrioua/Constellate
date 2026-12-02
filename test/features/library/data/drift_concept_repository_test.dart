import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/domain/edge_type.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/core/domain/source.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/concept_detail/data/drift_relation_repository.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/library/domain/concept_repository.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_database.dart';

final DateTime t0 = DateTime(2026, 12, 1, 9);

Concept concept(String id, String name, {String definition = ''}) =>
    Concept(id: id, name: name, definition: definition, createdAt: t0);

void main() {
  late AppDatabase db;
  late DriftConceptRepository concepts;
  late DriftCourseRepository courses;
  late DriftRelationRepository relations;
  late DriftReviewRepository reviews;
  late DriftSourceRepository sources;

  setUp(() {
    db = newTestDatabase();
    concepts = DriftConceptRepository(db, newId: sequentialIds('item'));
    courses = DriftCourseRepository(db, now: () => t0, newId: sequentialIds('course'));
    relations = DriftRelationRepository(db, now: () => t0, newId: sequentialIds('edge'));
    reviews = DriftReviewRepository(db, newId: sequentialIds('event'));
    sources = DriftSourceRepository(db, now: () => t0, newId: sequentialIds('src'));
  });
  tearDown(() => db.close());

  group('add', () {
    test('creates the concept with its review card, in box 1, due at creation', () async {
      await concepts.add(concept('ospf', ' OSPF ', definition: 'État de liens'));

      expect((await concepts.getById('ospf'))!.name, 'OSPF'); // trimmed
      final info = (await reviews.getReviewInfos()).single;
      expect(info.prompt, 'OSPF');
      expect(info.answer, 'État de liens');
      expect(info.schedule.box, 1);
      expect(info.schedule.dueAt, t0);
      expect(info.schedule.isNew, isTrue);
    });

    test('refuses a duplicate name (case and spaces ignored) and writes nothing', () async {
      await concepts.add(concept('ospf', 'OSPF'));
      await expectLater(
        concepts.add(concept('other', '  ospf')),
        throwsA(isA<DuplicateConceptException>()
            .having((e) => e.existing.id, 'existing', 'ospf')),
      );
      expect(await concepts.getAll(), hasLength(1));
      expect(await db.select(db.reviewItems).get(), hasLength(1));
    });

    test('watchAll emits the new list after each change', () async {
      // Broadcast: we can wait for "the next value" several times on one subscription.
      final names = concepts
          .watchAll()
          .map((list) => list.map((c) => c.name).toList())
          .asBroadcastStream();
      expect(await names.first, isEmpty);

      final next = names.first;
      await concepts.add(concept('rip', 'RIP'));
      expect(await next, ['RIP']);

      final after = names.first;
      await concepts.add(concept('ospf', 'OSPF'));
      expect(await after, ['OSPF', 'RIP']); // sorted by name
    });
  });

  group('update', () {
    test('keeps the review card in sync', () async {
      await concepts.add(concept('rip', 'RIP'));
      await concepts.update(concept('rip', 'RIPv2', definition: 'Vecteur de distance'));

      final info = (await reviews.getReviewInfos()).single;
      expect(info.prompt, 'RIPv2');
      expect(info.answer, 'Vecteur de distance');
    });

    test('refuses the name of another concept', () async {
      await concepts.add(concept('rip', 'RIP'));
      await concepts.add(concept('ospf', 'OSPF'));
      expect(() => concepts.update(concept('rip', 'ospf')),
          throwsA(isA<DuplicateConceptException>()));
    });
  });

  test('delete removes the card, history and relations; the course stays', () async {
    await concepts.add(concept('ospf', 'OSPF'));
    await concepts.add(concept('rip', 'RIP'));
    final course = await courses.create('Réseaux IP');
    await courses.link(courseId: course.id, conceptId: 'ospf');
    await relations.add(fromConceptId: 'rip', toConceptId: 'ospf', type: EdgeType.contrastsWith);
    final info = (await reviews.getReviewInfos()).firstWhere((i) => i.concept.id == 'ospf');
    await reviews.recordGrade(reviewItemId: info.reviewItemId, grade: Grade.good, at: t0);

    await concepts.delete('ospf');

    expect(await concepts.getById('ospf'), isNull);
    expect(await relations.getAll(), isEmpty);
    expect(await courses.getLinks(), isEmpty);
    expect(await db.select(db.reviewEvents).get(), isEmpty);
    expect(await courses.getCourses(), hasLength(1));
    expect((await reviews.getReviewInfos()).map((i) => i.concept.id), ['rip']);
  });

  group('merge', () {
    test('moves courses, evidence, relations and the definition, then deletes the duplicate',
        () async {
      await concepts.add(concept('routage', 'Routage'));
      await concepts.add(concept('routage-ip', 'Routage IP', definition: 'Choix du chemin'));
      await concepts.add(concept('ospf', 'OSPF'));
      final ip = await courses.create('Réseaux IP');
      final archi = await courses.create('Architecture');
      await courses.link(courseId: ip.id, conceptId: 'routage', importance: 0.3);
      await courses.link(courseId: ip.id, conceptId: 'routage-ip', importance: 0.9);
      await courses.link(courseId: archi.id, conceptId: 'routage-ip');
      final source = await sources.create(type: SourceType.manual, rawText: 'notes');
      await sources.addEvidence(conceptId: 'routage-ip', sourceId: source.id, excerpt: 'chemin');
      await relations.add(
          fromConceptId: 'routage-ip', toConceptId: 'ospf', type: EdgeType.prerequisiteOf);
      // Would become "Routage → Routage": dropped.
      await relations.add(
          fromConceptId: 'routage-ip', toConceptId: 'routage', type: EdgeType.similarTo);

      await concepts.merge(keepId: 'routage', removeId: 'routage-ip');

      expect(await concepts.getById('routage-ip'), isNull);
      expect((await concepts.getById('routage'))!.definition, 'Choix du chemin');
      final links = await courses.getLinks();
      expect(links.map((l) => l.courseId).toSet(), {ip.id, archi.id});
      expect(links.firstWhere((l) => l.courseId == ip.id).importance, 0.9); // the higher one
      expect((await sources.getEvidence('routage')).single.excerpt, 'chemin');
      final remaining = await relations.getAll();
      expect(remaining, hasLength(1));
      expect(remaining.single.fromConceptId, 'routage');
      expect(remaining.single.toConceptId, 'ospf');
    });

    test('a relation that already exists on the kept concept is not duplicated', () async {
      await concepts.add(concept('a', 'A'));
      await concepts.add(concept('a2', 'A bis'));
      await concepts.add(concept('b', 'B'));
      await relations.add(fromConceptId: 'a', toConceptId: 'b', type: EdgeType.contrastsWith);
      await relations.add(fromConceptId: 'b', toConceptId: 'a2', type: EdgeType.contrastsWith);

      await concepts.merge(keepId: 'a', removeId: 'a2');

      expect(await relations.getAll(), hasLength(1));
    });
  });
}
