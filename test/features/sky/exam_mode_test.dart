import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_app.dart';

/// The demo, with « Réseaux IP »'s exam on [exam] (or none). Returns the course id through [onId].
Future<void> Function(AppDatabase) demoWithExam(DateTime? exam, void Function(String id) onId) => (db) async {
      await seedDemo(db);
      final courses = DriftCourseRepository(db, now: () => testNow);
      final ip = (await courses.getCourses()).firstWhere((c) => c.name == 'Réseaux IP');
      if (exam != null) await courses.setExamDate(ip.id, exam);
      onId(ip.id);
    };

Future<int> answersRecorded(AppDatabase db) async => (await db.select(db.reviewEvents).get()).length;

void main() {
  // testNow is Wednesday 2 December 2026.

  group('course page', () {
    testWidgets('« Préparer un examen » → pick a day → the exam card', (tester) async {
      late String id;
      await pumpApp(tester, reduceMotion: true, seed: demoWithExam(null, (v) => id = v));
      GoRouterHelper(tester).push(Routes.course(id));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Préparer un examen'));
      await tester.pumpAndSettle();
      expect(find.text('Date de l\'examen'), findsOneWidget); // Android's date picker
      await tester.tap(find.text('Enregistrer')); // proposed: in a week
      await tester.pumpAndSettle();

      expect(find.text('Examen le mercredi 9 décembre · J-7'), findsOneWidget);
      expect(find.text('Révision d\'examen · 8 cartes'), findsOneWidget); // all 8 planets of Réseaux IP
      expect(find.text('Préparer un examen'), findsNothing);
    });

    testWidgets('« Retirer l\'examen »: back to « Préparer un examen »', (tester) async {
      late String id;
      await pumpApp(tester, reduceMotion: true, seed: demoWithExam(DateTime(2026, 12, 7), (v) => id = v));
      GoRouterHelper(tester).push(Routes.course(id));
      await tester.pumpAndSettle();

      expect(find.text('Examen le lundi 7 décembre · J-5'), findsOneWidget);
      await tester.tap(find.text('Retirer l\'examen'));
      await tester.pumpAndSettle();
      expect(find.text('Préparer un examen'), findsOneWidget);
    });

    testWidgets('a past exam is gone by itself: « Préparer un examen » again', (tester) async {
      late String id;
      await pumpApp(tester, reduceMotion: true, seed: demoWithExam(DateTime(2026, 12, 1), (v) => id = v));
      GoRouterHelper(tester).push(Routes.course(id));
      await tester.pumpAndSettle();

      expect(find.text('Préparer un examen'), findsOneWidget);
      expect(find.textContaining('Examen le'), findsNothing);
    });
  });

  group('Liste', () {
    testWidgets('an exam in 5 days: the countdown chip', (tester) async {
      await pumpApp(tester, location: Routes.today, seed: demoWithExam(DateTime(2026, 12, 7), (_) {}));
      expect(find.text('Examen Réseaux IP · J-5'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Examen Réseaux IP dans 5 jours')), findsOneWidget);
    });

    testWidgets('on the day itself: « aujourd\'hui »', (tester) async {
      await pumpApp(tester, location: Routes.today, seed: demoWithExam(DateTime(2026, 12, 2), (_) {}));
      expect(find.text('Examen Réseaux IP · aujourd\'hui'), findsOneWidget);
    });

    testWidgets('more than 14 days ahead, or past: no chip', (tester) async {
      await pumpApp(tester, location: Routes.today, seed: demoWithExam(DateTime(2026, 12, 17), (_) {}));
      expect(find.textContaining('Examen Réseaux IP'), findsNothing);
    });

    testWidgets('past exam: no chip', (tester) async {
      await pumpApp(tester, location: Routes.today, seed: demoWithExam(DateTime(2026, 12, 1), (_) {}));
      expect(find.textContaining('Examen Réseaux IP'), findsNothing);
    });
  });

  group('« Révision d\'examen »', () {
    testWidgets('the chip opens it: every planet of the course, answers recorded as usual', (tester) async {
      final db = await pumpApp(tester, location: Routes.today, seed: demoWithExam(DateTime(2026, 12, 7), (_) {}));
      final before = await tester.runAsync(() => answersRecorded(db));

      await tester.tap(find.text('Examen Réseaux IP · J-5'));
      await tester.pumpAndSettle();

      expect(find.text('Révision d\'examen · Réseaux IP · J-5'), findsOneWidget);
      expect(find.textContaining('Tes réponses comptent comme d\'habitude'), findsOneWidget);
      expect(find.textContaining('carte 1 sur 8'), findsOneWidget); // not only the due ones

      await tester.tap(find.text('Voir la réponse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bien'));
      await tester.pumpAndSettle();
      expect(find.textContaining('orbite'), findsWidgets); // « Retour en orbite »
      expect(await tester.runAsync(() => answersRecorded(db)), before! + 1);
    });

    testWidgets('the usual course session only has the due planets', (tester) async {
      late String id;
      await pumpApp(tester, reduceMotion: true, seed: demoWithExam(DateTime(2026, 12, 7), (v) => id = v));
      GoRouterHelper(tester).push(Routes.reviewCourse(id));
      await tester.pumpAndSettle();
      expect(find.textContaining('carte 1 sur 8'), findsNothing);
      expect(find.textContaining('Révision d\'examen'), findsNothing);
    });

    testWidgets('past the date the exam route is the usual course session', (tester) async {
      late String id;
      await pumpApp(tester, reduceMotion: true, seed: demoWithExam(DateTime(2026, 12, 1), (v) => id = v));
      GoRouterHelper(tester).push(Routes.reviewExam(id));
      await tester.pumpAndSettle();
      expect(find.textContaining('Révision d\'examen'), findsNothing);
      expect(find.textContaining('carte 1 sur 8'), findsNothing);
    });
  });
}

/// Pushes a route from the test, as a tap would.
class GoRouterHelper {
  GoRouterHelper(this.tester);

  final WidgetTester tester;

  void push(String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);
}
