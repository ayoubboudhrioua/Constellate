import 'dart:math';

/// Pure math of « Mode Ciel »: where the phone points, and where each course is.
///
/// Angles are compass headings in degrees: 0 = Nord, 90 = Est, 180 = Sud,
/// 270 = Ouest, always in [0, 360).

/// A 3D vector from a phone sensor, in the phone's own axes (Android
/// convention): x to the right of the screen, y to its top, z out of the screen.
class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Vec3 cross(Vec3 o) => Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => sqrt(x * x + y * y + z * z);
  Vec3 operator /(double k) => Vec3(x / k, y / k, z / k);
}

/// The compass heading of the phone, from the accelerometer ([gravity], which
/// points up when the phone is still) and the magnetometer ([magnetic]).
///
/// Held upright (« Lève le téléphone »), it is where the back camera looks.
/// Lying flat, it is where the top of the phone points. Returns null when the
/// readings cannot give a direction (free fall, or magnetic field along gravity).
///
/// Same construction as Android's SensorManager.getRotationMatrix: East is
/// magnetic × gravity, North is gravity × East; then we measure the chosen phone
/// axis against them.
double? headingFromSensors(Vec3 gravity, Vec3 magnetic) {
  final g = gravity.length;
  if (g < 1) return null; // free fall: no "up"
  final east = magnetic.cross(gravity);
  if (east.length < 0.1) return null; // magnetic field along gravity
  final e = east / east.length;
  final up = gravity / g;
  final n = up.cross(e);

  // How flat the phone is: |z of up| is 1 lying flat, 0 held upright.
  final flat = up.z.abs() > 0.8;
  // The phone axis we follow: its top (y) when flat, the back camera (−z) when upright.
  final (ae, an) = flat ? (e.y, n.y) : (-e.z, -n.z);
  return normalizeDegrees(atan2(ae, an) * 180 / pi);
}

/// [degrees] brought into [0, 360).
double normalizeDegrees(double degrees) {
  final d = degrees % 360;
  return d < 0 ? d + 360 : d;
}

/// The signed turn from [from] to [to], in (−180, 180]: positive = turn right.
double angleDelta(double from, double to) {
  final d = normalizeDegrees(to - from);
  return d > 180 ? d - 360 : d;
}

/// « Nord », « Nord-Est », … « Nord-Ouest »: the nearest of the 8 directions.
String cardinalName(double heading) {
  const names = ['Nord', 'Nord-Est', 'Est', 'Sud-Est', 'Sud', 'Sud-Ouest', 'Ouest', 'Nord-Ouest'];
  return names[((normalizeDegrees(heading) + 22.5) ~/ 45) % 8];
}

/// Where each course sits in the sky: [count] courses spread evenly around
/// the horizon, the first one at 30° (Nord-Est), so they never overlap and
/// stay at the same place from one visit to the next.
List<double> courseBearings(int count) => [
      for (var i = 0; i < count; i++) normalizeDegrees(30 + i * 360 / count),
    ];

/// Smooths noisy headings (low-pass filter on the circle: 359° and 1° are
/// neighbours, not opposites). [factor] is how much of the new reading is kept.
double smoothHeading(double previous, double next, {double factor = 0.2}) =>
    normalizeDegrees(previous + angleDelta(previous, next) * factor);
