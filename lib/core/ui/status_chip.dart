import 'package:flutter/material.dart';

import '../domain/concept_status.dart';
import '../theme/tokens.dart';
import 'concept_status_style.dart';

/// A pill showing a status as icon + French label (never color alone).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.compact = false});

  final ConceptStatus status;

  /// Smaller padding, for dense lists.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Statut : ${status.label}',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Spacing.sm : Spacing.md,
          vertical: compact ? 2 : 6,
        ),
        decoration: BoxDecoration(
          color: status.color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(Radii.chip),
          border: Border.all(color: status.color.withValues(alpha: 0.7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: compact ? 14 : 16, color: status.color),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: BlueprintColors.ink),
            ),
          ],
        ),
      ),
    );
  }
}
