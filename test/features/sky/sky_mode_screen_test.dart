import 'dart:async';

import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/review/presentation/review_session_screen.dart';
import 'package:constellate/features/sky/domain/heading_source.dart';
import 'package:constellate/features/sky/presentation/sky_mode_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

const tableDeRoutage = '1fb1e6a1-7c7e-4bb0-8f31-4a6b2a8a7d10';

/// A compass the test turns by hand.
class FakeCompass implements HeadingSource {
  final controller = StreamController<double>.broadcast();

  @override
  Stream<double> watchHeading() => controller.stream;

  Future<void> point(WidgetTester tester, double heading) async {
    controller.add(heading);
    await tester.pumpAndSettle();
  }
}

Future<FakeCompass> openSkyMode(WidgetTester tester) async {
  final compass = FakeCompass();
  await pumpApp(tester, location: Routes.skyMode, seed: seedDemo, overrides: [
    Provider<HeadingSource>.value(value: compass),
  ]);
  return compass;
}

void main() {
  // The demo has 2 courses: Réseaux IP at 30° (Nord-Est), Réseaux cellulaires at
  // 210° (Sud-Ouest). The most urgent concept, Table de routage, is in Réseaux IP.

  testWidgets('pointing Nord-Est: Réseaux IP, and the most urgent concept is there',
      (tester) async {
    final compass = await openSkyMode(tester);
    await compass.point(tester, 30);

    expect(find.bySemanticsLabel('Direction : Nord-Est, 30 degrés'), findsOneWidget);
    expect(find.text('Lève le téléphone : tes cours sont des constellations.'), findsOneWidget);
    expect(find.bySemanticsLabel('Cours Réseaux IP, 8 planètes, vers le Nord-Est'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Cours Réseaux cellulaires')), findsNothing); // behind you
    expect(find.text('Table de routage est là'), findsOneWidget);

    await tester.tap(find.text('Réviser Table de routage'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ReviewSessionScreen>(find.byType(ReviewSessionScreen));
    expect(screen.conceptId, isNotNull);
    expect(find.text('Table de routage · carte 1 sur 1'), findsOneWidget);
  });

  testWidgets('pointing the other way: an arrow, then « Viser le plus prioritaire »',
      (tester) async {
    final compass = await openSkyMode(tester);
    await compass.point(tester, 210);

    expect(find.bySemanticsLabel(RegExp('^Cours Réseaux cellulaires, 4 planètes')), findsOneWidget);
    expect(find.text('Table de routage par ici'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Table de routage : tourne-toi vers la')), findsOneWidget);

    await tester.tap(find.text('Viser le plus prioritaire'));
    await tester.pumpAndSettle();
    expect(find.text('Table de routage est là'), findsOneWidget);
    expect(find.text('Réviser Table de routage'), findsOneWidget);
  });

  testWidgets('no compass: it says so, and a finger turns the sky', (tester) async {
    await pumpApp(tester, location: Routes.skyMode, seed: seedDemo); // NoCompass
    await tester.pump(const Duration(seconds: 3));
    expect(
      find.text('Pas de boussole sur ce téléphone : fais glisser le ciel avec le doigt.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Direction : Nord, 0 degrés'), findsOneWidget);

    // Dragging to the left looks to the right (towards the east).
    await tester.drag(find.byType(SkyModeScreen), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Direction : (Nord-)?Est')), findsOneWidget);
  });

  testWidgets('nothing due: no arrow, « Rien à revoir »', (tester) async {
    await pumpApp(tester,
        location: Routes.skyMode,
        seed: (db) async => DriftCourseRepository(db).create('Réseaux IP'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.bySemanticsLabel('Cours Réseaux IP, 0 planète, vers le Nord-Est'), findsOneWidget);
    expect(find.text('Rien à revoir'), findsOneWidget);
    expect(find.textContaining('par ici'), findsNothing);
  });

  testWidgets('no course yet: an empty sky', (tester) async {
    await pumpApp(tester, location: Routes.skyMode);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Ta galaxie est vide.\nAllume une étoile d\'abord.'), findsOneWidget);
  });

  testWidgets('the compass on the Galaxie opens Mode Ciel; × closes it', (tester) async {
    await pumpApp(tester, seed: seedDemo, reduceMotion: true);
    await tester.tap(find.byTooltip('Mode Ciel'));
    await tester.pumpAndSettle();
    expect(find.byType(SkyModeScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(SkyModeScreen), findsNothing);
  });
}
