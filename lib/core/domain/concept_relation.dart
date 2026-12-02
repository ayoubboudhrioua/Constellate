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

/// True when "from [type] to" describes the same relation as [relation].
/// `contrastsWith` and `similarTo` have no direction: A–B is the same as B–A.
bool isSameRelation(
  ConceptRelation relation, {
  required String from,
  required String to,
  required EdgeType type,
}) {
  if (relation.type != type) return false;
  final sameDirection = relation.fromConceptId == from && relation.toConceptId == to;
  final reversed = relation.fromConceptId == to && relation.toConceptId == from;
  return sameDirection || (!type.isDirectional && reversed);
}
