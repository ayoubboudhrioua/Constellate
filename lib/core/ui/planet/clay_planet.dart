import 'package:flutter/material.dart';

import '../../domain/planet_params.dart';
import '../../domain/concept_status.dart';
import 'clay_planet_painter.dart';

/// A clay planet widget: a square canvas of [size] dp painted by [ClayPlanetPainter].
///
/// Usage: `ClayPlanet(params: PlanetParams.fromId(concept.id), semanticLabel: concept.name)`.
class ClayPlanet extends StatelessWidget {
  const ClayPlanet({
    super.key,
    required this.params,
    this.status = ConceptStatus.none,
    this.size = 96,
    this.lifted = false,
    this.semanticLabel,
  });

  final PlanetParams params;
  final ConceptStatus status;
  final double size;
  final bool lifted;

  /// Read by screen readers, e.g. « OSPF, À revoir ».
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: ClayPlanetPainter(params: params, status: status, lifted: lifted),
      ),
    );
  }
}
