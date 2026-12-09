import '../../../core/domain/grade.dart';
import 'concept_review_info.dart';
import 'review_event.dart';
import 'schedule_state.dart';

/// Review cards, the append-only review history and the Leitner schedule
/// (`review_items`, `review_events`, `schedule_state`).
abstract interface class ReviewRepository {
  /// One entry per concept, re-emitted whenever a concept, a course link, a
  /// relation, a schedule or a review changes.
  Stream<List<ConceptReviewInfo>> watchReviewInfos();

  Future<List<ConceptReviewInfo>> getReviewInfos();

  /// Saves one answer in a single transaction: appends the review event and
  /// moves the schedule (box, due date, lapses) with the Leitner scheduler.
  /// Also clears « Revoir en priorité ». Returns the new schedule.
  Future<ScheduleState> recordGrade({
    required String reviewItemId,
    required Grade grade,
    required DateTime at,
  });

  /// The review history of one concept, oldest first.
  Stream<List<ReviewEvent>> watchHistory(String conceptId);

  /// How many answers [conceptId] has had (it picks the card's question format).
  Future<int> countAnswers(String conceptId);

  /// When every review happened (for the « RÉVISÉS 7J » and « SÉRIE » stats).
  Stream<List<DateTime>> watchReviewDates();

  /// « Revoir en priorité » (factor D of the priority score).
  Future<void> setFlagged(String conceptId, bool flagged);
}
