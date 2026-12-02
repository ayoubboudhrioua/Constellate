import '../../clay_planet/domain/planet_status.dart';

/// Typed relation between two concepts (same enum as the MVP `concept_edges.type`).
enum EdgeType {
  prerequisiteOf,
  partOf,
  illustrates,
  contrastsWith,
  similarTo;

  /// Directional types get an arrowhead (A → B means something different from B → A).
  /// `similarTo` and `contrastsWith` go both ways. `similarTo` is never a prerequisite.
  bool get isDirectional =>
      this == prerequisiteOf || this == partOf || this == illustrates;
}

/// A concept as the sky needs it: identity, Leitner box and review status.
class SkyConcept {
  const SkyConcept({
    required this.id,
    required this.name,
    required this.box,
    required this.status,
  });

  final String id;
  final String name;
  final int box;
  final PlanetStatus status;
}

/// "from [type] to", e.g. Table de routage —prerequisiteOf→ OSPF.
class SkyEdge {
  const SkyEdge({required this.fromId, required this.toId, required this.type});

  final String fromId;
  final String toId;
  final EdgeType type;
}

class SkyCourse {
  const SkyCourse({
    required this.name,
    required this.plateNumber,
    required this.concepts,
    required this.edges,
  });

  final String name;
  final int plateNumber; // shown as « PL. 01 »
  final List<SkyConcept> concepts;
  final List<SkyEdge> edges;
}
