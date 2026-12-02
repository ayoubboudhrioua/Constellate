import 'package:uuid/uuid.dart';

import '../../../core/domain/grade.dart';

/// One answer given by the student. Same fields as the `review_events` table.
/// All fields are final: an event can never be changed after it is created.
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

/// Append-only history of review events: we only ever add, never update or delete.
/// (In the MVP this becomes the `review_events` table.)
class ReviewLog {
  ReviewLog({String Function()? newId}) : _newId = newId ?? const Uuid().v4;

  final String Function() _newId;
  final List<ReviewEvent> _events = [];

  /// Read-only view: calling `.add` or `.remove` on it throws.
  List<ReviewEvent> get events => List.unmodifiable(_events);

  ReviewEvent record({
    required String reviewItemId,
    required Grade grade,
    required DateTime reviewedAt,
  }) {
    final event = ReviewEvent(
      id: _newId(),
      reviewItemId: reviewItemId,
      grade: grade,
      reviewedAt: reviewedAt,
    );
    _events.add(event);
    return event;
  }

  /// The last [limit] grades of one item, oldest first. Used for fragility.
  List<Grade> recentGrades(String reviewItemId, {int limit = 5}) {
    final grades = [
      for (final event in _events)
        if (event.reviewItemId == reviewItemId) event.grade,
    ];
    return grades.length <= limit
        ? grades
        : grades.sublist(grades.length - limit);
  }
}
