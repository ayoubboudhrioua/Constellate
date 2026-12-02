import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Temporary body for a screen that is not built yet (removed once every feature exists).
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.caption});

  /// Mono caption, e.g. « PL. 00 — AUJOURD'HUI ».
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(caption.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: Spacing.sm),
            const Text('À venir.'),
          ],
        ),
      ),
    );
  }
}
