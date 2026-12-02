import '../../../core/domain/concept.dart';

/// Where concepts are stored. ViewModels only know this interface; the app uses
/// DriftConceptRepository (SQLite), and tests can swap in another implementation.
///
/// Methods return Futures because a real database answers asynchronously.
/// `watch...` methods return Streams: they emit again every time the data changes,
/// so every screen showing concepts stays up to date.
abstract interface class ConceptRepository {
  Future<List<Concept>> getAll();

  /// All concepts, sorted by name, re-emitted after every change.
  Stream<List<Concept>> watchAll();

  Future<Concept?> getById(String id);

  /// Emits null once the concept is deleted.
  Stream<Concept?> watchById(String id);

  /// Finds a concept by name, ignoring case and surrounding spaces.
  Future<Concept?> findByName(String name);

  /// Throws [DuplicateConceptException] if the name is already used.
  /// The Drift version also creates the concept's review card, due now (box 1).
  Future<void> add(Concept concept);

  /// Throws [DuplicateConceptException] if another concept already has the new name.
  Future<void> update(Concept concept);

  /// Deletes the concept with its review card, review history and relations;
  /// its course links and evidence links go with it (cascade).
  Future<void> delete(String id);

  /// One idea = one concept: moves everything of [removeId] (courses, sources,
  /// relations, definition if [keepId] has none) onto [keepId], then deletes [removeId].
  /// [keepId] keeps its own review history.
  Future<void> merge({required String keepId, required String removeId});
}

/// Last line of defense against duplicates (in the MVP: a unique index on the
/// normalized name). The ViewModel checks first, to offer « Ouvrir » instead.
class DuplicateConceptException implements Exception {
  const DuplicateConceptException(this.existing);

  final Concept existing;

  @override
  String toString() => 'DuplicateConceptException: « ${existing.name} » exists';
}
