import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';

/// Which side the dot (the end that points at something) is on.
enum AnnotationPointing { left, right }

/// A thin cyan line with a dot at one end and a mono label at the other,
/// used to point at things like on an astronomer's chart:
///   ●──────  DÉFINITION      (pointing left)
///   SOURCES  ──────●         (pointing right)
class AnnotationLine extends StatelessWidget {
  const AnnotationLine({
    super.key,
    required this.label,
    this.length = 64,
    this.pointing = AnnotationPointing.left,
  });

  final String label;
  final double length;
  final AnnotationPointing pointing;

  @override
  Widget build(BuildContext context) {
    final pointsLeft = pointing == AnnotationPointing.left;
    final line = CustomPaint(
      size: Size(length, 12),
      painter: _AnnotationPainter(dotAtStart: pointsLeft),
    );
    final text = Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: BlueprintColors.cyan),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: pointsLeft
          ? [line, const SizedBox(width: Spacing.sm), text]
          : [text, const SizedBox(width: Spacing.sm), line],
    );
  }
}

class _AnnotationPainter extends CustomPainter {
  const _AnnotationPainter({required this.dotAtStart});

  final bool dotAtStart;

  @override
  void paint(Canvas canvas, Size size) {
    const dotRadius = 3.0;
    final y = size.height / 2;
    final paint = Paint()
      ..color = BlueprintColors.cyan
      ..strokeWidth = Sizes.hairline;
    final dot = Offset(dotAtStart ? dotRadius : size.width - dotRadius, y);
    final end = Offset(dotAtStart ? size.width : 0, y);

    canvas.drawLine(dot, end, paint);
    canvas.drawCircle(dot, dotRadius, paint);
  }

  @override
  bool shouldRepaint(_AnnotationPainter oldDelegate) =>
      oldDelegate.dotAtStart != dotAtStart;
}
