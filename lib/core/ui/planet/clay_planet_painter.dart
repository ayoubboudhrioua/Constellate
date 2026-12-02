import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/concept_status.dart';
import '../../domain/planet_params.dart';
import '../../theme/tokens.dart';

/// Paints one glossy clay planet from its [PlanetParams] (pastel sphere, light
/// from the top-left, a bright reflection), like the « Pâte à modeler » planets
/// of the design deck.
///
/// The status changes the planet's *finish*, never its identity (color index,
/// size, dimples, ring stay the same), as on the deck's « États d'une planète »:
/// - Stable → shiny, with a thin bright outline (« Brillante »)
/// - Fragile → fine cracks across the clay (« Se fendille »)
/// - À revoir → dry: faded toward pale stone, matte, no reflection (« Sèche »)
/// - Nouveau → a small yellow sparkle
/// The status is also always said in words next to the planet (chips, labels).
class ClayPlanetPainter extends CustomPainter {
  const ClayPlanetPainter({
    required this.params,
    this.status = ConceptStatus.none,
    this.lifted = false,
  });

  final PlanetParams params;
  final ConceptStatus status;

  /// When true the drop shadow is bigger (the planet is "lifted").
  final bool lifted;

  /// The biggest body radius is 58 % of half the canvas: the rest is room for
  /// the ring, the outline and the sparkle.
  static const double bodyScale = 0.58;

  static double maxBodyRadius(Size size) => size.shortestSide / 2 * bodyScale;

  bool get _dry => status == ConceptStatus.due;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = maxBodyRadius(size) * params.radiusFactor;
    final identity = PlanetColors.palette[params.colorIndex];
    // A dry planet keeps a hint of its own color, faded toward pale stone.
    final base = _dry ? Color.lerp(identity, PlanetColors.dry, 0.78)! : identity;
    final body = Rect.fromCircle(center: center, radius: r);

    _paintDropShadow(canvas, center, r);
    if (params.hasRing) _paintRing(canvas, center, r, front: false);

    canvas.save();
    canvas.clipPath(Path()..addOval(body));
    _paintBody(canvas, center, r, body, base);
    _paintSpeckle(canvas, center, r);
    for (final dimple in params.dimples) {
      _paintDimple(canvas, center, r, dimple, base);
    }
    if (status == ConceptStatus.fragile) _paintCracks(canvas, center, r);
    _paintLighting(canvas, center, r, body);
    canvas.restore();

    if (params.hasRing) _paintRing(canvas, center, r, front: true);
    _paintStatus(canvas, center, r);
  }

  void _paintDropShadow(Canvas canvas, Offset center, double r) {
    final lift = lifted ? 1.8 : 1.0;
    canvas.drawCircle(
      center + Offset(0, r * 0.16 * lift),
      r * 0.92,
      Paint()
        ..color = PlanetColors.shadow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.18 * lift),
    );
  }

  /// A sphere: light top-left, the clay color in the middle, darker bottom-right.
  void _paintBody(Canvas canvas, Offset center, double r, Rect body, Color base) {
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.05,
          colors: [
            Color.lerp(base, Colors.white, _dry ? 0.25 : 0.5)!,
            base,
            Color.lerp(base, const Color(0xFF1B2450), _dry ? 0.2 : 0.3)!,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(body),
    );
  }

  void _paintRing(Canvas canvas, Offset center, double r, {required bool front}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.09
      ..strokeCap = StrokeCap.round
      ..color = front ? const Color(0xD9FFFFFF) : const Color(0x73FFFFFF);
    final ellipse = Rect.fromCenter(center: Offset.zero, width: r * 3.0, height: r * 0.75);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(params.ringTilt);
    // Angles go clockwise from the right: 0..π is the front half, π..2π the back.
    canvas.drawArc(ellipse, front ? 0 : pi, pi, false, paint);
    canvas.restore();
  }

  void _paintSpeckle(Canvas canvas, Offset center, double r) {
    final random = Random(params.speckleSeed); // same seed -> same dots
    final paint = Paint();
    for (var i = 0; i < 18; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final distance = sqrt(random.nextDouble()) * 0.95 * r;
      final dot = center + Offset(cos(angle), sin(angle)) * distance;
      paint.color = random.nextBool()
          ? Colors.black.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.12);
      canvas.drawCircle(dot, r * (0.01 + random.nextDouble() * 0.015), paint);
    }
  }

  void _paintDimple(Canvas canvas, Offset center, double r, Dimple dimple, Color base) {
    final dimpleCenter = center + Offset(dimple.dx, dimple.dy) * r;
    final radius = dimple.size * r;
    final rect = Rect.fromCircle(center: dimpleCenter, radius: radius);
    // A dent is lit the opposite way from a bump.
    canvas.drawCircle(
      dimpleCenter,
      radius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(base, Colors.black, 0.18)!,
            Color.lerp(base, Colors.white, 0.25)!,
          ],
        ).createShader(rect),
    );
  }

  /// « Se fendille »: thin diagonal cracks, a light line beside a dark one.
  void _paintCracks(Canvas canvas, Offset center, double r) {
    final light = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = max(1.0, r * 0.05)
      ..strokeCap = StrokeCap.round;
    final dark = Paint()
      ..color = const Color(0xFF1B2450).withValues(alpha: 0.22)
      ..strokeWidth = max(1.0, r * 0.04)
      ..strokeCap = StrokeCap.round;
    for (var i = -2; i <= 2; i++) {
      final offset = Offset(i * r * 0.42, 0);
      final from = center + offset + Offset(-r * 0.6, -r);
      final to = center + offset + Offset(r * 0.6, r);
      canvas.drawLine(from, to, light);
      canvas.drawLine(from + Offset(r * 0.07, 0), to + Offset(r * 0.07, 0), dark);
    }
  }

  void _paintLighting(Canvas canvas, Offset center, double r, Rect body) {
    // The glossy reflection (dry clay has almost none).
    final spot = Rect.fromCenter(
      center: center + Offset(-r * 0.36, -r * 0.42),
      width: r * 0.62,
      height: r * 0.42,
    );
    canvas.drawOval(
      spot,
      Paint()
        ..color = PlanetColors.highlight.withValues(alpha: _dry ? 0.18 : 0.7)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.1),
    );
    // A soft shade on the far side.
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(body),
      Path()
        ..addOval(Rect.fromCircle(
          center: center + Offset(-r * 0.18, -r * 0.18),
          radius: r * 1.02,
        )),
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..color = PlanetColors.shadow.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.05),
    );
  }

  void _paintStatus(Canvas canvas, Offset center, double r) {
    switch (status) {
      case ConceptStatus.stable:
        // « Brillante »: a thin bright outline.
        canvas.drawCircle(
          center,
          r * 1.14,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(1.2, r * 0.05)
            ..color = Colors.white.withValues(alpha: 0.85),
        );
      case ConceptStatus.fresh:
        _paintSparkle(canvas, center + Offset(r * 0.85, -r * 0.85), r * 0.32);
      case ConceptStatus.none || ConceptStatus.due || ConceptStatus.fragile:
        break; // their look is in the clay itself
    }
  }

  /// 4-pointed yellow star for « Nouveau ».
  void _paintSparkle(Canvas canvas, Offset at, double size) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -pi / 2 + i * pi / 4;
      final radius = i.isEven ? size : size * 0.35;
      final point = at + Offset(cos(angle), sin(angle)) * radius;
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = Brand.soleil);
  }

  @override
  bool shouldRepaint(ClayPlanetPainter oldDelegate) =>
      oldDelegate.params != params ||
      oldDelegate.status != status ||
      oldDelegate.lifted != lifted;
}
