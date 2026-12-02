import 'package:flutter/material.dart';

import '../domain/concept_status.dart';
import '../theme/tokens.dart';
import 'concept_status_style.dart';

/// A pastel pill showing a status as icon + French word (never color alone),
/// like « 29 % · elle sèche » in the mockups, but with an honest word.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.compact = false, this.suffix});

  final ConceptStatus status;

  /// Smaller, without the icon: the pills at the end of list rows.
  final bool compact;

  /// Extra words after the status, e.g. « À revoir · depuis 2 j ».
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final text = suffix == null ? status.label : '${status.label} · $suffix';
    return Semantics(
      label: 'Statut : $text',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? Spacing.sm : 10, vertical: compact ? 2 : 4),
        decoration: BoxDecoration(
          color: status.color,
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact) ...[
              Icon(status.icon, size: 14, color: Brand.navy),
              const SizedBox(width: 4),
            ],
            Text(
              text,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Brand.navy,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
