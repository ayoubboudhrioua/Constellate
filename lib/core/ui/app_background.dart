import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/tokens.dart';

/// The background of every screen: a blue gradient with a fine grid (Plan), or
/// a dark violet night with stars (Galaxie).
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.background,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // RepaintBoundary: the decoration is painted once, not on every scroll.
          RepaintBoundary(
            child: CustomPaint(
              painter: palette.isGalaxie
                  ? StarsPainter(palette.gridLine)
                  : GridPainter(palette.gridLine),
            ),
          ),
          ?child, // "?" = only add it to the list when it is not null
        ],
      ),
    );
  }
}

/// Plan: the cyanotype grid.
class GridPainter extends CustomPainter {
  const GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = Sizes.hairline;
    for (var x = 0.0; x <= size.width; x += Sizes.gridCell) {
      canvas.drawLine(Offset(x + 0.5, 0), Offset(x + 0.5, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += Sizes.gridCell) {
      canvas.drawLine(Offset(0, y + 0.5), Offset(size.width, y + 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) => oldDelegate.color != color;
}

/// Galaxie: small stars, always at the same places (fixed seed).
class StarsPainter extends CustomPainter {
  const StarsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(11);
    final count = (size.width * size.height / 5200).round();
    final small = <Offset>[];
    final paint = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      final point = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
      if (random.nextDouble() < 0.12) {
        canvas.drawCircle(point, 1.4, paint); // a few brighter stars
      } else {
        small.add(point);
      }
    }
    canvas.drawPoints(
      PointMode.points,
      small,
      Paint()
        ..color = color.withValues(alpha: color.a * 0.6)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(StarsPainter oldDelegate) => oldDelegate.color != color;
}
