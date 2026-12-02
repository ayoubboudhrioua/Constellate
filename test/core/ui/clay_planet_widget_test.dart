import 'package:constellate/core/theme/tokens.dart';
import 'package:constellate/core/domain/planet_params.dart';
import 'package:constellate/core/domain/concept_status.dart';
import '../domain/sample_concepts.dart';
import 'package:constellate/core/ui/planet/clay_planet.dart';
import 'package:constellate/core/ui/planet/clay_planet_painter.dart';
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
      painter.shouldRepaint(ClayPlanetPainter(params: params, status: ConceptStatus.due)),
      isTrue,
    );
  });

  testWidgets('every sample planet paints with every status', (tester) async {
    for (final status in ConceptStatus.values) {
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
}
