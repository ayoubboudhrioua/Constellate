import 'dart:math';

import 'sky_models.dart';

/// Where one planet sits on the sky. x / y are relative to the course star
/// at (0, 0), in the same unit as the orbit radii (dp on screen).
class PlanetPlacement {
  const PlanetPlacement({
    required this.conceptId,
    required this.orbit,
    required this.angle,
    required this.x,
    required this.y,
  });

  final String conceptId;

  /// 0 = inner orbit, 1 = middle, 2 = outer.
  final int orbit;

  /// Radians, 0 = right, growing clockwise (screen y points down).
  final double angle;
  final double x;
  final double y;
}

/// Grouping by box is thematic, not "forgetting distance" (design brief):
/// inner orbit = box 1 (new / due), middle = boxes 2–3, outer = boxes 4–5 (stable).
int orbitForBox(int box) => box <= 1 ? 0 : (box <= 3 ? 1 : 2);

/// Places concepts on concentric orbits around the star. Pure and deterministic:
/// same concepts → same positions, whatever order they come in.
///
/// 1. Each concept goes to the orbit of its box (3 orbits).
/// 2. On each orbit, concepts are sorted by id (so input order doesn't matter).
/// 3. If [minSpacing] is given and an orbit is full (its circumference can't keep
///    planets at least [minSpacing] apart), the extra concepts move out to the
///    next orbit; past the third orbit, new rings are added further out, one
///    "gap" (outer − middle radius) apart. This keeps big courses (40 concepts)
///    readable: no two planets overlap.
/// 4. Each orbit's concepts are spread evenly, and each orbit starts at a
///    different angle so planets don't line up in a spoke.
///
/// [PlanetPlacement.orbit] is the ring the planet ended on (0, 1, 2, then 3+ for
/// overflow rings).
Map<String, PlanetPlacement> layoutOrbits(
  List<SkyConcept> concepts, {
  required List<double> orbitRadii,
  double? minSpacing,
}) {
  assert(orbitRadii.length == 3, 'expects 3 orbit radii (inner, middle, outer)');

  // 1–2. Group by box, sort each group by id.
  final rings = <List<SkyConcept>>[[], [], []];
  for (final concept in concepts) {
    rings[orbitForBox(concept.box)].add(concept);
  }
  for (final ring in rings) {
    ring.sort((a, b) => a.id.compareTo(b.id));
  }
  final radii = [...orbitRadii];

  // 3. Push what doesn't fit to the next ring out.
  if (minSpacing != null) {
    final gap = orbitRadii[2] - orbitRadii[1];
    for (var k = 0; k < rings.length; k++) {
      final capacity = max(1, (2 * pi * radii[k] / minSpacing).floor());
      if (rings[k].length <= capacity) continue;
      final overflow = rings[k].sublist(capacity);
      rings[k] = rings[k].sublist(0, capacity);
      if (k + 1 == rings.length) {
        rings.add([]);
        radii.add(radii[k] + gap);
      }
      rings[k + 1] = [...overflow, ...rings[k + 1]];
    }
  }

  // 4. Spread each ring evenly.
  final placements = <String, PlanetPlacement>{};
  for (var orbit = 0; orbit < rings.length; orbit++) {
    final group = rings[orbit];
    if (group.isEmpty) continue;
    final startAngle = -pi / 2 + orbit * 0.7; // inner orbit starts at the top
    final step = 2 * pi / group.length;
    for (var i = 0; i < group.length; i++) {
      final angle = startAngle + i * step;
      placements[group[i].id] = PlanetPlacement(
        conceptId: group[i].id,
        orbit: orbit,
        angle: angle,
        x: cos(angle) * radii[orbit],
        y: sin(angle) * radii[orbit],
      );
    }
  }
  return placements;
}
