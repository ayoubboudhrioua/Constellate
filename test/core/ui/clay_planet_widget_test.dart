import 'package:constellate/shared/theme/tokens.dart';
import 'package:constellate/snippets/clay_planet/domain/planet_params.dart';
import 'package:constellate/snippets/clay_planet/domain/planet_status.dart';
import 'package:constellate/snippets/clay_planet/domain/sample_concepts.dart';
import 'package:constellate/snippets/clay_planet/presentation/clay_planet.dart';
import 'package:constellate/snippets/clay_planet/presentation/clay_planet_demo_screen.dart';
import 'package:constellate/snippets/clay_planet/presentation/clay_planet_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the palette has exactly as many colors as PlanetParams expects', () {
    expect(ClayColors.planetPalette, hasLength(PlanetParams.colorCount));
  });

  test('painter repaints only when params, status or lift change', () {
    final params = PlanetParams.fromId('a');
    final painter = ClayPlanetPainter(params: params);
    expect(painter.shouldRepaint(ClayPlanetPainter(params: PlanetParams.fromId('a'))), isFalse);
    expect(painter.shouldRepaint(ClayPlanetPainter(params: PlanetParams.fromId('b'))), isTrue);
    expect(
      painter.shouldRepaint(ClayPlanetPainter(params: params, status: PlanetStatus.due)),
      isTrue,
    );
  });

  testWidgets('every sample planet paints with every status', (tester) async {
    for (final status in PlanetStatus.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(children: [
            for (final c in sampleConcepts)
              ClayPlanet(params: PlanetParams.fromId(c.id), status: status, size: 48),
          ]),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('demo toggle shows status as icon + text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const ClayPlanetDemoScreen()),
    );
    expect(find.byType(ClayPlanet), findsWidgets);
    expect(find.text('Fragile'), findsNothing);

    await tester.tap(find.text('Afficher les statuts'));
    await tester.pump();

    expect(find.text('Fragile'), findsWidgets);
    expect(find.byIcon(Icons.warning_amber), findsWidgets);
  });
}
