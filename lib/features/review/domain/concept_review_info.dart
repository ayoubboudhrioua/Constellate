import '../../../core/domain/concept.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/domain/grade.dart';
import 'priority.dart';
import 'review_reason.dart';
import 'schedule_state.dart';

/// Everything the app knows about reviewing one concept, gathered from several
/// tables (concept, its review card, its schedule, its last grades, its courses,
/// its relations). Today, the Sky and the concept detail all read this.
///
/// Pure Dart: status, priority and reason are computed here, from an injected `now`.
class ConceptReviewInfo {
  const ConceptReviewInfo({
    required this.concept,
    required this.reviewItemId,
    required this.prompt,
    required this.answer,
    required this.schedule,
    this.flagged = false,
    this.recentGrades = const [],
    this.importance = 0.5,
    this.prerequisiteOutDegree = 0,
    this.courseIds = const [],
  });

  final Concept concept;
  final String reviewItemId;

  /// Front and back of the review card.
  final String prompt;
  final String answer;

  final ScheduleState schedule;

  /// « Revoir en priorité » was switched on.
  final bool flagged;

  /// The last 5 grades, oldest first.
  final List<Grade> recentGrades;

  /// Highest importance among the concept's courses (0.5 if it has no course).
  final double importance;

  /// How many concepts this one is a prerequisite of.
  final int prerequisiteOutDegree;

  final List<String> courseIds;

  bool isDueAt(DateTime now) => !schedule.dueAt.isAfter(now);

  /// One status per concept. Order matters: a never-reviewed concept is « Nouveau »
  /// even though it is due; a fragile one shows « Fragile » (more useful than
  /// « À revoir », and the reason string still says it is due).
  ConceptStatus statusAt(DateTime now) {
    if (schedule.isNew) return ConceptStatus.fresh;
    if (Priority.isFragile(recentGrades)) return ConceptStatus.fragile;
    if (isDueAt(now)) return ConceptStatus.due;
    if (schedule.box >= 4) return ConceptStatus.stable;
    return ConceptStatus.none;
  }

  PriorityScore priorityAt(DateTime now) => Priority.score(
        PriorityInput(
          dueAt: schedule.dueAt,
          importance: importance,
          recentGrades: recentGrades,
          prerequisiteOutDegree: prerequisiteOutDegree,
          flagged: flagged,
        ),
        now,
      );

  String reasonAt(DateTime now) => reviewReason(
        state: schedule,
        now: now,
        recentGrades: recentGrades,
        prerequisiteOutDegree: prerequisiteOutDegree,
        flagged: flagged,
      );
}
