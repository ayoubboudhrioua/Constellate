import 'package:flutter/material.dart';

import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/coming_soon.dart';

/// « Réglages »: reduce motion, demo data, export / delete data, version, about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlueprintScaffold(
      title: 'Réglages',
      body: ComingSoon(caption: 'Réglages'),
    );
  }
}
