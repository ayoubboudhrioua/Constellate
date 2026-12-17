/// Small rules applied to what ML Kit returns, before the lines reach the
/// spotter. Pure Dart, unit-tested.
library;

import 'dart:math';

/// One line as ML Kit placed it in the image.
class PlacedLine {
  const PlacedLine(this.text, {required this.centerX, required this.centerY, this.angle, this.confidence});

  final String text;

  /// The centre of the line's box, in image pixels.
  final double centerX;
  final double centerY;

  /// The line's rotation in degrees (0 = upright, 90 = turned clockwise), when known.
  final double? angle;

  /// ML Kit's confidence for the line (0 to 1), when known.
  final double? confidence;
}

/// The lines in reading order.
///
/// ML Kit reads a sideways or upside-down page well, but on a page turned by
/// 90° or 180° it returns the lines **last first** (checked on the emulator,
/// Dec 2026), which breaks « a definition continues on the next line ». So when
/// the lines lean more than 45° (their median angle), they are put back in
/// order: each centre is turned back by that angle, then sorted top to bottom,
/// then left to right. An upright page keeps ML Kit's own order.
List<String> inReadingOrder(List<PlacedLine> lines) {
  final angle = medianAngle(lines);
  if (angle == null || angle.abs() <= 45) return [for (final l in lines) l.text];
  final turn = -angle * pi / 180;
  final placed = [
    for (final l in lines)
      (
        text: l.text,
        x: l.centerX * cos(turn) - l.centerY * sin(turn),
        y: l.centerX * sin(turn) + l.centerY * cos(turn),
      ),
  ];
  placed.sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));
  return [for (final p in placed) p.text];
}

/// The median of the lines' angles (in -180…180), or null when none is known.
double? medianAngle(List<PlacedLine> lines) {
  final angles = [for (final l in lines) if (l.angle != null) _normalized(l.angle!)]..sort();
  if (angles.isEmpty) return null;
  final mid = angles.length ~/ 2;
  return angles.length.isOdd ? angles[mid] : (angles[mid - 1] + angles[mid]) / 2;
}

/// -179° and 180° are the same tilt: angles are brought into -180…180, and an
/// upside-down page (around ±180) is counted as +180 so the median is not 0.
double _normalized(double angle) {
  var a = angle % 360;
  if (a > 180) a -= 360;
  if (a <= -170) a += 360;
  return a;
}

/// The average confidence of the lines, or null when ML Kit gave none.
double? meanConfidence(List<PlacedLine> lines) {
  final values = [for (final l in lines) if (l.confidence != null) l.confidence!];
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}

/// Below this average confidence, the OCR screen says the reading is unsure
/// (often handwriting: ML Kit's Latin model is made for printed text).
/// Measured on the emulator (Dec 2026): printed pages 0.82–0.83 at every
/// rotation; a script font 0.59, with misread words (« Table de sutage »).
const double unsureReading = 0.65;

/// Images are read at most this many pixels on their long side: enough for
/// text, and a 50 MP photo does not take 200 MB of memory to read.
const int maxReadingSide = 2400;

/// The size to read an image of [width] × [height] at, or null when it is
/// already small enough (it is then read as it is).
({int width, int height})? readingSize(int width, int height, {int maxSide = maxReadingSide}) {
  final longest = max(width, height);
  if (longest <= maxSide || width <= 0 || height <= 0) return null;
  final scale = maxSide / longest;
  return (width: max(1, (width * scale).round()), height: max(1, (height * scale).round()));
}
