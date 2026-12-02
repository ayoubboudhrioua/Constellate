import 'dart:math';

import 'package:constellate/snippets/clay_planet/domain/planet_params.dart';
import 'package:constellate/snippets/clay_planet/domain/sample_concepts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Deterministic test ids (not random), so the tests always see the same planets.
  final ids = [for (var i = 0; i < 600; i++) 'concept-$i'];
  final all = [for (final id in ids) PlanetParams.fromId(id)];

  group('determinism', () {
    test('same id twice gives equal params', () {
      for (final concept in sampleConcepts) {
        expect(PlanetParams.fromId(concept.id), PlanetParams.fromId(concept.id));
      }
    });

    test('a known id keeps its exact look (identity must never drift)', () {
      // If this fails, every existing planet would change: don't "fix" the numbers,
      // fix the change that moved them.
      final ospf = PlanetParams.fromId('b360b75a-f803-46ee-9d60-b7762f123ceb');
      expect(ospf.colorIndex, 1);
      expect(ospf.radiusFactor, closeTo(0.8162, 1e-4));
      expect(ospf.dimples, hasLength(3));
      expect(ospf.hasRing, isFalse);
      expect(ospf.ringTilt, closeTo(-0.33, 1e-9));
      expect(ospf.speckleSeed, 12320397);
    });
  });

  group('different ids', () {
    test('the 12 sample concepts all get different params', () {
      final params = sampleConcepts.map((c) => PlanetParams.fromId(c.id)).toSet();
      expect(params, hasLength(sampleConcepts.length));
    });

    test('ids differing by one character give different params', () {
      expect(PlanetParams.fromId('concept-1'), isNot(PlanetParams.fromId('concept-2')));
    });

    test('every color, dimple count and both ring options are used', () {
      expect(all.map((p) => p.colorIndex).toSet(), {0, 1, 2, 3, 4, 5});
      expect(all.map((p) => p.dimples.length).toSet(), {0, 1, 2, 3});
      expect(all.map((p) => p.hasRing).toSet(), {true, false});
    });

    test('about one planet in three has a ring', () {
      final ratio = all.where((p) => p.hasRing).length / all.length;
      expect(ratio, inInclusiveRange(0.25, 0.42));
    });
  });

  group('values stay in range', () {
    test('for 600 ids', () {
      for (final p in all) {
        expect(p.colorIndex, inInclusiveRange(0, PlanetParams.colorCount - 1));
        expect(p.radiusFactor, inInclusiveRange(PlanetParams.minRadiusFactor, 1.0));
        expect(p.dimples.length, inInclusiveRange(0, PlanetParams.maxDimples));
        expect(p.ringTilt.abs(), lessThanOrEqualTo(PlanetParams.maxRingTilt));
        expect(p.speckleSeed, inInclusiveRange(0, (1 << 24) - 1));
        for (final d in p.dimples) {
          // Each dimple fits fully inside the planet (radius 1), with a margin.
          expect(sqrt(d.dx * d.dx + d.dy * d.dy) + d.size, lessThanOrEqualTo(0.8 + 1e-9));
          expect(d.size, inInclusiveRange(0.1, 0.2));
        }
      }
    });
  });
}
