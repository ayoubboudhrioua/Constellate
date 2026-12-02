import '../../../core/domain/concept.dart';

/// Where concepts are stored. The ViewModel only knows this interface, so the
/// in-memory version used now can be swapped for a Drift (SQLite) version in the
/// MVP without touching the ViewModel or the screen.
///
/// Methods return Futures because a real database answers asynchronously.
abstract interface class ConceptRepository {
  Future<List<Concept>> getAll();

  /// Finds a concept by name, ignoring case and surrounding spaces.
  Future<Concept?> findByName(String name);

  /// Throws [DuplicateConceptException] if the name is already used.
  Future<void> add(Concept concept);

  /// Throws [DuplicateConceptException] if another concept already has the new name.
  Future<void> update(Concept concept);

  Future<void> delete(String id);
}

/// Last line of defense against duplicates (in the MVP: a unique index on the
/// normalized name). The ViewModel checks first, to offer « Ouvrir » instead.
class DuplicateConceptException implements Exception {
  const DuplicateConceptException(this.existing);

  final Concept existing;

  @override
  String toString() => 'DuplicateConceptException: « ${existing.name} » exists';
}
