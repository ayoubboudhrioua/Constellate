import 'package:constellate/app.dart';
import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/concept.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/core/theme/theme.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

// The whole learning loop on a real build of the app (Android emulator / phone,
// or Windows desktop), with a fresh in-memory database and no network:
//
//   flutter test integration_test -d <device>
//
// « Réduire les animations » is on: the Sky's idle drift and the onboarding
// orbit never stop, and pumpAndSettle waits for the screen to be still.

Future<AppDatabase> startApp(WidgetTester tester, {required bool onboarded}) async {
  Intl.defaultLocale = 'fr_FR';
  await initializeDateFormatting('fr_FR');
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close); // one database per test
  final settings = await AppSettings.load(InMemorySettingsStore({
    'onboardingDone': '$onboarded',
    'reduceMotion': 'true',
  }));
  await tester.pumpWidget(ConstellateApp(
    theme: buildConstellateTheme(),
    settings: settings,
    providers: buildProviders(db),
  ));
  await tester.pumpAndSettle();
  return db;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('create a course → add a concept → see its planet → review it → Today',
      (tester) async {
    final db = await startApp(tester, onboarded: false);

    // 1. Onboarding: create the first course.
    expect(find.text('Tes cours deviennent un ciel.'), findsOneWidget);
    await tapText(tester, 'Suivant');
    await tester.enterText(find.widgetWithText(TextField, 'Nom du cours'), 'Réseaux IP');
    await tapText(tester, 'Créer mon cours');
    expect(find.textContaining('Ce cours n\'a pas encore de concept'), findsOneWidget);

    // 2. Add a concept with the centre « + ».
    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Écrire un concept');
    await tester.enterText(find.widgetWithText(TextField, 'Nom'), 'OSPF');
    await tester.enterText(
      find.widgetWithText(TextField, 'Définition'),
      'Protocole de routage à état de liens.',
    );
    await tapText(tester, 'Aucun cours');
    await tapText(tester, 'Réseaux IP');
    await tapText(tester, 'Enregistrer');

    // 3. It is a planet in the course's sky.
    expect(find.text('PL. 01 — RÉSEAUX IP · 1 CONCEPTS'), findsOneWidget);
    expect(find.bySemanticsLabel('OSPF, Nouveau'), findsOneWidget);

    // 4. Today: due now (a new concept starts in box 1) → review it.
    await tapText(tester, "AUJOURD'HUI");
    expect(find.text('1 concept à revoir'), findsOneWidget);
    expect(find.text("À revoir aujourd'hui : nouveau concept, première révision"), findsOneWidget);
    await tapText(tester, 'Commencer la révision (≈ 2 min)');
    expect(find.text('OSPF'), findsOneWidget);
    await tapText(tester, 'Afficher la réponse');
    expect(find.text('Protocole de routage à état de liens.'), findsOneWidget);
    await tapText(tester, 'Bien');
    expect(find.text('Session terminée'), findsOneWidget);
    expect(find.text('BOX 1 → 2'), findsOneWidget);

    // 5. Today now says what is next, and why nothing is due.
    await tapText(tester, 'Retour à Aujourd\'hui');
    expect(find.text('Rien à revoir. Ajoute un concept ou explore ton ciel.'), findsOneWidget);
    expect(find.textContaining('Prochaine révision : '), findsOneWidget);
    expect(find.text('RÉVISÉS 7J · 1'), findsOneWidget);

    // The review really is in the database (event + new schedule).
    expect(await db.select(db.reviewEvents).get(), hasLength(1));
    expect((await db.select(db.scheduleStates).getSingle()).box, 2);
  });

  testWidgets('a 40-concept sky: pan and zoom, frame timings', (tester) async {
    final db = await startApp(tester, onboarded: true);
    final course = await DriftCourseRepository(db).create('Grand cours');
    for (var i = 0; i < 40; i++) {
      await DriftConceptRepository(db).add(
        Concept(id: 'c$i', name: 'Concept $i', definition: '', createdAt: DateTime.now()),
      );
      await DriftCourseRepository(db).link(courseId: course.id, conceptId: 'c$i');
    }
    await tapText(tester, 'CIEL');
    expect(find.text('PL. 01 — GRAND COURS · 40 CONCEPTS'), findsOneWidget);

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(collect);

    final sky = find.byType(InteractiveViewer);
    for (var i = 0; i < 6; i++) {
      await tester.drag(sky, Offset(i.isEven ? 120 : -120, 60));
      await tester.pumpAndSettle();
    }
    // Pinch to zoom in, then out.
    final center = tester.getCenter(sky);
    for (final spread in [80.0, -80.0]) {
      final a = await tester.startGesture(center - const Offset(40, 0));
      final b = await tester.startGesture(center + const Offset(40, 0));
      await a.moveBy(Offset(-spread, 0));
      await b.moveBy(Offset(spread, 0));
      await a.up();
      await b.up();
      await tester.pumpAndSettle();
    }
    SchedulerBinding.instance.removeTimingsCallback(collect);

    expect(find.bySemanticsLabel(RegExp(r'^Concept \d+, Nouveau$')), findsNWidgets(40));
    if (timings.isNotEmpty) {
      final ms = [for (final t in timings) t.totalSpan.inMicroseconds / 1000]..sort();
      final p90 = ms[(ms.length * 0.9).floor().clamp(0, ms.length - 1)];
      // Informative: debug builds are slow; the real check is profile mode on a phone.
      debugPrint('SKY-40 frames: ${ms.length}, median ${ms[ms.length ~/ 2].toStringAsFixed(1)} ms, '
          'p90 ${p90.toStringAsFixed(1)} ms');
    }
  });
}
