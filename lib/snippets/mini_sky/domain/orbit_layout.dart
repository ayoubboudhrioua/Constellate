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

/// Places concepts on 3 concentric orbits around the star. Pure and deterministic:
/// same concepts → same positions, whatever order they come in.
///
/// 1. Each concept goes to the orbit of its box.
/// 2. On each orbit, concepts are sorted by id (so input order doesn't matter)
///    and spread evenly around the circle.
/// 3. Each orbit starts at a different angle so planets don't line up in a spoke.
Map<String, PlanetPlacement> layoutOrbits(
  List<SkyConcept> concepts, {
  required List<double> orbitRadii,
}) {
  assert(orbitRadii.length == 3, 'expects 3 orbit radii (inner, middle, outer)');

  final byOrbit = <int, List<SkyConcept>>{};
  for (final concept in concepts) {
    byOrbit.putIfAbsent(orbitForBox(concept.box), () => []).add(concept);
  }

  final placements = <String, PlanetPlacement>{};
  for (final MapEntry(key: orbit, value: group) in byOrbit.entries) {
    group.sort((a, b) => a.id.compareTo(b.id));
    final startAngle = -pi / 2 + orbit * 0.7; // inner orbit starts at the top
    final step = 2 * pi / group.length;
    final radius = orbitRadii[orbit];
    for (var i = 0; i < group.length; i++) {
      final angle = startAngle + i * step;
      placements[group[i].id] = PlanetPlacement(
        conceptId: group[i].id,
        orbit: orbit,
        angle: angle,
        x: cos(angle) * radius,
        y: sin(angle) * radius,
      );
    }
  }
  return placements;
}
