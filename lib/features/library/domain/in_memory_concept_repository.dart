import 'dart:async';

import '../../../core/domain/concept.dart';
import 'concept_repository.dart';

/// Keeps concepts in a Map in memory (lost when the app closes). Used by unit
/// tests; the app uses DriftConceptRepository.
class InMemoryConceptRepository implements ConceptRepository {
  InMemoryConceptRepository([List<Concept> initial = const []]) {
    for (final concept in initial) {
      _byId[concept.id] = concept;
    }
  }

  final Map<String, Concept> _byId = {};

  /// Fires after every change, so watch streams can emit the new state.
  final StreamController<void> _changes = StreamController.broadcast();

  List<Concept> get _sorted => _byId.values.toList()
    ..sort((a, b) => a.normalizedName.compareTo(b.normalizedName));

  @override
  Future<List<Concept>> getAll() async => List.unmodifiable(_byId.values);

  @override
  Stream<List<Concept>> watchAll() async* {
    yield _sorted;
    yield* _changes.stream.map((_) => _sorted);
  }

  @override
  Future<Concept?> getById(String id) async => _byId[id];

  @override
  Stream<Concept?> watchById(String id) async* {
    yield _byId[id];
    yield* _changes.stream.map((_) => _byId[id]);
  }

  @override
  Future<Concept?> findByName(String name) async => _findByName(name);

  @override
  Future<void> add(Concept concept) async {
    final existing = _findByName(concept.name);
    if (existing != null) throw DuplicateConceptException(existing);
    _byId[concept.id] = concept;
    _changes.add(null);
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
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _byId.remove(id);
    _changes.add(null);
  }

  @override
  Future<void> merge({required String keepId, required String removeId}) async {
    final keep = _byId[keepId];
    final remove = _byId[removeId];
    if (keep == null || remove == null || keepId == removeId) return;
    if (keep.definition.isEmpty && remove.definition.isNotEmpty) {
      _byId[keepId] = keep.copyWith(definition: remove.definition);
    }
    await delete(removeId);
  }

  Concept? _findByName(String name) {
    final normalized = normalizeConceptName(name);
    for (final concept in _byId.values) {
      if (concept.normalizedName == normalized) return concept;
    }
    return null;
  }
}
