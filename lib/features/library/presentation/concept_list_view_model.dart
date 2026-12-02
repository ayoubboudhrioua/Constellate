import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/concept.dart';
import '../domain/concept_repository.dart';

/// What happened when the user pressed « Enregistrer ».
/// `sealed` = these 3 are the only possibilities, and `switch` must handle each one.
sealed class SaveResult {
  const SaveResult();
}

class Saved extends SaveResult {
  const Saved(this.concept);
  final Concept concept;
}

/// Another concept already has this name: the screen offers to open it instead.
class DuplicateName extends SaveResult {
  const DuplicateName(this.existing);
  final Concept existing;
}

class InvalidName extends SaveResult {
  const InvalidName(this.message);
  final String message;
}

/// ViewModel of the concept list (MVVM).
///
/// The screen reads its getters and calls its methods; it never talks to the
/// repository itself. After every change we reload from the repository and call
/// notifyListeners(), and Provider rebuilds the widgets that `watch` us.
class ConceptListViewModel extends ChangeNotifier {
  ConceptListViewModel(
    this._repository, {
    String Function()? newId,
    DateTime Function()? now,
  })  : _newId = newId ?? const Uuid().v4,
        _now = now ?? DateTime.now;

  final ConceptRepository _repository;
  final String Function() _newId;
  final DateTime Function() _now;

  List<Concept> _all = [];
  String _query = '';
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  String get query => _query;

  /// True when there are no concepts at all (not just no search results).
  bool get isEmpty => _all.isEmpty;

  /// Concepts matching the search, sorted by name.
  List<Concept> get concepts {
    final q = normalizeConceptName(_query);
    final visible = [
      for (final concept in _all)
        if (q.isEmpty || concept.normalizedName.contains(q)) concept,
    ];
    visible.sort((a, b) => a.normalizedName.compareTo(b.normalizedName));
    return visible;
  }

  Future<void> load() async {
    _all = await _repository.getAll();
    _isLoading = false;
    notifyListeners();
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  /// The concept that already uses [name] (case and spaces ignored), if any.
  /// [exceptId] lets a concept keep its own name while being edited.
  Concept? findDuplicate(String name, {String? exceptId}) {
    final normalized = normalizeConceptName(name);
    for (final concept in _all) {
      if (concept.normalizedName == normalized && concept.id != exceptId) {
        return concept;
      }
    }
    return null;
  }

  Future<SaveResult> add({required String name, String definition = ''}) async {
    final problem = _check(name);
    if (problem != null) return problem;

    final concept = Concept(
      id: _newId(),
      name: name.trim(),
      definition: definition.trim(),
      createdAt: _now(),
    );
    try {
      await _repository.add(concept);
    } on DuplicateConceptException catch (e) {
      return DuplicateName(e.existing);
    }
    await load();
    return Saved(concept);
  }

  Future<SaveResult> edit(
    String id, {
    required String name,
    required String definition,
  }) async {
    final problem = _check(name, exceptId: id);
    if (problem != null) return problem;

    final current = _all.firstWhere((c) => c.id == id);
    final updated = current.copyWith(name: name.trim(), definition: definition.trim());
    try {
      await _repository.update(updated);
    } on DuplicateConceptException catch (e) {
      return DuplicateName(e.existing);
    }
    await load();
    return Saved(updated);
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    await load();
  }

  /// Returns a problem with the name, or null if it can be saved.
  SaveResult? _check(String name, {String? exceptId}) {
    if (name.trim().isEmpty) return const InvalidName('Le nom ne peut pas être vide.');
    final existing = findDuplicate(name, exceptId: exceptId);
    return existing == null ? null : DuplicateName(existing);
  }
}
