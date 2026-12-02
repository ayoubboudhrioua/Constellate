import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../domain/review_status.dart';

extension ReviewStatusStyle on ReviewStatus {
  String get label => switch (this) {
        ReviewStatus.due => 'À revoir',
        ReviewStatus.fragile => 'Fragile',
        ReviewStatus.stable => 'Stable',
        ReviewStatus.fresh => 'Nouveau',
      };

  IconData get icon => switch (this) {
        ReviewStatus.due => Icons.schedule,
        ReviewStatus.fragile => Icons.warning_amber,
        ReviewStatus.stable => Icons.check_circle,
        ReviewStatus.fresh => Icons.auto_awesome,
      };

  Color get color => switch (this) {
        ReviewStatus.due => StatusColors.due,
        ReviewStatus.fragile => StatusColors.fragile,
        ReviewStatus.stable => StatusColors.stable,
        ReviewStatus.fresh => StatusColors.fresh,
      };
}

/// A pill showing a status as icon + French label (never color alone).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ReviewStatus status;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Statut : ${status.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
        decoration: BoxDecoration(
          color: status.color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(Radii.chip),
          border: Border.all(color: status.color.withValues(alpha: 0.7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 16, color: status.color),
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
