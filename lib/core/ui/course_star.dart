import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A course is a star: a small glowing yellow sun (the « ● Réseaux » chips and
/// the course rows of the mockups).
class CourseStar extends StatelessWidget {
  const CourseStar({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: const SunPainter()),
    );
  }
}

/// A glossy yellow sun with a soft glow. Also used at the centre of each system.
class SunPainter extends CustomPainter {
  const SunPainter({this.glow = true});

  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 * (glow ? 0.62 : 1);
    if (glow) {
      canvas.drawCircle(
        center,
        radius * 1.6,
        Paint()
          ..shader = RadialGradient(colors: [
            Brand.soleil.withValues(alpha: 0.45),
            Brand.soleil.withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: center, radius: radius * 1.6)),
      );
    }
    final body = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [Color(0xFFFFF3C4), Brand.soleil, Color(0xFFF0B43C)],
          stops: [0, 0.55, 1],
        ).createShader(body),
    );
  }

  @override
  bool shouldRepaint(SunPainter oldDelegate) => oldDelegate.glow != glow;
}
