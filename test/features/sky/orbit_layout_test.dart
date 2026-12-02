import 'dart:math';

import 'package:constellate/core/domain/concept_status.dart';
import 'package:constellate/features/sky/data/demo_course.dart';
import 'package:constellate/features/sky/domain/orbit_layout.dart';
import 'package:constellate/features/sky/domain/planet_hit_test.dart';
import 'package:constellate/core/domain/edge_type.dart';
import 'package:constellate/features/sky/domain/sky_models.dart';
import 'package:flutter_test/flutter_test.dart';

const radii = [100.0, 170.0, 240.0];

void main() {
  final concepts = demoCourse.concepts;

  group('orbit layout', () {
    test('same input gives the same positions', () {
      final a = layoutOrbits(concepts, orbitRadii: radii);
      final b = layoutOrbits(concepts, orbitRadii: radii);
      for (final id in a.keys) {
        expect(b[id]!.x, a[id]!.x);
        expect(b[id]!.y, a[id]!.y);
      }
    });

    test('input order does not matter', () {
      final normal = layoutOrbits(concepts, orbitRadii: radii);
      final shuffled =
          layoutOrbits(concepts.reversed.toList()..shuffle(Random(1)), orbitRadii: radii);
      for (final id in normal.keys) {
        expect(shuffled[id]!.angle, closeTo(normal[id]!.angle, 1e-12));
      }
    });

    test('every concept is placed exactly once', () {
      final placements = layoutOrbits(concepts, orbitRadii: radii);
      expect(placements.keys.toSet(), concepts.map((c) => c.id).toSet());
    });

    test('box decides the orbit: 1 inner, 2–3 middle, 4–5 outer', () {
      expect([1, 2, 3, 4, 5].map(orbitForBox), [0, 1, 1, 2, 2]);
      final placements = layoutOrbits(concepts, orbitRadii: radii);
      for (final concept in concepts) {
        expect(placements[concept.id]!.orbit, orbitForBox(concept.box));
      }
    });

    test('each planet sits exactly on its orbit circle', () {
      final placements = layoutOrbits(concepts, orbitRadii: radii);
      for (final p in placements.values) {
        expect(sqrt(p.x * p.x + p.y * p.y), closeTo(radii[p.orbit], 1e-9));
      }
    });

    test('planets on the same orbit are evenly spread, never on top of each other', () {
      final many = [
        for (var i = 0; i < 6; i++)
          SkyConcept(id: 'c$i', name: 'C$i', box: 1, status: ConceptStatus.none),
      ];
      final placements = layoutOrbits(many, orbitRadii: radii).values.toList();
      // 6 planets on a circle of radius 100: neighbours are 100 apart (hexagon).
      for (var i = 0; i < placements.length; i++) {
        for (var j = i + 1; j < placements.length; j++) {
          final d = sqrt(pow(placements[i].x - placements[j].x, 2) +
              pow(placements[i].y - placements[j].y, 2));
          expect(d, greaterThanOrEqualTo(100 - 1e-9));
        }
      }
    });
  });

  group('hit test', () {
    final placements = {
      'a': const PlanetPlacement(conceptId: 'a', orbit: 0, angle: 0, x: 100, y: 0),
      'b': const PlanetPlacement(conceptId: 'b', orbit: 0, angle: 0, x: 130, y: 0),
    };

    test('a tap on a planet center hits it', () {
      expect(hitTestPlanet(placements, x: 100, y: 0, hitRadius: 24), 'a');
    });

    test('a tap inside the radius hits, just outside misses', () {
      expect(hitTestPlanet(placements, x: 100, y: 24, hitRadius: 24), 'a');
      expect(hitTestPlanet(placements, x: 100, y: 24.1, hitRadius: 24), isNull);
    });

    test('empty sky returns null', () {
      expect(hitTestPlanet(placements, x: 0, y: 0, hitRadius: 24), isNull);
    });

    test('when two planets overlap the tap, the nearest center wins', () {
      expect(hitTestPlanet(placements, x: 112, y: 0, hitRadius: 24), 'a');
      expect(hitTestPlanet(placements, x: 118, y: 0, hitRadius: 24), 'b');
    });
  });

  group('demo course', () {
    test('« Réseaux IP » has the 8 concepts of the brief and valid edges', () {
      expect(demoCourse.concepts, hasLength(8));
      final ids = demoCourse.concepts.map((c) => c.id).toSet();
      expect(ids, hasLength(8)); // no duplicate ids
      for (final edge in demoCourse.edges) {
        expect(ids, contains(edge.fromId));
        expect(ids, contains(edge.toId));
      }
    });

    test('similarTo is never directional (never a prerequisite)', () {
      expect(EdgeType.similarTo.isDirectional, isFalse);
      expect(EdgeType.prerequisiteOf.isDirectional, isTrue);
    });
  });
}
