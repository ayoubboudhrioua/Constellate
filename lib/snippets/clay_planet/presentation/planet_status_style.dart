import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../domain/planet_status.dart';

/// French label, icon and color for each status. A status is always shown as
/// icon + text next to the planet, never by the halo color alone.
extension PlanetStatusStyle on PlanetStatus {
  String get label => switch (this) {
        PlanetStatus.none => 'À jour',
        PlanetStatus.due => 'À revoir',
        PlanetStatus.fragile => 'Fragile',
        PlanetStatus.stable => 'Stable',
        PlanetStatus.fresh => 'Nouveau',
      };

  IconData get icon => switch (this) {
        PlanetStatus.none => Icons.radio_button_unchecked,
        PlanetStatus.due => Icons.schedule,
        PlanetStatus.fragile => Icons.warning_amber,
        PlanetStatus.stable => Icons.check_circle,
        PlanetStatus.fresh => Icons.auto_awesome,
      };

  Color get color => switch (this) {
        PlanetStatus.none => BlueprintColors.inkMuted,
        PlanetStatus.due => StatusColors.due,
        PlanetStatus.fragile => StatusColors.fragile,
        PlanetStatus.stable => StatusColors.stable,
        PlanetStatus.fresh => StatusColors.fresh,
      };
}
