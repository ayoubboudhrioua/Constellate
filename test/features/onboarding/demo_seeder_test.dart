import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/domain/concept_status.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/concept_detail/data/drift_relation_repository.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/onboarding/domain/demo_seeder.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

final DateTime now = DateTime(2026, 12, 2, 10);

void main() {
  late AppDatabase db;
  late DemoSeeder seeder;
  late DriftReviewRepository reviews;
  late DriftConceptRepository concepts;

  setUp(() {
    db = newTestDatabase();
    concepts = DriftConceptRepository(db);
    reviews = DriftReviewRepository(db);
    seeder = DemoSeeder(
      concepts: concepts,
      courses: DriftCourseRepository(db, now: () => now),
      relations: DriftRelationRepository(db, now: () => now),
      reviews: reviews,
      sources: DriftSourceRepository(db, now: () => now),
      now: () => now,
    );
  });
  tearDown(() => db.close());

  test('seeds 2 courses, 12 concepts, 6 relations and every concept has an excerpt', () async {
    await seeder.seed();
    expect(await db.select(db.courses).get(), hasLength(2));
    expect(await db.select(db.concepts).get(), hasLength(12));
    expect(await db.select(db.conceptEdges).get(), hasLength(6));
    expect(await db.select(db.evidenceLinks).get(), hasLength(12));
  });

  test('Today gets a mix of every status', () async {
    await seeder.seed();
    final status = {
      for (final info in await reviews.getReviewInfos()) info.concept.name: info.statusAt(now),
    };
    expect(status, {
      'Routage': ConceptStatus.due,
      'Table de routage': ConceptStatus.fragile,
      'Métrique': ConceptStatus.none,
      'OSPF': ConceptStatus.fresh,
      'Distance administrative': ConceptStatus.stable,
      'RIP': ConceptStatus.due,
      'Passerelle par défaut': ConceptStatus.stable,
      'Masque de sous-réseau': ConceptStatus.due,
      'Handover': ConceptStatus.fragile,
      'Cellule': ConceptStatus.stable,
      'Station de base': ConceptStatus.fresh,
      'Réutilisation des fréquences': ConceptStatus.fragile,
    });
  });

  test('due concepts get honest French reasons', () async {
    await seeder.seed();
    final reasons = {
      for (final info in await reviews.getReviewInfos()) info.concept.name: info.reasonAt(now),
    };
    expect(reasons['RIP'], 'En retard de 2 jours : boîte 2');
    expect(reasons['Table de routage'], "À revoir aujourd'hui : 3 rappels difficiles récemment");
    expect(reasons['Masque de sous-réseau'], "À revoir aujourd'hui : prérequis de 1 autre concept");
    expect(reasons['OSPF'], "À revoir aujourd'hui : nouveau concept, première révision");
    expect(reasons['Métrique'], 'Prochaine révision demain');
  });

  test('a concept the student already has is linked, not duplicated', () async {
    await concepts.add(Concept(id: 'mine', name: 'ospf', definition: 'Ma définition', createdAt: now));
    await seeder.seed();

    expect(await db.select(db.concepts).get(), hasLength(12));
    expect((await concepts.getById('mine'))!.definition, 'Ma définition');
    final links = await db.select(db.courseConcepts).get();
    expect(links.where((l) => l.conceptId == 'mine'), hasLength(1));
  });
}
