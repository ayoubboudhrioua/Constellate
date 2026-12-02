import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';

/// The cyanotype "paper" behind every screen: deep blue fill, a fine 24 dp grid
/// (every 4th line a bit brighter) and a very faint paper grain.
class BlueprintBackground extends StatelessWidget {
  const BlueprintBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BlueprintColors.plateDeep,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // RepaintBoundary: the grid is painted once, not again on every scroll.
          const RepaintBoundary(
            child: CustomPaint(painter: BlueprintGridPainter()),
          ),
          ?child, // "?" = only add it to the list when it is not null

        ],
      ),
    );
  }
}

class BlueprintGridPainter extends CustomPainter {
  const BlueprintGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final minor = Paint()
      ..color = BlueprintColors.gridLine
      ..strokeWidth = Sizes.hairline;
    final major = Paint()
      ..color = BlueprintColors.gridLineMajor
      ..strokeWidth = Sizes.hairline;

    // Vertical lines, then horizontal lines. The +0.5 keeps 1 px lines crisp.
    var index = 0;
    for (var x = 0.0; x <= size.width; x += Sizes.gridCell, index++) {
      final paint = index % Sizes.gridMajorEvery == 0 ? major : minor;
      canvas.drawLine(Offset(x + 0.5, 0), Offset(x + 0.5, size.height), paint);
    }
    index = 0;
    for (var y = 0.0; y <= size.height; y += Sizes.gridCell, index++) {
      final paint = index % Sizes.gridMajorEvery == 0 ? major : minor;
      canvas.drawLine(Offset(0, y + 0.5), Offset(size.width, y + 0.5), paint);
    }

    // Paper grain: about one tiny dot per 30×30 dp, always at the same places (fixed seed).
    final random = Random(7);
    final count = (size.width * size.height / 900).round();
    final dots = [
      for (var i = 0; i < count; i++)
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
    ];
    canvas.drawPoints(
      PointMode.points,
      dots,
      Paint()
        ..color = BlueprintColors.grain
        ..strokeWidth = 1.5,
    );
  }

  // Nothing changes over time; a new size repaints automatically.
  @override
  bool shouldRepaint(BlueprintGridPainter oldDelegate) => false;
}
