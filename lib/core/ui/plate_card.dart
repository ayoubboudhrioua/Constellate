import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A flat blueprint card: plate fill, 1 dp hairline border, no shadow, a mono
/// caption top-left (« FIG. 2 », « COURS ») and tiny L-shaped registration marks
/// in the 4 corners, like on a printed plate.
class PlateCard extends StatelessWidget {
  const PlateCard({
    super.key,
    required this.caption,
    required this.child,
    this.padding = const EdgeInsets.all(Spacing.xl),
  });

  /// Written in UPPERCASE automatically.
  final String caption;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      // foregroundPainter = drawn on top of the card.
      foregroundPainter: const _RegistrationMarksPainter(),
      // A Material (not a plain box) so list tiles inside show their tap ripple.
      child: Material(
        color: BlueprintColors.plate,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
          side: const BorderSide(color: BlueprintColors.hairline, width: Sizes.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(caption.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: Spacing.md),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegistrationMarksPainter extends CustomPainter {
  const _RegistrationMarksPainter();

  static const double inset = 7;
  static const double arm = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BlueprintColors.inkMuted
      ..strokeWidth = Sizes.hairline;

    // One "L" per corner: (corner point, horizontal direction, vertical direction).
    final corners = [
      (const Offset(inset, inset), 1.0, 1.0),
      (Offset(size.width - inset, inset), -1.0, 1.0),
      (Offset(inset, size.height - inset), 1.0, -1.0),
      (Offset(size.width - inset, size.height - inset), -1.0, -1.0),
    ];
    for (final (corner, dx, dy) in corners) {
      canvas.drawLine(corner, corner + Offset(arm * dx, 0), paint);
      canvas.drawLine(corner, corner + Offset(0, arm * dy), paint);
    }
  }

  @override
  bool shouldRepaint(_RegistrationMarksPainter oldDelegate) => false;
}
