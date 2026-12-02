import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/concept_detail/presentation/concept_detail_screen.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:constellate/features/sky/presentation/course_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_app.dart';

const ospfId = 'b360b75a-f803-46ee-9d60-b7762f123ceb';
final Finder ospfPlanet = find.bySemanticsLabel('OSPF, Nouveau');

/// Taps where the planet is: the map's own hit test finds it (planets ignore touches).
Future<void> tapAt(WidgetTester tester, Finder target, {bool long = false}) async {
  final center = tester.getCenter(target);
  long ? await tester.longPressAt(center) : await tester.tapAt(center);
  await tester.pumpAndSettle();
}

void main() {
  group('Galaxie', () {
    testWidgets('no course yet: an empty galaxy that offers to light a star', (tester) async {
      await pumpApp(tester, reduceMotion: true);
      expect(find.text('Ta galaxie est vide.'), findsOneWidget);
      expect(find.text('Allumer une étoile'), findsOneWidget);
    });

    testWidgets('every course is a star with its planets', (tester) async {
      await pumpApp(tester, seed: seedDemo, reduceMotion: true);
      expect(find.bySemanticsLabel('Cours Réseaux IP, 8 planètes'), findsOneWidget);
      expect(find.bySemanticsLabel('Cours Réseaux cellulaires, 4 planètes'), findsOneWidget);
      expect(ospfPlanet, findsOneWidget);
      expect(find.text('À revoir en priorité · 7'), findsOneWidget);
    });

    testWidgets('tap a planet: its Planète page', (tester) async {
      await pumpApp(tester, seed: seedDemo, reduceMotion: true);
      await tapAt(tester, ospfPlanet);
      expect(find.byType(ConceptDetailScreen), findsOneWidget);
    });

    testWidgets('long press a planet: a quick review of it', (tester) async {
      await pumpApp(tester, seed: seedDemo, reduceMotion: true);
      await tapAt(tester, ospfPlanet, long: true);
      final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
      expect(screen.conceptId, ospfId);
    });

    testWidgets('tap a star: its course', (tester) async {
      await pumpApp(tester, seed: seedDemo, reduceMotion: true);
      await tapAt(tester, find.bySemanticsLabel('Cours Réseaux IP, 8 planètes'));
      expect(find.byType(CourseScreen), findsOneWidget);
    });

    testWidgets('search a concept, open it', (tester) async {
      await pumpApp(tester, seed: seedDemo, reduceMotion: true);
      await tester.tap(find.bySemanticsLabel('Rechercher un concept'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'handov');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Handover').last);
      await tester.pumpAndSettle();
      expect(find.byType(ConceptDetailScreen), findsOneWidget);
    });

    testWidgets('« À revoir en priorité » starts the review', (tester) async {
      await pumpApp(tester, seed: seedDemo, reduceMotion: true);
      await tester.tap(find.text('À revoir en priorité · 7'));
      await tester.pumpAndSettle();
      expect(find.text('Table de routage · carte 1 sur 7'), findsOneWidget);
    });

    testWidgets('a course with 40 concepts: every planet is drawn', (tester) async {
      await pumpApp(tester, reduceMotion: true, seed: (db) async {
        final course = await DriftCourseRepository(db).create('Grand cours');
        for (var i = 0; i < 40; i++) {
          final id = 'concept-$i';
          await DriftConceptRepository(db)
              .add(Concept(id: id, name: 'Concept $i', definition: '', createdAt: testNow));
          await DriftCourseRepository(db).link(courseId: course.id, conceptId: id);
        }
      });
      expect(find.bySemanticsLabel(RegExp(r'^Concept \d+, Nouveau$')), findsNWidgets(40));
    });

    testWidgets('planets drift slowly unless animations are reduced', (tester) async {
      await pumpApp(tester, location: Routes.library, seed: seedDemo);
      await tester.tap(find.text('Galaxie'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final before = tester.getCenter(ospfPlanet);
      await tester.pump(const Duration(seconds: 2));
      final after = tester.getCenter(ospfPlanet);
      expect((after - before).distance, greaterThan(0));
      expect((after - before).distance, lessThanOrEqualTo(4)); // at most 2 dp each way
    });
  });

  group('Cours · étoile', () {
    Future<String> openCourse(WidgetTester tester) async {
      late String courseId;
      await pumpApp(tester, reduceMotion: true, seed: (db) async {
        await seedDemo(db);
        courseId = (await DriftCourseRepository(db).getCourses()).first.id;
      });
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.course(courseId));
      await tester.pumpAndSettle();
      return courseId;
    }

    testWidgets('the course, its planets and « Réviser Réseaux IP »', (tester) async {
      await openCourse(tester);
      expect(find.text('Étoile · cours'), findsOneWidget);
      expect(find.text('Réseaux IP'), findsWidgets);
      expect(find.text('8 planètes · 5 à revoir'), findsOneWidget);
      expect(find.textContaining('Réviser Réseaux IP'), findsOneWidget);
    });

    testWidgets('« Réviser Réseaux IP » reviews only this course', (tester) async {
      final courseId = await openCourse(tester);
      await tester.tap(find.textContaining('Réviser Réseaux IP'));
      await tester.pumpAndSettle();
      final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
      expect(screen.courseId, courseId);
      expect(find.textContaining('carte 1 sur 5'), findsOneWidget); // its 5 due concepts
    });

    testWidgets('the round + adds a concept to this course', (tester) async {
      await openCourse(tester);
      await tester.tap(find.bySemanticsLabel('Ajouter un concept à Réseaux IP'));
      await tester.pumpAndSettle();
      expect(find.text('Nouveau concept'), findsOneWidget);
    });
  });
}
