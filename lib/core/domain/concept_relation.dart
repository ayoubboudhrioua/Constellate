import 'edge_type.dart';

/// A typed relation between two concepts: "from [type] to",
/// e.g. Table de routage —prerequisiteOf→ OSPF. Stored in `concept_edges`.
class ConceptRelation {
  const ConceptRelation({
    required this.id,
    required this.fromConceptId,
    required this.toConceptId,
    required this.type,
    required this.createdAt,
  });

  final String id;
  final String fromConceptId;
  final String toConceptId;
  final EdgeType type;
  final DateTime createdAt;

  bool touches(String conceptId) =>
      fromConceptId == conceptId || toConceptId == conceptId;

  /// The concept at the other end, seen from [conceptId].
  String otherEnd(String conceptId) =>
      fromConceptId == conceptId ? toConceptId : fromConceptId;
}
