import 'package:flutter/foundation.dart';

import '../../../core/domain/concept.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/concept_repository.dart';
import '../../wikipedia/domain/encyclopedia.dart';

/// idle (« Chercher sur Wikipédia ») → loading → found / nothingFound /
/// offline (no connection) / busy (Wikipédia asks to come back later).
enum WikiState { idle, loading, found, nothingFound, offline, busy }

/// ViewModel of the Wikipédia card on the Planète page. Nothing is sent before
/// the student taps « Chercher sur Wikipédia ».
class WikipediaPanelViewModel extends ChangeNotifier {
  WikipediaPanelViewModel({
    required this._encyclopedia,
    required this._editor,
    required this._concepts,
  });

  final Encyclopedia _encyclopedia;
  final ConceptEditor _editor;
  final ConceptRepository _concepts;

  WikiState _state = WikiState.idle;
  WikiSummary? _summary;
  List<String> _neighbours = [];
  String? _busyNeighbour;

  WikiState get state => _state;
  WikiSummary? get summary => _summary;

  /// « Notions voisines »: related articles that are not concepts yet.
  List<String> get neighbours => List.unmodifiable(_neighbours);

  /// The neighbour being added (its chip shows a spinner).
  String? get busyNeighbour => _busyNeighbour;

  void _set(WikiState state) {
    _state = state;
    notifyListeners();
  }

  /// Looks [concept] up: its summary, then its neighbours.
  Future<void> search(Concept concept) async {
    _set(WikiState.loading);
    try {
      final summary = await _encyclopedia.summary(concept.name);
      if (summary == null) {
        _set(WikiState.nothingFound);
        return;
      }
      _summary = summary;
      final titles = await _encyclopedia.related(summary.title);
      final existing = [for (final c in await _concepts.getAll()) c.name];
      _neighbours = newNeighbours(titles, conceptName: concept.name, existingNames: [...existing, summary.title]);
      _set(WikiState.found);
    } on EncyclopediaUnavailable catch (e) {
      _set(e.busy ? WikiState.busy : WikiState.offline);
    }
  }

  /// « Utiliser comme définition »: the summary's first sentences.
  Future<void> useAsDefinition(Concept concept) async {
    final summary = _summary;
    if (summary == null) return;
    await _editor.edit(concept.id, name: concept.name, definition: summary.shortDefinition());
  }

  /// « + »: the neighbour becomes a concept of [courseId], with its own
  /// Wikipédia summary as definition. Returns the result to show, or null when
  /// Wikipédia could not be reached.
  Future<SaveResult?> addNeighbour(String title, {String? courseId}) async {
    _busyNeighbour = title;
    notifyListeners();
    try {
      final summary = await _encyclopedia.summary(title);
      final result = await _editor.add(
        name: title,
        definition: summary?.shortDefinition() ?? '',
        courseId: courseId,
      );
      if (result is DuplicateName && courseId != null) {
        await _editor.linkToCourse(conceptId: result.existing.id, courseId: courseId);
      }
      _neighbours.remove(title);
      return result;
    } on EncyclopediaUnavailable {
      return null;
    } finally {
      _busyNeighbour = null;
      notifyListeners();
    }
  }

  /// « Pas pour moi »: the neighbour is hidden.
  void dismiss(String title) {
    _neighbours.remove(title);
    notifyListeners();
  }
}
