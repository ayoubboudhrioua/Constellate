import 'package:uuid/uuid.dart';

import '../../../core/domain/concept.dart';
import 'concept_repository.dart';
import 'course_repository.dart';

/// What happened when the user pressed « Enregistrer ».
/// `sealed` = these 3 are the only possibilities, and `switch` must handle each one.
sealed class SaveResult {
  const SaveResult();
}

class Saved extends SaveResult {
  const Saved(this.concept);
  final Concept concept;
}

/// Another concept already has this name: the form offers to open it, or to add
/// it to the chosen course, instead of creating a duplicate.
class DuplicateName extends SaveResult {
  const DuplicateName(this.existing);
  final Concept existing;
}

class InvalidName extends SaveResult {
  const InvalidName(this.message);
  final String message;
}

/// Creates and edits concepts with the "one idea = one concept" rule.
///
/// Started as the snippet's ConceptListViewModel; it is now a plain Dart service
/// (no Flutter) because the concept form is opened from several places (Library,
/// Capture, OCR). The duplicate check asks the repository, so it always sees
/// the latest data.
class ConceptEditor {
  ConceptEditor(
    this._concepts,
    this._courses, {
    String Function()? newId,
    DateTime Function()? now,
  })  : _newId = newId ?? const Uuid().v4,
        _now = now ?? DateTime.now;

  final ConceptRepository _concepts;
  final CourseRepository _courses;
  final String Function() _newId;
  final DateTime Function() _now;

  /// Creates a concept, linked to [courseId] if given.
  Future<SaveResult> add({
    required String name,
    String definition = '',
    String? courseId,
  }) async {
    final problem = await _check(name);
    if (problem != null) return problem;

    final concept = Concept(
      id: _newId(),
      name: name.trim(),
      definition: definition.trim(),
      createdAt: _now(),
    );
    try {
      await _concepts.add(concept);
    } on DuplicateConceptException catch (e) {
      return DuplicateName(e.existing);
    }
    if (courseId != null) {
      await _courses.link(courseId: courseId, conceptId: concept.id);
    }
    return Saved(concept);
  }

  Future<SaveResult> edit(
    String id, {
    required String name,
    required String definition,
  }) async {
    final problem = await _check(name, exceptId: id);
    if (problem != null) return problem;

    final current = await _concepts.getById(id);
    if (current == null) return const InvalidName('Ce concept n\'existe plus.');
    final updated = current.copyWith(name: name.trim(), definition: definition.trim());
    try {
      await _concepts.update(updated);
    } on DuplicateConceptException catch (e) {
      return DuplicateName(e.existing);
    }
    return Saved(updated);
  }

  /// « Ajouter « OSPF » à ce cours »: the answer to a duplicate when a course was chosen.
  Future<void> linkToCourse({required String conceptId, required String courseId}) =>
      _courses.link(courseId: courseId, conceptId: conceptId);

  /// Returns a problem with the name, or null if it can be saved.
  /// [exceptId] lets a concept keep its own name while being edited.
  Future<SaveResult?> _check(String name, {String? exceptId}) async {
    if (name.trim().isEmpty) return const InvalidName('Le nom ne peut pas être vide.');
    final existing = await _concepts.findByName(name);
    if (existing == null || existing.id == exceptId) return null;
    return DuplicateName(existing);
  }
}
