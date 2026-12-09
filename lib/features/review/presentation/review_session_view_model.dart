import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/exam.dart';
import '../../../core/domain/grade.dart';
import '../../capture/domain/source_repository.dart';
import '../../concept_detail/domain/relation_repository.dart';
import '../../library/domain/course_repository.dart';
import '../domain/card_format.dart';
import '../domain/concept_review_info.dart';
import '../domain/exam_queue.dart';
import '../domain/leitner_scheduler.dart';
import '../domain/review_queue.dart';
import '../domain/review_repository.dart';

/// question → answer → orbit (« Retour en orbite ») → next question… → done.
enum SessionPhase { loading, empty, question, answer, orbit, error }

/// One card of the session: the concept, how the card asks about it, and a
/// source excerpt for the back.
class SessionCard {
  const SessionCard({
    required this.info,
    this.excerpt,
    this.question = const CardQuestion(format: CardFormat.definition),
  });

  final ConceptReviewInfo info;
  final String? excerpt;

  /// « Définition », « Texte à trous », « Comparaison » or « Relation »
  /// (`card_format.dart`). The grade still goes to the concept's one review item.
  final CardQuestion question;
}

/// What one answer changed (« Boîte 1 → 2 · prochaine visite dans 1 jour »).
class SessionOutcome {
  const SessionOutcome({
    required this.conceptName,
    required this.grade,
    required this.fromBox,
    required this.toBox,
    required this.nextInDays,
  });

  final String conceptName;
  final Grade grade;
  final int fromBox;
  final int toBox;
  final int nextInDays;
}

/// ViewModel of a review session.
///
/// The cards are chosen once at the start (a snapshot): the due concepts in
/// priority order (at most 10), only those of [courseId] (« Réviser Réseaux »),
/// or only [conceptId] (« Réviser maintenant », long press on a planet). Each
/// grade is saved immediately (one transaction), so leaving mid-session loses
/// nothing.
///
/// With [exam] and [courseId] (« Révision d'examen »): every concept of the
/// course, due or not, in the exam order (`exam_queue.dart`), at most 20. Only
/// while the course's exam is today or ahead; otherwise it is the course's
/// usual session. The answers are recorded exactly as in any session.
class ReviewSessionViewModel extends ChangeNotifier {
  ReviewSessionViewModel({
    this.conceptId,
    this.courseId,
    this.exam = false,
    required ReviewRepository reviews,
    required CourseRepository courses,
    required SourceRepository sources,
    required RelationRepository relations,
    required Clock now,
  })  : _reviewRepo = reviews,
        _courseRepo = courses,
        _sourceRepo = sources,
        _relationRepo = relations,
        _clock = now {
    _load();
  }

  final String? conceptId;
  final String? courseId;
  final bool exam;
  final ReviewRepository _reviewRepo;
  final CourseRepository _courseRepo;
  final SourceRepository _sourceRepo;
  final RelationRepository _relationRepo;
  final Clock _clock;

  SessionPhase _phase = SessionPhase.loading;
  List<SessionCard> _cards = const [];
  int _index = 0;
  bool _saving = false;
  final List<SessionOutcome> _outcomes = [];

  SessionPhase get phase => _phase;
  List<SessionCard> get cards => _cards;
  int get index => _index;
  SessionCard get current => _cards[_index];
  bool get saving => _saving;
  List<SessionOutcome> get outcomes => List.unmodifiable(_outcomes);

  /// « Révision d'examen · Réseaux IP · J-5 » during an exam review, else null.
  String? get examTitle => _examTitle;
  String? _examTitle;
  SessionOutcome? get lastOutcome => _outcomes.isEmpty ? null : _outcomes.last;

  /// The card after the current one, for « Suivante : … ».
  SessionCard? get nextCard => _index + 1 < _cards.length ? _cards[_index + 1] : null;
  bool get isLastCard => nextCard == null;

  Future<void> _load() async {
    try {
      final infos = await _reviewRepo.getReviewInfos();
      final List<ConceptReviewInfo> chosen;
      if (conceptId != null) {
        chosen = infos.where((i) => i.concept.id == conceptId).toList();
      } else if (await _examTitleIfAhead() case final title?) {
        _examTitle = title;
        chosen = examQueue([for (final i in infos) if (i.courseIds.contains(courseId)) i]);
      } else {
        final pool = courseId == null
            ? infos
            : infos.where((i) => i.courseIds.contains(courseId)).toList();
        chosen = dueQueue(pool, _clock(), limit: maxCardsPerSession);
      }
      // Every concept, for the other side of a comparison or a prerequisite.
      final relations = await _relationRepo.getAll();
      final byId = {
        for (final i in infos) i.concept.id: CardConcept(id: i.concept.id, name: i.concept.name, definition: i.answer),
      };
      _cards = [
        for (final info in chosen)
          SessionCard(
            info: info,
            excerpt: await _excerptFor(info),
            question: questionFor(
              concept: byId[info.concept.id]!,
              pastAnswers: await _reviewRepo.countAnswers(info.concept.id),
              relations: relations,
              concepts: byId,
            ),
          ),
      ];
      _phase = _cards.isEmpty ? SessionPhase.empty : SessionPhase.question;
    } catch (_) {
      _phase = SessionPhase.error;
    }
    notifyListeners();
  }

  /// The exam review's title, if one was asked for and the course's exam is
  /// today or ahead (past the date, the mode is gone).
  Future<String?> _examTitleIfAhead() async {
    final id = courseId;
    if (!exam || id == null) return null;
    final course = await _courseRepo.getById(id);
    if (course == null) return null;
    final days = daysUntilCourseExam(course, _clock());
    if (days == null) return null;
    return 'Révision d\'examen · ${course.name} · ${examCountdown(days)}';
  }

  /// A source passage that adds something to the definition (or nothing).
  Future<String?> _excerptFor(ConceptReviewInfo info) async {
    final evidence = await _sourceRepo.getEvidence(info.concept.id);
    for (final e in evidence) {
      if (e.excerpt.trim() != info.answer.trim()) return e.excerpt;
    }
    return null;
  }

  /// Days until the next review if [grade] is chosen for the current card
  /// (shown under each grade pill).
  int nextIntervalDays(Grade grade) =>
      LeitnerScheduler(now: _clock).nextIntervalDays(current.info.schedule.box, grade);

  /// « Voir la réponse » (or a tap on the card).
  void reveal() {
    if (_phase != SessionPhase.question) return;
    _phase = SessionPhase.answer;
    notifyListeners();
  }

  /// Saves the grade (event + new schedule, one transaction), then shows
  /// « Retour en orbite » for this card.
  Future<void> grade(Grade grade) async {
    if (_phase != SessionPhase.answer || _saving) return;
    _saving = true;
    notifyListeners();

    final card = current;
    final now = _clock();
    final next = await _reviewRepo.recordGrade(
      reviewItemId: card.info.reviewItemId,
      grade: grade,
      at: now,
    );
    _outcomes.add(SessionOutcome(
      conceptName: card.info.concept.name,
      grade: grade,
      fromBox: card.info.schedule.box,
      toBox: next.box,
      nextInDays: next.dueAt.difference(now).inDays,
    ));
    _saving = false;
    _phase = SessionPhase.orbit;
    notifyListeners();
  }

  /// « Suivante : … »
  void next() {
    if (_phase != SessionPhase.orbit || isLastCard) return;
    _index++;
    _phase = SessionPhase.question;
    notifyListeners();
  }
}
