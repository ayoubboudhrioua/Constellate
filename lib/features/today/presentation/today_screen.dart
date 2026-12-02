import 'package:flutter/material.dart';

import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/coming_soon.dart';

/// « Aujourd'hui »: what is due, ordered by priority, with the reason why.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlueprintScaffold(
      title: "Aujourd'hui",
      body: ComingSoon(caption: "Aujourd'hui"),
    );
  }
}
