import 'package:flutter/foundation.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/grade.dart';
import '../../capture/domain/source_repository.dart';
import '../domain/concept_review_info.dart';
import '../domain/leitner_scheduler.dart';
import '../domain/review_queue.dart';
import '../domain/review_repository.dart';

enum SessionPhase { loading, empty, question, answer, done, error }

/// One card of the session: the concept, and a source excerpt for the back.
class SessionCard {
  const SessionCard({required this.info, this.excerpt});

  final ConceptReviewInfo info;
  final String? excerpt;
}

/// What one answer changed, for the end-of-session summary.
class SessionOutcome {
  const SessionOutcome({
    required this.conceptName,
    required this.grade,
    required this.fromBox,
    required this.toBox,
  });

  final String conceptName;
  final Grade grade;
  final int fromBox;
  final int toBox;
}

/// ViewModel of a review session.
///
/// The cards are chosen once at the start (a snapshot): the due concepts in
/// priority order (at most 10), or only [conceptId] for « Réviser maintenant ».
/// Each grade is saved immediately (one transaction), so leaving mid-session
/// loses nothing.
class ReviewSessionViewModel extends ChangeNotifier {
  ReviewSessionViewModel({
    this.conceptId,
    required ReviewRepository reviews,
    required SourceRepository sources,
    required Clock now,
  })  : _reviewRepo = reviews,
        _sourceRepo = sources,
        _clock = now {
    _load();
  }

  final String? conceptId;
  final ReviewRepository _reviewRepo;
  final SourceRepository _sourceRepo;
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

  int get movedUp => _outcomes.where((o) => o.toBox > o.fromBox).length;
  int get movedDown => _outcomes.where((o) => o.toBox < o.fromBox).length;

  Future<void> _load() async {
    try {
      final infos = await _reviewRepo.getReviewInfos();
      final chosen = conceptId != null
          ? infos.where((i) => i.concept.id == conceptId).toList()
          : dueQueue(infos, _clock(), limit: maxCardsPerSession);
      _cards = [
        for (final info in chosen)
          SessionCard(info: info, excerpt: await _excerptFor(info)),
      ];
      _phase = _cards.isEmpty ? SessionPhase.empty : SessionPhase.question;
    } catch (_) {
      _phase = SessionPhase.error;
    }
    notifyListeners();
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
  /// (shown under each grade button).
  int nextIntervalDays(Grade grade) =>
      LeitnerScheduler(now: _clock).nextIntervalDays(current.info.schedule.box, grade);

  /// « Afficher la réponse ».
  void reveal() {
    if (_phase != SessionPhase.question) return;
    _phase = SessionPhase.answer;
    notifyListeners();
  }

  /// Saves the grade (event + new schedule, one transaction), then moves on.
  Future<void> grade(Grade grade) async {
    if (_phase != SessionPhase.answer || _saving) return;
    _saving = true;
    notifyListeners();

    final card = current;
    final next = await _reviewRepo.recordGrade(
      reviewItemId: card.info.reviewItemId,
      grade: grade,
      at: _clock(),
    );
    _outcomes.add(SessionOutcome(
      conceptName: card.info.concept.name,
      grade: grade,
      fromBox: card.info.schedule.box,
      toBox: next.box,
    ));

    _saving = false;
    if (_index + 1 < _cards.length) {
      _index++;
      _phase = SessionPhase.question;
    } else {
      _phase = SessionPhase.done;
    }
    notifyListeners();
  }
}
