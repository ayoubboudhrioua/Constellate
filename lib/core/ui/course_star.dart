import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// The small star that stands for a course in lists and chips, in the course's clay color.
class CourseStar extends StatelessWidget {
  const CourseStar({super.key, required this.colorIndex, this.size = 24});

  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _StarPainter(
          ClayColors.planetPalette[colorIndex % ClayColors.planetPalette.length],
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    // 4-pointed star: points alternate between the outer and an inner radius.
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -pi / 2 + i * pi / 4;
      final radius = i.isEven ? outer : outer * 0.38;
      final point = center + Offset(cos(angle), sin(angle)) * radius;
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawCircle(
      center,
      outer * 0.9,
      Paint()
        ..color = color.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, outer * 0.3),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.color != color;
}
