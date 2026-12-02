import '../../../core/domain/concept_status.dart';
import '../../../core/domain/edge_type.dart';

/// A concept as the sky needs it: identity, Leitner box and review status.
class SkyConcept {
  const SkyConcept({
    required this.id,
    required this.name,
    required this.box,
    required this.status,
    this.isDue = false,
  });

  final String id;
  final String name;
  final int box;
  final ConceptStatus status;

  /// Due now (a « Fragile » concept is not always due).
  final bool isDue;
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
