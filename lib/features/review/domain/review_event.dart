import '../../../core/domain/grade.dart';

/// One answer given by the student. Same fields as the `review_events` table.
/// All fields are final, and the table refuses any UPDATE (append-only trigger):
/// a review is a fact that happened.
class ReviewEvent {
  const ReviewEvent({
    required this.id,
    required this.reviewItemId,
    required this.grade,
    required this.reviewedAt,
  });

  final String id;
  final String reviewItemId;
  final Grade grade;
  final DateTime reviewedAt;
}
