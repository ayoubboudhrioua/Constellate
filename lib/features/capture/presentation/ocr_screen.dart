import 'package:flutter/material.dart';

import '../../../core/ui/blueprint_scaffold.dart';
import '../../../core/ui/coming_soon.dart';

/// « Capture → OCR »: recognized lines of a photo, to turn into concepts.
class OcrScreen extends StatelessWidget {
  const OcrScreen({super.key, this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return const BlueprintScaffold(
      title: 'Photo du tableau',
      body: ComingSoon(caption: 'Capture'),
    );
  }
}
