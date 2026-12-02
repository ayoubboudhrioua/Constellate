import 'dart:async';

import 'package:constellate/features/sky/domain/compass.dart';
import 'package:constellate/features/sky/domain/heading_source.dart';
import 'package:constellate/features/sky/presentation/sky_mode_controller.dart';
import 'package:flutter_test/flutter_test.dart';

// Sensor readings in the phone's axes (x right, y top, z out of the screen).
// The Earth's field points north and down (about 50° down in Tunisia).
const upright = Vec3(0, 9.81, 0); // gravity reading, phone held upright
const flat = Vec3(0, 0, 9.81); // phone lying on a table, screen up

class FakeHeadings implements HeadingSource {
  final controller = StreamController<double>();

  @override
  Stream<double> watchHeading() => controller.stream;
}

void main() {
  group('headingFromSensors', () {
    test('upright, back camera facing north: 0°', () {
      // North is behind the screen (−z), down is −y.
      expect(headingFromSensors(upright, const Vec3(0, -30, -25)), closeTo(0, 0.01));
    });

    test('upright, back camera facing east: 90°', () {
      // Facing east, the right edge (x) points south, so north is −x.
      expect(headingFromSensors(upright, const Vec3(-25, -30, 0)), closeTo(90, 0.01));
    });

    test('flat, top of the phone pointing west: 270°', () {
      // Top (y) = west, so right (x) = north; down is −z.
      expect(headingFromSensors(flat, const Vec3(25, 0, -30)), closeTo(270, 0.01));
    });

    test('a slightly tilted phone still gives about the same heading', () {
      expect(headingFromSensors(const Vec3(0, 9.5, 2.4), const Vec3(0, -30, -25)), closeTo(0, 1));
    });

    test('no direction in free fall, or when the field is along gravity', () {
      expect(headingFromSensors(const Vec3(0, 0, 0.1), const Vec3(0, -30, -25)), isNull);
      expect(headingFromSensors(upright, const Vec3(0, 40, 0)), isNull);
    });
  });

  test('angleDelta takes the short way round', () {
    expect(angleDelta(350, 10), 20);
    expect(angleDelta(10, 350), -20);
    expect(angleDelta(0, 180), 180);
    expect(angleDelta(90, 90), 0);
  });

  test('cardinalName: the nearest of the 8 directions, in French', () {
    expect(cardinalName(0), 'Nord');
    expect(cardinalName(359), 'Nord');
    expect(cardinalName(22), 'Nord');
    expect(cardinalName(23), 'Nord-Est');
    expect(cardinalName(150), 'Sud-Est');
    expect(cardinalName(270), 'Ouest');
    expect(cardinalName(-45), 'Nord-Ouest');
  });

  test('courseBearings spread the courses evenly from the Nord-Est', () {
    expect(courseBearings(1), [30]);
    expect(courseBearings(4), [30, 120, 210, 300]);
    expect(courseBearings(0), isEmpty);
  });

  test('smoothHeading goes the short way across north', () {
    expect(smoothHeading(350, 10, factor: 0.5), closeTo(0, 0.001));
    expect(smoothHeading(10, 350, factor: 0.5), closeTo(0, 0.001));
  });

  group('SkyModeController', () {
    test('follows the compass, plus what the finger turned', () async {
      final source = FakeHeadings();
      final compass = SkyModeController(source);
      addTearDown(compass.dispose);
      source.controller.add(100);
      await Future<void>.delayed(Duration.zero);
      expect(compass.state, CompassState.live);
      expect(compass.heading, 100);

      compass.turnBy(-120);
      expect(compass.heading, 340);
      source.controller.add(110); // the phone turns: the finger's turn stays
      await Future<void>.delayed(Duration.zero);
      expect(compass.heading, 350);
    });

    test('aimAt puts a bearing in the middle', () {
      final compass = SkyModeController(FakeHeadings());
      addTearDown(compass.dispose);
      compass.aimAt(210);
      expect(compass.heading, 210);
    });

    test('no reading for a while: the compass is unavailable', () async {
      final compass = SkyModeController(FakeHeadings(), patience: const Duration(milliseconds: 10));
      addTearDown(compass.dispose);
      expect(compass.state, CompassState.waiting);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(compass.state, CompassState.unavailable);
    });

    test('a sensor error before any reading: unavailable at once', () async {
      final source = FakeHeadings();
      final compass = SkyModeController(source);
      addTearDown(compass.dispose);
      source.controller.addError(StateError('no magnetometer'));
      await Future<void>.delayed(Duration.zero);
      expect(compass.state, CompassState.unavailable);
    });
  });
}
