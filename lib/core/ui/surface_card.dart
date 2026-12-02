import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/tokens.dart';

/// A rounded translucent card (the mockups' panels), with an optional small
/// caption on top (« Ce qui a bougé », « Rappels »). It is a Material, so list
/// tiles inside it show their tap ripple.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    this.caption,
    required this.child,
    this.padding = const EdgeInsets.all(Spacing.lg),
    this.strong = false,
  });

  final String? caption;
  final Widget child;
  final EdgeInsets padding;

  /// A slightly brighter card (the hero card of Aujourd'hui).
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: strong ? palette.surfaceStrong : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: palette.surfaceBorder),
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
              if (caption != null) ...[
                Text(caption!, style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: palette.textMuted,
                    )),
                const SizedBox(height: Spacing.sm),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}
