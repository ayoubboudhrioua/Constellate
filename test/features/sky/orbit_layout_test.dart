import 'dart:math';

import 'package:constellate/core/domain/concept_status.dart';
import 'package:constellate/features/sky/domain/orbit_layout.dart';
import 'package:constellate/features/sky/domain/planet_hit_test.dart';
import 'package:constellate/core/domain/edge_type.dart';
import 'package:constellate/features/sky/domain/sky_models.dart';
import 'package:flutter_test/flutter_test.dart';

const radii = [100.0, 170.0, 240.0];

/// The 8 concepts of « Réseaux IP » with the boxes of the snippet demo.
const concepts = [
  SkyConcept(id: 'f9a7e869', name: 'Routage', box: 1, status: ConceptStatus.due),
  SkyConcept(id: 'a1242609', name: 'Table de routage', box: 2, status: ConceptStatus.fragile),
  SkyConcept(id: '84ecc7cd', name: 'Métrique', box: 3, status: ConceptStatus.none),
  SkyConcept(id: 'b360b75a', name: 'OSPF', box: 1, status: ConceptStatus.fresh),
  SkyConcept(id: '9fe53a34', name: 'Distance administrative', box: 4, status: ConceptStatus.stable),
  SkyConcept(id: 'f9de728a', name: 'RIP', box: 2, status: ConceptStatus.due),
  SkyConcept(id: '444f27b6', name: 'Passerelle par défaut', box: 5, status: ConceptStatus.stable),
  SkyConcept(id: 'c0346b62', name: 'Masque de sous-réseau', box: 1, status: ConceptStatus.due),
];

void main() {
  overflowTests();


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

  group('edge types', () {
    test('similarTo is never directional (never a prerequisite)', () {
      expect(EdgeType.similarTo.isDirectional, isFalse);
      expect(EdgeType.prerequisiteOf.isDirectional, isTrue);
    });
  });
}

/// 40 new concepts (all box 1): the inner orbit can't hold them all.
List<SkyConcept> bigCourse() => [
      for (var i = 0; i < 40; i++)
        SkyConcept(id: 'c${i.toString().padLeft(2, '0')}', name: 'C$i', box: 1, status: ConceptStatus.fresh),
    ];

double _distance(PlanetPlacement a, PlanetPlacement b) =>
    sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

void overflowTests() {
  group('orbit overflow (big courses)', () {
    const spacing = 50.0;

    test('every concept is placed and no two planets are closer than minSpacing', () {
      final placements =
          layoutOrbits(bigCourse(), orbitRadii: radii, minSpacing: spacing).values.toList();
      expect(placements, hasLength(40));
      for (var i = 0; i < placements.length; i++) {
        for (var j = i + 1; j < placements.length; j++) {
          expect(_distance(placements[i], placements[j]), greaterThanOrEqualTo(spacing - 1e-9));
        }
      }
    });

    test('the extra planets move to outer orbits, then to new rings', () {
      final placements = layoutOrbits(bigCourse(), orbitRadii: radii, minSpacing: spacing);
      final perOrbit = <int, int>{};
      for (final p in placements.values) {
        perOrbit[p.orbit] = (perOrbit[p.orbit] ?? 0) + 1;
      }
      // Inner orbit (r = 100) holds floor(2π·100 / 50) = 12 planets.
      expect(perOrbit[0], 12);
      expect(perOrbit.keys.every((k) => k >= 0), isTrue);
      expect(perOrbit.values.fold(0, (a, b) => a + b), 40);
    });

    test('without minSpacing, nothing moves (box decides the orbit)', () {
      final placements = layoutOrbits(bigCourse(), orbitRadii: radii);
      expect(placements.values.every((p) => p.orbit == 0), isTrue);
    });

    test('still deterministic and order-independent', () {
      final a = layoutOrbits(bigCourse(), orbitRadii: radii, minSpacing: spacing);
      final b = layoutOrbits(bigCourse().reversed.toList(), orbitRadii: radii, minSpacing: spacing);
      for (final id in a.keys) {
        expect(b[id]!.x, closeTo(a[id]!.x, 1e-9));
        expect(b[id]!.y, closeTo(a[id]!.y, 1e-9));
      }
    });
  });
}
