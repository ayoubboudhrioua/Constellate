import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../domain/orbit_layout.dart';
import '../../../core/domain/edge_type.dart';
import '../domain/sky_models.dart';

extension EdgeTypeLabel on EdgeType {
  /// Short mono label drawn at the middle of a relation line.
  String get label => switch (this) {
        EdgeType.prerequisiteOf => 'PRÉREQUIS',
        EdgeType.partOf => 'PARTIE DE',
        EdgeType.illustrates => 'ILLUSTRE',
        EdgeType.contrastsWith => 'CONTRASTE',
        EdgeType.similarTo => 'SIMILAIRE',
      };
}

/// Paints everything on the sky except the planets themselves (those are
/// ClayPlanet widgets on top): dashed orbits, the course star, relation lines.
/// All positions are relative to the center of the canvas, where the star is.
class SkyPainter extends CustomPainter {
  const SkyPainter({
    required this.placements,
    required this.edges,
    required this.orbitRadii,
    required this.bodyRadii,
    required this.starRadius,
    required this.labelStyle,
  });

  final Map<String, PlanetPlacement> placements;
  final List<SkyEdge> edges;
  final List<double> orbitRadii;

  /// Painted radius of each planet body, so lines stop at the planet's edge.
  final Map<String, double> bodyRadii;
  final double starRadius;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2); // (0, 0) = the star
    _paintOrbits(canvas);
    _paintStar(canvas);
    for (final edge in edges) {
      _paintEdge(canvas, edge);
    }
    canvas.restore();
  }

  /// Only the orbits that have planets on them are drawn.
  void _paintOrbits(Canvas canvas) {
    final used = placements.values.map((p) => p.orbit).toSet();
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = Sizes.hairline
      ..color = BlueprintColors.orbit;
    for (final orbit in used) {
      _dashedCircle(canvas, orbitRadii[orbit], paint);
    }
  }

  void _dashedCircle(Canvas canvas, double radius, Paint paint) {
    const dash = 6.0;
    const gap = 6.0;
    final count = (2 * pi * radius / (dash + gap)).floor();
    final step = 2 * pi / count;
    final sweep = step * dash / (dash + gap);
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, sweep, false, paint);
    }
  }

  /// Cream star with a soft glow and 8 short rays.
  void _paintStar(Canvas canvas) {
    final glowRect = Rect.fromCircle(center: Offset.zero, radius: starRadius * 3);
    canvas.drawCircle(
      Offset.zero,
      starRadius * 3,
      Paint()
        ..shader = RadialGradient(colors: [
          ClayColors.butter.withValues(alpha: 0.45),
          ClayColors.butter.withValues(alpha: 0),
        ]).createShader(glowRect),
    );

    final rayPaint = Paint()
      ..color = ClayColors.butter.withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final direction = Offset(cos(i * pi / 4), sin(i * pi / 4));
      final length = i.isEven ? 2.1 : 1.7; // long and short rays alternate
      canvas.drawLine(
          direction * starRadius * 1.3, direction * starRadius * length, rayPaint);
    }

    final coreRect = Rect.fromCircle(center: Offset.zero, radius: starRadius);
    canvas.drawCircle(
      Offset.zero,
      starRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: [Color.alphaBlend(ClayColors.highlight, ClayColors.butter), ClayColors.butter],
        ).createShader(coreRect),
    );
  }

  void _paintEdge(Canvas canvas, SkyEdge edge) {
    final from = placements[edge.fromId];
    final to = placements[edge.toId];
    if (from == null || to == null) return; // concept not in this course

    final a = Offset(from.x, from.y);
    final b = Offset(to.x, to.y);
    final distance = (b - a).distance;
    if (distance == 0) return;
    final direction = (b - a) / distance;

    // Stop the line a little before each planet's edge.
    final start = a + direction * ((bodyRadii[edge.fromId] ?? 0) + 4);
    final end = b - direction * ((bodyRadii[edge.toId] ?? 0) + 6);
    final paint = Paint()
      ..color = BlueprintColors.cyan
      ..strokeWidth = 1.2;
    canvas.drawLine(start, end, paint);

    if (edge.type.isDirectional) {
      // Arrowhead: a small triangle pointing along the line.
      const length = 9.0;
      const spread = 0.45; // radians on each side
      final angle = atan2(direction.dy, direction.dx);
      final arrow = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(end.dx - cos(angle - spread) * length, end.dy - sin(angle - spread) * length)
        ..lineTo(end.dx - cos(angle + spread) * length, end.dy - sin(angle + spread) * length)
        ..close();
      canvas.drawPath(arrow, paint);
    }

    // Type label at the middle, on a small dark plate so it stays readable.
    final text = TextPainter(
      text: TextSpan(text: edge.type.label, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final middle = (start + end) / 2;
    final plate = Rect.fromCenter(
        center: middle, width: text.width + 8, height: text.height + 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(plate, const Radius.circular(4)),
      Paint()..color = BlueprintColors.plateDeep.withValues(alpha: 0.85),
    );
    text.paint(canvas, plate.topLeft + const Offset(4, 2));
  }

  @override
  bool shouldRepaint(SkyPainter oldDelegate) =>
      !identical(oldDelegate.placements, placements) ||
      oldDelegate.labelStyle != labelStyle;
}
