import 'package:flutter/material.dart';

import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/coming_soon.dart';

/// « Révision »: full-screen session (no bottom bar).
/// With [conceptId], reviews only that concept (« Réviser maintenant »).
class ReviewSessionScreen extends StatelessWidget {
  const ReviewSessionScreen({super.key, this.conceptId});

  final String? conceptId;

  @override
  Widget build(BuildContext context) {
    return const BlueprintScaffold(
      title: 'Révision',
      body: ComingSoon(caption: 'Révision'),
    );
  }
}
