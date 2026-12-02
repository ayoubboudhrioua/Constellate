import 'dart:math';

import 'orbit_layout.dart';
import 'sky_models.dart';

/// One course to draw on the galaxy map: its star and its planets.
class SkySystem {
  const SkySystem({required this.id, required this.name, required this.concepts, this.spotlightId});

  final String id;
  final String name;
  final List<SkyConcept> concepts;

  /// The planet whose name is written on the map: the most important one to
  /// review in this course (like « Modèle OSI » in the deck), or none.
  final String? spotlightId;
}

/// Where one system sits on the map. [planets] are in map coordinates.
class SystemPlacement {
  const SystemPlacement({
    required this.system,
    required this.centerX,
    required this.centerY,
    required this.radius,
    required this.orbitRadii,
    required this.planets,
  });

  final SkySystem system;
  final double centerX;
  final double centerY;

  /// Everything of the system fits in this circle (planets included).
  final double radius;

  /// The radius of each ring that has planets on it.
  final List<double> orbitRadii;
  final Map<String, PlanetPlacement> planets;
}

class GalaxyLayout {
  const GalaxyLayout({required this.systems, required this.width, required this.height});

  final List<SystemPlacement> systems;
  final double width;
  final double height;
}

/// Places every course as a small solar system on one tall map. Pure and
/// deterministic (same input → same map):
///
/// 1. Inside each system, planets go on orbits with [layoutOrbits] (box → orbit,
///    full orbits overflow outward).
/// 2. Systems alternate left / right, top to bottom, like the deck's « Galaxie »
///    screen. Each one moves down just enough not to overlap the two before it.
GalaxyLayout layoutGalaxy(
  List<SkySystem> systems, {
  required double width,
  required double planetSize,
  double topPadding = 0,
  double bottomPadding = 0,
}) {
  final r0 = planetSize * 1.15; // inner orbit: room for the star
  final step = planetSize * 0.95;
  final gap = planetSize * 0.35; // space between two systems

  final placed = <SystemPlacement>[];
  for (var i = 0; i < systems.length; i++) {
    final system = systems[i];
    final relative = layoutOrbits(
      system.concepts,
      orbitRadii: [r0, r0 + step, r0 + 2 * step],
      minSpacing: planetSize * 0.9,
    );
    final radii = {
      for (final p in relative.values) p.orbit: sqrt(p.x * p.x + p.y * p.y),
    };
    final farthest = radii.values.fold(0.0, max);
    final radius = max(r0, farthest) + planetSize * 0.6;

    // Left or right column, but never outside the map.
    final wanted = width * (i.isEven ? 0.33 : 0.67);
    final x = radius * 2 >= width ? width / 2 : wanted.clamp(radius, width - radius);

    // Lowest y that keeps a gap with the two previous systems.
    var y = topPadding + radius;
    for (final previous in placed.skip(max(0, placed.length - 2))) {
      final dx = x - previous.centerX;
      final minDistance = previous.radius + radius + gap;
      final dy = sqrt(max(0, minDistance * minDistance - dx * dx));
      y = max(y, previous.centerY + dy);
    }

    placed.add(SystemPlacement(
      system: system,
      centerX: x,
      centerY: y,
      radius: radius,
      orbitRadii: (radii.keys.toList()..sort()).map((k) => radii[k]!).toList(),
      planets: {
        for (final MapEntry(key: id, value: p) in relative.entries)
          id: PlanetPlacement(
            conceptId: id,
            orbit: p.orbit,
            angle: p.angle,
            x: x + p.x,
            y: y + p.y,
          ),
      },
    ));
  }

  final bottom = placed.fold(0.0, (m, s) => max(m, s.centerY + s.radius));
  return GalaxyLayout(systems: placed, width: width, height: bottom + bottomPadding);
}
