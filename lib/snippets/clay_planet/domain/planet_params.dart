import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// A small "thumbprint" pressed into the clay.
/// Position and size are in units of the planet radius (center = 0,0; edge = 1).
class Dimple {
  const Dimple({required this.dx, required this.dy, required this.size});

  final double dx;
  final double dy;
  final double size;

  @override
  bool operator ==(Object other) =>
      other is Dimple && other.dx == dx && other.dy == dy && other.size == size;

  @override
  int get hashCode => Object.hash(dx, dy, size);
}

/// Everything that makes one planet look unique. Pure Dart, no Flutter.
///
/// Built from the SHA-256 of the concept id, so the same concept always gets the
/// same planet, on every device, forever. (Never use `hashCode` for this: it can
/// change between runs and platforms.)
class PlanetParams {
  const PlanetParams({
    required this.colorIndex,
    required this.radiusFactor,
    required this.dimples,
    required this.hasRing,
    required this.ringTilt,
    required this.speckleSeed,
  });

  /// How many clay colors exist (ClayColors.planetPalette has the same length).
  static const int colorCount = 6;
  static const double minRadiusFactor = 0.78;
  static const int maxDimples = 3;
  static const double maxRingTilt = 0.45; // radians, about 26°

  /// Index into the 6 clay colors (0–5).
  final int colorIndex;

  /// Planet size relative to the space it is given (0.78–1.0).
  final double radiusFactor;

  /// 0 to 3 thumbprints.
  final List<Dimple> dimples;

  /// About one planet in three has a ring.
  final bool hasRing;

  /// Ring rotation in radians (−0.45 to 0.45). Ignored when [hasRing] is false.
  final double ringTilt;

  /// Seed for the random speckle dots (0 to 2^24 − 1).
  final int speckleSeed;

  /// Turns an id into planet params. The SHA-256 digest gives us 32 bytes (0–255
  /// each); each visual trait reads its own byte(s):
  ///   byte 0 → color · byte 1 → size · byte 2 → dimple count ·
  ///   bytes 3–11 → dimples (3 bytes each) · byte 12 → ring? · byte 13 → tilt ·
  ///   bytes 14–16 → speckle seed.
  factory PlanetParams.fromId(String id) {
    final bytes = sha256.convert(utf8.encode(id)).bytes;
    double unit(int i) => bytes[i] / 255; // byte -> 0.0..1.0

    final dimpleCount = bytes[2] % (maxDimples + 1);
    final dimples = [
      for (var i = 0; i < dimpleCount; i++)
        _dimple(
          angle: unit(3 + i * 3) * 2 * pi,
          distance: 0.2 + unit(4 + i * 3) * 0.4, // 0.2..0.6 of the radius
          size: 0.1 + unit(5 + i * 3) * 0.1, // 0.1..0.2 of the radius
        ),
    ];

    return PlanetParams(
      colorIndex: bytes[0] % colorCount,
      radiusFactor: minRadiusFactor + unit(1) * (1 - minRadiusFactor),
      dimples: List.unmodifiable(dimples),
      hasRing: bytes[12] % 3 == 0,
      ringTilt: (unit(13) - 0.5) * 2 * maxRingTilt,
      speckleSeed: (bytes[14] << 16) | (bytes[15] << 8) | bytes[16],
    );
  }

  static Dimple _dimple({
    required double angle,
    required double distance,
    required double size,
  }) =>
      Dimple(dx: cos(angle) * distance, dy: sin(angle) * distance, size: size);

  @override
  bool operator ==(Object other) =>
      other is PlanetParams &&
      other.colorIndex == colorIndex &&
      other.radiusFactor == radiusFactor &&
      _sameDimples(other.dimples, dimples) &&
      other.hasRing == hasRing &&
      other.ringTilt == ringTilt &&
      other.speckleSeed == speckleSeed;

  @override
  int get hashCode => Object.hash(colorIndex, radiusFactor,
      Object.hashAll(dimples), hasRing, ringTilt, speckleSeed);

  static bool _sameDimples(List<Dimple> a, List<Dimple> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
