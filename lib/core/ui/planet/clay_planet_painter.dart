import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../../domain/planet_params.dart';
import '../../domain/concept_status.dart';

/// Paints one clay planet from its [PlanetParams], with the light always coming
/// from the top-left. The status layer is painted last, on top, so it never
/// changes what the planet itself looks like.
class ClayPlanetPainter extends CustomPainter {
  const ClayPlanetPainter({
    required this.params,
    this.status = ConceptStatus.none,
    this.lifted = false,
  });

  final PlanetParams params;
  final ConceptStatus status;

  /// When true the drop shadow is bigger and further away (planet "lifted" off the paper).
  final bool lifted;

  /// The biggest body radius is 58% of half the canvas: the rest is room for
  /// the ring and the status halo.
  static const double bodyScale = 0.58;

  static double maxBodyRadius(Size size) => size.shortestSide / 2 * bodyScale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = maxBodyRadius(size) * params.radiusFactor;
    final base = ClayColors.planetPalette[params.colorIndex];
    final body = Rect.fromCircle(center: center, radius: r);

    // 1. Soft drop shadow under the planet.
    _paintDropShadow(canvas, center, r);
    // 2. Back half of the ring (behind the planet).
    if (params.hasRing) _paintRing(canvas, center, r, front: false);

    // 3–6 are clipped to the planet circle.
    canvas.save();
    canvas.clipPath(Path()..addOval(body));
    // 3. Flat clay body.
    canvas.drawCircle(center, r, Paint()..color = base);
    // 4. Speckle: tiny dots, like grit in the clay.
    _paintSpeckle(canvas, center, r);
    // 5. Thumbprint dimples.
    for (final dimple in params.dimples) {
      _paintDimple(canvas, center, r, dimple, base);
    }
    // 6. Lighting: highlight top-left, crescent shadow bottom-right.
    _paintLighting(canvas, center, r, body);
    canvas.restore();

    // 7. Front half of the ring (in front of the planet).
    if (params.hasRing) _paintRing(canvas, center, r, front: true);
    // 8. Status layer on top.
    _paintStatus(canvas, center, r);
  }

  void _paintDropShadow(Canvas canvas, Offset center, double r) {
    final lift = lifted ? 1.8 : 1.0;
    final paint = Paint()
      ..color = ClayColors.shadow
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.16 * lift);
    canvas.drawCircle(center + Offset(0, r * 0.14 * lift), r * 0.95, paint);
  }

  void _paintRing(Canvas canvas, Offset center, double r, {required bool front}) {
    // The ring uses the "opposite" clay color so it stands out from the body.
    final ringColor =
        ClayColors.planetPalette[(params.colorIndex + 3) % PlanetParams.colorCount];
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.14
      ..strokeCap = StrokeCap.round
      // The back half is a bit darker: it is in the planet's shadow.
      ..color = front
          ? ringColor
          : Color.lerp(ringColor, BlueprintColors.plateDeep, 0.3)!;
    final ellipse =
        Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.8);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(params.ringTilt);
    // Angles go clockwise from the right: 0..π is the lower (front) half,
    // π..2π the upper (back) half.
    canvas.drawArc(ellipse, front ? 0 : pi, pi, false, paint);
    canvas.restore();
  }

  void _paintSpeckle(Canvas canvas, Offset center, double r) {
    final random = Random(params.speckleSeed); // same seed -> same dots
    final paint = Paint();
    for (var i = 0; i < 22; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final distance = sqrt(random.nextDouble()) * 0.95 * r; // uniform in the disk
      final dot = center + Offset(cos(angle), sin(angle)) * distance;
      paint.color = random.nextBool()
          ? Colors.black.withValues(alpha: 0.10)
          : Colors.white.withValues(alpha: 0.14);
      canvas.drawCircle(dot, r * (0.012 + random.nextDouble() * 0.018), paint);
    }
  }

  void _paintDimple(
      Canvas canvas, Offset center, double r, Dimple dimple, Color base) {
    final dimpleCenter = center + Offset(dimple.dx, dimple.dy) * r;
    final radius = dimple.size * r;
    final rect = Rect.fromCircle(center: dimpleCenter, radius: radius);
    // A dent is lit the opposite way from a bump: its top-left wall is in
    // shadow, its bottom-right wall catches the light.
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(base, Colors.black, 0.32)!,
          Color.lerp(base, Colors.white, 0.22)!,
        ],
      ).createShader(rect);
    canvas.drawCircle(dimpleCenter, radius, paint);
  }

  void _paintLighting(Canvas canvas, Offset center, double r, Rect body) {
    final highlight = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.45, -0.5),
        radius: 0.75,
        colors: [ClayColors.highlight, ClayColors.highlight.withValues(alpha: 0)],
      ).createShader(body);
    canvas.drawCircle(center, r, highlight);

    // Crescent = the planet minus a slightly bigger circle moved to the top-left.
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(body),
      Path()
        ..addOval(Rect.fromCircle(
          center: center + Offset(-r * 0.22, -r * 0.22),
          radius: r * 1.02,
        )),
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..color = ClayColors.shadow.withValues(alpha: 0.32)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.06),
    );
  }

  void _paintStatus(Canvas canvas, Offset center, double r) {
    final ringRadius = r * 1.22;
    final thin = max(1.5, r * 0.045);
    switch (status) {
      case ConceptStatus.none:
        return;
      case ConceptStatus.due:
        // Amber halo: a soft blurred glow plus a crisp line.
        canvas.drawCircle(
          center,
          ringRadius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.18
            ..color = StatusColors.due.withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.08),
        );
        canvas.drawCircle(center, ringRadius, _stroke(StatusColors.due, thin));
      case ConceptStatus.fragile:
        // Dashed coral ring: 14 short arcs.
        const dashes = 14;
        const step = 2 * pi / dashes;
        final paint = _stroke(StatusColors.fragile, thin)
          ..strokeCap = StrokeCap.round;
        final rect = Rect.fromCircle(center: center, radius: ringRadius);
        for (var i = 0; i < dashes; i++) {
          canvas.drawArc(rect, i * step, step * 0.55, false, paint);
        }
      case ConceptStatus.stable:
        canvas.drawCircle(
            center, ringRadius, _stroke(StatusColors.stable, max(1.0, r * 0.03)));
      case ConceptStatus.fresh:
        _paintSparkle(canvas, center + Offset(r * 0.82, -r * 0.82), r * 0.3);
    }
  }

  /// 4-pointed star badge for « Nouveau ».
  void _paintSparkle(Canvas canvas, Offset at, double size) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -pi / 2 + i * pi / 4;
      final radius = i.isEven ? size : size * 0.35;
      final point = at + Offset(cos(angle), sin(angle)) * radius;
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = StatusColors.fresh);
    canvas.drawPath(path, _stroke(BlueprintColors.plateDeep, max(1.0, size * 0.08)));
  }

  Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  @override
  bool shouldRepaint(ClayPlanetPainter oldDelegate) =>
      oldDelegate.params != params ||
      oldDelegate.status != status ||
      oldDelegate.lifted != lifted;
}
