import 'package:flutter/material.dart';

import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/coming_soon.dart';

/// « Fiche concept »: definition, sources, relations, review history, next due date.
class ConceptDetailScreen extends StatelessWidget {
  const ConceptDetailScreen({super.key, required this.conceptId});

  final String conceptId;

  @override
  Widget build(BuildContext context) {
    return const BlueprintScaffold(
      title: 'Fiche concept',
      body: ComingSoon(caption: 'Fiche concept'),
    );
  }
}
