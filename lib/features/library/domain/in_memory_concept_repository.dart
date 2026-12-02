import '../../../core/domain/concept.dart';
import 'concept_repository.dart';

/// Keeps concepts in a Map in memory (lost when the app closes).
// TODO(mvp): DriftConceptRepository implements ConceptRepository.
class InMemoryConceptRepository implements ConceptRepository {
  InMemoryConceptRepository([List<Concept> initial = const []]) {
    for (final concept in initial) {
      _byId[concept.id] = concept;
    }
  }

  final Map<String, Concept> _byId = {};

  @override
  Future<List<Concept>> getAll() async => List.unmodifiable(_byId.values);

  @override
  Future<Concept?> findByName(String name) async => _findByName(name);

  @override
  Future<void> add(Concept concept) async {
    final existing = _findByName(concept.name);
    if (existing != null) throw DuplicateConceptException(existing);
    _byId[concept.id] = concept;
  }

  @override
  Future<void> update(Concept concept) async {
    if (!_byId.containsKey(concept.id)) {
      throw StateError('No concept with id ${concept.id}');
    }
    final existing = _findByName(concept.name);
    // Keeping its own name (even with different case) is fine.
    if (existing != null && existing.id != concept.id) {
      throw DuplicateConceptException(existing);
    }
    _byId[concept.id] = concept;
  }

  @override
  Future<void> delete(String id) async => _byId.remove(id);

  Concept? _findByName(String name) {
    final normalized = normalizeConceptName(name);
    for (final concept in _byId.values) {
      if (concept.normalizedName == normalized) return concept;
    }
    return null;
  }
}
