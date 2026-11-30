import 'orbit_layout.dart';

/// Which planet did the finger touch? Returns its concept id, or null for empty sky.
///
/// The tap (x, y) must be in the same coordinates as the placements (star at 0, 0).
/// A planet is hit when the tap is within [hitRadius] of its center. If two
/// planets are close enough to both match, the nearest center wins.
String? hitTestPlanet(
  Map<String, PlanetPlacement> placements, {
  required double x,
  required double y,
  required double hitRadius,
}) {
  String? bestId;
  var bestDistanceSquared = hitRadius * hitRadius;
  for (final placement in placements.values) {
    final dx = x - placement.x;
    final dy = y - placement.y;
    // Compare squared distances: same result as with sqrt, without the sqrt.
    final distanceSquared = dx * dx + dy * dy;
    if (distanceSquared <= bestDistanceSquared) {
      bestDistanceSquared = distanceSquared;
      bestId = placement.conceptId;
    }
  }
  return bestId;
}
