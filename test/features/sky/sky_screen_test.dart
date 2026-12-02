import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/concept_detail/presentation/concept_detail_screen.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_app.dart';

final Finder ospfPlanet = find.bySemanticsLabel('OSPF, Nouveau');

Future<void> tapPlanet(WidgetTester tester, Finder planet) async {
  // Goes through the sky's own hit test (the planet widgets ignore touches).
  await tester.tapAt(tester.getCenter(planet));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no course yet: an empty sky that points to the library', (tester) async {
    await pumpApp(tester, location: Routes.sky, reduceMotion: true);
    expect(find.text('Ton ciel est vide.\nCrée un cours dans la Bibliothèque.'), findsOneWidget);
  });

  testWidgets('the first course is shown with its plate caption and planets', (tester) async {
    await pumpApp(tester, location: Routes.sky, seed: seedDemo, reduceMotion: true);

    expect(find.text('PL. 01 — RÉSEAUX IP · 8 CONCEPTS'), findsOneWidget);
    expect(ospfPlanet, findsOneWidget);
    expect(find.bySemanticsLabel('Table de routage, Fragile'), findsOneWidget);
    expect(find.text('PRÉREQUIS'), findsNothing); // labels are painted, not widgets
  });

  testWidgets('course chips switch the constellation', (tester) async {
    await pumpApp(tester, location: Routes.sky, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.text('Réseaux cellulaires'));
    await tester.pumpAndSettle();
    expect(find.text('PL. 02 — RÉSEAUX CELLULAIRES · 4 CONCEPTS'), findsOneWidget);
    expect(find.bySemanticsLabel('Handover, Fragile'), findsOneWidget);
  });

  testWidgets('/sky/:courseId opens that course', (tester) async {
    late String courseId;
    await pumpApp(tester, reduceMotion: true, location: Routes.sky, seed: (db) async {
      await seedDemo(db);
      courseId = (await DriftCourseRepository(db).getCourses()).last.id;
    });
    // The id is only known after seeding, so navigate like a deep link would.
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.skyCourse(courseId));
    await tester.pumpAndSettle();
    expect(find.text('PL. 02 — RÉSEAUX CELLULAIRES · 4 CONCEPTS'), findsOneWidget);
  });

  testWidgets('tap a planet: sheet with « Ouvrir » and « Réviser maintenant »', (tester) async {
    await pumpApp(tester, location: Routes.sky, seed: seedDemo, reduceMotion: true);

    await tapPlanet(tester, ospfPlanet);
    expect(find.text('CONCEPT · RÉSEAUX IP'), findsOneWidget);
    expect(find.text('BOX 1 · 3 RELATIONS'), findsOneWidget);

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    expect(find.byType(ConceptDetailScreen), findsOneWidget);
  });

  testWidgets('« Réviser maintenant » opens a session for that concept', (tester) async {
    await pumpApp(tester, location: Routes.sky, seed: seedDemo, reduceMotion: true);
    await tapPlanet(tester, ospfPlanet);
    await tester.tap(find.text('Réviser maintenant'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
    expect(screen.conceptId, 'b360b75a-f803-46ee-9d60-b7762f123ceb');
  });

  testWidgets('tapping empty sky opens nothing', (tester) async {
    await pumpApp(tester, location: Routes.sky, seed: seedDemo, reduceMotion: true);
    await tester.tapAt(const Offset(20, 200));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('list view: the same concepts, with status chips', (tester) async {
    await pumpApp(tester, location: Routes.sky, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.byTooltip('Vue liste'));
    await tester.pumpAndSettle();
    expect(find.text('Routage'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Statut : Fragile')), findsWidgets);
    await tester.tap(find.byTooltip('Vue ciel'));
    await tester.pumpAndSettle();
    expect(ospfPlanet, findsOneWidget);
  });

  testWidgets('a course with 40 concepts: every planet is drawn and tappable', (tester) async {
    await pumpApp(tester, location: Routes.sky, reduceMotion: true, seed: (db) async {
      final course = await DriftCourseRepository(db).create('Grand cours');
      final concepts = DriftConceptRepository(db);
      for (var i = 0; i < 40; i++) {
        final id = 'concept-$i';
        await concepts.add(Concept(id: id, name: 'Concept $i', definition: '', createdAt: testNow));
        await DriftCourseRepository(db).link(courseId: course.id, conceptId: id);
      }
    });

    expect(find.text('PL. 01 — GRAND COURS · 40 CONCEPTS'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Concept \d+, Nouveau$')), findsNWidgets(40));
    await tapPlanet(tester, find.bySemanticsLabel('Concept 7, Nouveau'));
    expect(find.text('Concept 7'), findsOneWidget);
  });

  testWidgets('planets drift slowly unless animations are reduced', (tester) async {
    await pumpApp(tester, location: Routes.library, seed: seedDemo);
    await tester.tap(find.text('CIEL'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final before = tester.getCenter(ospfPlanet);
    await tester.pump(const Duration(seconds: 2));
    final after = tester.getCenter(ospfPlanet);
    expect((after - before).distance, greaterThan(0));
    expect((after - before).distance, lessThanOrEqualTo(4)); // at most 2 dp each way
  });
}
