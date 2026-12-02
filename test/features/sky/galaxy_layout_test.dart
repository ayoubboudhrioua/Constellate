import 'dart:math';

import 'package:constellate/core/domain/concept_status.dart';
import 'package:constellate/features/sky/domain/galaxy_layout.dart';
import 'package:constellate/features/sky/domain/sky_models.dart';
import 'package:flutter_test/flutter_test.dart';

SkySystem system(String id, int concepts, {int box = 1}) => SkySystem(
      id: id,
      name: id,
      concepts: [
        for (var i = 0; i < concepts; i++)
          SkyConcept(id: '$id-$i', name: '$id $i', box: box, status: ConceptStatus.fresh),
      ],
    );

void main() {
  const width = 412.0;
  const planet = 40.0;

  test('every planet of every system is placed', () {
    final layout = layoutGalaxy([system('a', 8), system('b', 4), system('c', 12)],
        width: width, planetSize: planet);
    expect(layout.systems.map((s) => s.planets.length), [8, 4, 12]);
  });

  test('systems never overlap, and stay inside the map width', () {
    final layout = layoutGalaxy(
      [for (var i = 0; i < 6; i++) system('s$i', 3 + i * 3)],
      width: width,
      planetSize: planet,
    );
    final s = layout.systems;
    for (var i = 0; i < s.length; i++) {
      expect(s[i].centerX - s[i].radius, greaterThanOrEqualTo(-1e-9));
      expect(s[i].centerX + s[i].radius, lessThanOrEqualTo(width + 1e-9));
      for (var j = i + 1; j < s.length; j++) {
        final d = sqrt(pow(s[i].centerX - s[j].centerX, 2) + pow(s[i].centerY - s[j].centerY, 2));
        expect(d, greaterThanOrEqualTo(s[i].radius + s[j].radius - 1e-6), reason: '$i/$j');
      }
    }
    expect(layout.height, greaterThan(s.last.centerY));
  });

  test('systems alternate left and right', () {
    final layout = layoutGalaxy([system('a', 2), system('b', 2), system('c', 2)],
        width: width, planetSize: planet);
    final xs = layout.systems.map((s) => s.centerX).toList();
    expect(xs[0], lessThan(width / 2));
    expect(xs[1], greaterThan(width / 2));
    expect(xs[2], lessThan(width / 2));
  });

  test('the same input always gives the same map', () {
    List<double> coords() => [
          for (final s in layoutGalaxy([system('a', 7), system('b', 5)], width: width, planetSize: planet)
              .systems)
            for (final p in s.planets.values) ...[p.x, p.y],
        ];
    expect(coords(), coords());
  });

  test('a course without concepts still has a star', () {
    final layout = layoutGalaxy([system('empty', 0)], width: width, planetSize: planet);
    expect(layout.systems.single.planets, isEmpty);
    expect(layout.systems.single.radius, greaterThan(0));
  });
}
