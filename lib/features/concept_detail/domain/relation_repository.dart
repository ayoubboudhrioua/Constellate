import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/edge_type.dart';

enum AddRelationResult {
  added,

  /// The same relation already exists (in either direction for symmetric types).
  duplicate,

  /// A concept can't be related to itself.
  selfRelation,
}

/// Typed relations between concepts (`concept_edges`).
abstract interface class RelationRepository {
  /// Every relation, re-emitted after every change.
  Stream<List<ConceptRelation>> watchAll();

  Future<List<ConceptRelation>> getAll();

  Future<AddRelationResult> add({
    required String fromConceptId,
    required String toConceptId,
    required EdgeType type,
  });

  Future<void> remove(String relationId);
}
