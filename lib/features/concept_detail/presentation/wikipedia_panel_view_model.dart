import 'package:flutter/foundation.dart';

import '../../../core/domain/concept.dart';
import '../../../core/domain/course.dart';
import '../../library/domain/concept_editor.dart';
import '../../library/domain/concept_repository.dart';
import '../../library/domain/course_repository.dart';
import '../../wikipedia/domain/article_ranking.dart';
import '../../wikipedia/domain/encyclopedia.dart';

/// idle (« Chercher sur Wikipédia ») → loading → found (one article stands
/// out, or the student picked one) / choose (« Lequel correspond ? ») /
/// declined (« Aucun ») / nothingFound / offline (no connection) / busy
/// (Wikipédia asks to come back later) / server (Wikipédia refused or failed).
enum WikiState { idle, loading, found, choose, declined, nothingFound, offline, busy, server }

/// ViewModel of the Wikipédia card on the Planète page. Nothing is sent before
/// the student taps « Chercher sur Wikipédia », and then only the concept's
/// name and its course's name. The definition and the other concepts, which
/// help choose the right article, stay on the phone.
class WikipediaPanelViewModel extends ChangeNotifier {
  WikipediaPanelViewModel({
    required this._encyclopedia,
    required this._editor,
    required this._concepts,
    required this._courses,
  });

  final Encyclopedia _encyclopedia;
  final ConceptEditor _editor;
  final ConceptRepository _concepts;
  final CourseRepository _courses;

  WikiState _state = WikiState.idle;
  WikiSummary? _summary;
  List<RankedArticle> _choices = [];
  List<WikiArticleRef> _neighbours = [];
  WikiArticleRef? _busyNeighbour;

  WikiState get state => _state;
  WikiSummary? get summary => _summary;

  /// The articles offered in « Lequel correspond ? » (at most 5).
  List<RankedArticle> get choices => List.unmodifiable(_choices);

  /// « Ce n'est pas le bon article ? » makes sense only with another article to offer.
  bool get hasOtherChoices => _choices.any((c) => c.article.ref != _summary?.ref);

  /// « Notions voisines »: related articles that are not concepts yet, in the
  /// shown article's language.
  List<WikiArticleRef> get neighbours => List.unmodifiable(_neighbours);

  /// The neighbour being added (its chip shows a spinner).
  WikiArticleRef? get busyNeighbour => _busyNeighbour;

  void _set(WikiState state) {
    _state = state;
    notifyListeners();
  }

  /// Looks [concept] up in [course]'s context (see `article_ranking.dart`):
  /// the French Wikipédia, the English one only if French has nothing named
  /// like it. Then shows the article, or asks which one.
  Future<void> search(Concept concept, {Course? course}) async {
    _set(WikiState.loading);
    try {
      final context = ConceptContext(
        name: concept.name,
        courseName: course?.name,
        definition: concept.definition,
        otherConcepts: course == null ? const [] : await _otherConceptsOf(course, concept),
      );
      final candidates = [...await _encyclopedia.candidates(concept.name, courseName: course?.name)];
      if (needsEnglish(context, candidates)) {
        candidates.addAll(await _encyclopedia.candidates(concept.name, courseName: course?.name, language: 'en'));
      }
      switch (decideArticle(context, candidates)) {
        case SureArticle(:final best, :final others):
          _choices = [best, ...others];
          await _show(best.article.toSummary(), concept);
        case AskWhich(:final choices):
          _choices = choices;
          _set(WikiState.choose);
        case NoArticle():
          _choices = [];
          _set(WikiState.nothingFound);
      }
    } on EncyclopediaUnavailable catch (e) {
      _set(switch (e.kind) {
        Unavailability.offline => WikiState.offline,
        Unavailability.busy => WikiState.busy,
        Unavailability.server => WikiState.server,
      });
    }
  }

  /// The student picked [choice] in « Lequel correspond ? ».
  Future<void> choose(RankedArticle choice, Concept concept) async {
    _set(WikiState.loading);
    await _show(choice.article.toSummary(), concept);
  }

  /// « Aucun »: no article is right.
  void chooseNone() {
    _summary = null;
    _neighbours = [];
    _set(WikiState.declined);
  }

  /// « Ce n'est pas le bon article ? » / « Revoir les choix ».
  void showChoices() => _set(WikiState.choose);

  /// « Utiliser comme définition »: the summary's first sentences.
  Future<void> useAsDefinition(Concept concept) async {
    final summary = _summary;
    if (summary == null) return;
    await _editor.edit(concept.id, name: concept.name, definition: summary.shortDefinition());
  }

  /// « + »: the neighbour becomes a concept of [courseId], with the summary of
  /// exactly that article as definition. Returns the result to show, or null
  /// when Wikipédia could not be reached.
  Future<SaveResult?> addNeighbour(WikiArticleRef neighbour, {String? courseId}) async {
    _busyNeighbour = neighbour;
    notifyListeners();
    try {
      final summary = await _encyclopedia.summary(neighbour);
      final result = await _editor.add(
        name: neighbour.title,
        definition: summary?.shortDefinition() ?? '',
        courseId: courseId,
      );
      if (result is DuplicateName && courseId != null) {
        await _editor.linkToCourse(conceptId: result.existing.id, courseId: courseId);
      }
      _neighbours.remove(neighbour);
      return result;
    } on EncyclopediaUnavailable {
      return null;
    } finally {
      _busyNeighbour = null;
      notifyListeners();
    }
  }

  /// « Pas pour moi »: the neighbour is hidden.
  void dismiss(WikiArticleRef neighbour) {
    _neighbours.remove(neighbour);
    notifyListeners();
  }

  /// Shows [summary] with its neighbours. Without neighbours (Wikipédia
  /// stopped answering in between), the article is still shown.
  Future<void> _show(WikiSummary summary, Concept concept) async {
    _summary = summary;
    _neighbours = [];
    try {
      final related = await _encyclopedia.related(summary.ref);
      final existing = [for (final c in await _concepts.getAll()) c.name];
      final titles = newNeighbours(
        [for (final r in related) r.title],
        conceptName: concept.name,
        existingNames: [...existing, summary.title],
      );
      _neighbours = [for (final title in titles) WikiArticleRef(title, summary.language)];
    } on EncyclopediaUnavailable {
      // The article matters more than its neighbours.
    }
    _set(WikiState.found);
  }

  Future<List<String>> _otherConceptsOf(Course course, Concept concept) async {
    final ids = {
      for (final link in await _courses.getLinks())
        if (link.courseId == course.id && link.conceptId != concept.id) link.conceptId,
    };
    return [for (final c in await _concepts.getAll()) if (ids.contains(c.id)) c.name];
  }
}
