import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/domain/concept_status.dart';
import 'package:constellate/core/domain/edge_type.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/core/domain/source.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/concept_detail/data/drift_relation_repository.dart';
import 'package:constellate/features/concept_detail/domain/relation_repository.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:constellate/features/review/domain/concept_review_info.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_database.dart';

final DateTime t0 = DateTime(2026, 12, 1, 9);

void main() {
  late AppDatabase db;
  late DriftConceptRepository concepts;
  late DriftCourseRepository courses;
  late DriftRelationRepository relations;
  late DriftReviewRepository reviews;

  setUp(() async {
    db = newTestDatabase();
    concepts = DriftConceptRepository(db, newId: sequentialIds('item'));
    courses = DriftCourseRepository(db, now: () => t0, newId: sequentialIds('course'));
    relations = DriftRelationRepository(db, now: () => t0, newId: sequentialIds('edge'));
    reviews = DriftReviewRepository(db, newId: sequentialIds('event'));
    for (final name in ['OSPF', 'RIP', 'Table de routage']) {
      await concepts.add(Concept(id: name, name: name, definition: '', createdAt: t0));
    }
  });
  tearDown(() => db.close());

  Future<ConceptReviewInfo> info(String conceptId) async =>
      (await reviews.getReviewInfos()).firstWhere((i) => i.concept.id == conceptId);

  group('recordGrade', () {
    test('appends the event and moves the schedule, in one go', () async {
      final ospf = await info('OSPF');
      final next = await reviews.recordGrade(
          reviewItemId: ospf.reviewItemId, grade: Grade.good, at: t0);

      expect(next.box, 2);
      expect(next.dueAt, t0.add(const Duration(days: 1)));
      final after = await info('OSPF');
      expect(after.schedule.box, 2);
      expect(after.schedule.lastReviewedAt, t0);
      expect(after.recentGrades, [Grade.good]);
      expect(await db.select(db.reviewEvents).get(), hasLength(1));
    });

    test('again sends back to box 1 and counts a lapse', () async {
      final rip = await info('RIP');
      await reviews.recordGrade(reviewItemId: rip.reviewItemId, grade: Grade.easy, at: t0);
      await reviews.recordGrade(
          reviewItemId: rip.reviewItemId, grade: Grade.again, at: t0.add(const Duration(days: 3)));

      final after = await info('RIP');
      expect(after.schedule.box, 1);
      expect(after.schedule.lapses, 1);
    });

    test('an unknown review card fails and writes nothing (transaction)', () async {
      await expectLater(
        reviews.recordGrade(reviewItemId: 'nope', grade: Grade.good, at: t0),
        throwsA(isA<StateError>()),
      );
      expect(await db.select(db.reviewEvents).get(), isEmpty);
    });

    test('a review clears « Revoir en priorité »', () async {
      await reviews.setFlagged('OSPF', true);
      expect((await info('OSPF')).flagged, isTrue);

      await reviews.recordGrade(
          reviewItemId: (await info('OSPF')).reviewItemId, grade: Grade.hard, at: t0);
      expect((await info('OSPF')).flagged, isFalse);
    });
  });

  test('review infos gather importance, prerequisites and the last 5 grades', () async {
    final ip = await courses.create('Réseaux IP');
    final archi = await courses.create('Architecture');
    await courses.link(courseId: ip.id, conceptId: 'Table de routage', importance: 0.4);
    await courses.link(courseId: archi.id, conceptId: 'Table de routage', importance: 0.8);
    await relations.add(
        fromConceptId: 'Table de routage', toConceptId: 'OSPF', type: EdgeType.prerequisiteOf);
    await relations.add(
        fromConceptId: 'Table de routage', toConceptId: 'RIP', type: EdgeType.prerequisiteOf);
    // similarTo is never a prerequisite: it must not count.
    expect(
      await relations.add(
          fromConceptId: 'Table de routage', toConceptId: 'RIP', type: EdgeType.similarTo),
      AddRelationResult.added,
    );
    final itemId = (await info('Table de routage')).reviewItemId;
    final grades = [Grade.again, Grade.good, Grade.hard, Grade.good, Grade.hard, Grade.good];
    for (final (i, grade) in grades.indexed) {
      await reviews.recordGrade(
          reviewItemId: itemId, grade: grade, at: t0.add(Duration(hours: i)));
    }

    final table = await info('Table de routage');
    expect(table.importance, 0.8);
    expect(table.courseIds.toSet(), {ip.id, archi.id});
    expect(table.prerequisiteOutDegree, 2);
    expect(table.recentGrades, grades.sublist(1)); // only the last 5
    expect(table.statusAt(t0), ConceptStatus.fragile); // 2 hard in the last 5
    expect((await info('OSPF')).importance, 0.5); // no course → default
    expect((await info('OSPF')).statusAt(t0), ConceptStatus.fresh);
  });

  test('watchReviewInfos re-emits when a grade is recorded', () async {
    final itemId = (await info('OSPF')).reviewItemId;
    final boxes = reviews
        .watchReviewInfos()
        .map((infos) => infos.firstWhere((i) => i.concept.id == 'OSPF').schedule.box)
        .asBroadcastStream();
    expect(await boxes.first, 1);

    final next = boxes.first;
    await reviews.recordGrade(reviewItemId: itemId, grade: Grade.good, at: t0);
    expect(await next, 2);
  });

  test('history and review dates', () async {
    final itemId = (await info('RIP')).reviewItemId;
    await reviews.recordGrade(reviewItemId: itemId, grade: Grade.hard, at: t0);
    await reviews.recordGrade(
        reviewItemId: itemId, grade: Grade.good, at: t0.add(const Duration(days: 1)));

    final history = await reviews.watchHistory('RIP').first;
    expect(history.map((e) => e.grade), [Grade.hard, Grade.good]);
    expect(await reviews.watchReviewDates().first, hasLength(2));
  });

  group('sources', () {
    test('evidence is listed with its source', () async {
      final sources = DriftSourceRepository(db, now: () => t0, newId: sequentialIds('src'));
      final photo = await sources.create(
          type: SourceType.photo, localPath: '/data/photo.jpg', rawText: 'OSPF\nRIP');
      await sources.addEvidence(conceptId: 'OSPF', sourceId: photo.id, excerpt: 'OSPF');

      final evidence = await sources.getEvidence('OSPF');
      expect(evidence.single.excerpt, 'OSPF');
      expect(evidence.single.source.type, SourceType.photo);
      expect(evidence.single.source.localPath, '/data/photo.jpg');
    });
  });

  group('relations', () {
    test('self, duplicate and reversed symmetric relations are refused', () async {
      expect(await relations.add(fromConceptId: 'RIP', toConceptId: 'RIP', type: EdgeType.partOf),
          AddRelationResult.selfRelation);
      expect(
          await relations.add(
              fromConceptId: 'RIP', toConceptId: 'OSPF', type: EdgeType.contrastsWith),
          AddRelationResult.added);
      expect(
          await relations.add(
              fromConceptId: 'OSPF', toConceptId: 'RIP', type: EdgeType.contrastsWith),
          AddRelationResult.duplicate);
      // A directional type in the other direction is a different relation.
      expect(
          await relations.add(
              fromConceptId: 'OSPF', toConceptId: 'RIP', type: EdgeType.prerequisiteOf),
          AddRelationResult.added);

      final all = await relations.getAll();
      await relations.remove(all.first.id);
      expect(await relations.getAll(), hasLength(1));
    });
  });
}
