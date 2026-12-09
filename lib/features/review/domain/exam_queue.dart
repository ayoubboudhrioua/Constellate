import 'concept_review_info.dart';
import 'priority.dart';

/// « Révision d'examen »: at most this many cards (about 20 minutes).
const int maxExamCards = 20;

/// The cards of an exam review, from every concept of one course (due or not).
///
/// The rule, in one sentence: never-reviewed concepts first, then the fragile
/// ones (≥ 2 « Oublié » / « Hésitant » in the last 5 answers), then the others
/// from the lowest box up; ties by name; at most [limit].
///
/// It only orders the session: each answer is recorded like any other, and the
/// scheduler and the priority formula do not know the exam exists.
List<ConceptReviewInfo> examQueue(List<ConceptReviewInfo> courseConcepts, {int limit = maxExamCards}) {
  int group(ConceptReviewInfo info) {
    if (info.schedule.isNew) return 0;
    if (Priority.isFragile(info.recentGrades)) return 1;
    return 2;
  }

  final ordered = [...courseConcepts]..sort((a, b) {
      final byGroup = group(a).compareTo(group(b));
      if (byGroup != 0) return byGroup;
      final byBox = a.schedule.box.compareTo(b.schedule.box);
      if (byBox != 0) return byBox;
      return a.concept.name.toLowerCase().compareTo(b.concept.name.toLowerCase());
    });
  return ordered.take(limit).toList();
}
