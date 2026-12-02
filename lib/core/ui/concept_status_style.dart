import 'package:flutter/material.dart';

import '../domain/concept_status.dart';
import '../theme/tokens.dart';

/// French label, icon and pill color for each status. A status is always shown
/// as words (+ icon in chips), never by color alone (accessibility rule).
///
/// The mockups' planet looks map to honest states: dry → « À revoir »,
/// cracking → « Fragile », shiny → « Stable ». No memory percentage is shown:
/// the app estimates a priority, it does not measure memory.
extension ConceptStatusStyle on ConceptStatus {
  String get label => switch (this) {
        ConceptStatus.none => 'À jour',
        ConceptStatus.due => 'À revoir',
        ConceptStatus.fragile => 'Fragile',
        ConceptStatus.stable => 'Stable',
        ConceptStatus.fresh => 'Nouveau',
      };

  IconData get icon => switch (this) {
        ConceptStatus.none => Icons.radio_button_unchecked,
        ConceptStatus.due => Icons.schedule,
        ConceptStatus.fragile => Icons.warning_amber,
        ConceptStatus.stable => Icons.check_circle,
        ConceptStatus.fresh => Icons.auto_awesome,
      };

  Color get color => switch (this) {
        ConceptStatus.none => StatusColors.none,
        ConceptStatus.due => StatusColors.due,
        ConceptStatus.fragile => StatusColors.fragile,
        ConceptStatus.stable => StatusColors.stable,
        ConceptStatus.fresh => StatusColors.fresh,
      };
}
