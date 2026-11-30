/// Where one review item currently is in the Leitner system.
/// Same fields as the `schedule_state` table of the MVP. Immutable: the scheduler returns a new one.
class ScheduleState {
  const ScheduleState({
    required this.reviewItemId,
    required this.box,
    required this.dueAt,
    required this.lapses,
    required this.algoVersion,
    this.lastReviewedAt,
  }) : assert(box >= 1 && box <= 5, 'box must be between 1 and 5');

  final String reviewItemId;

  /// Leitner box, 1 (new / fragile) to 5 (stable).
  final int box;

  /// When the item should be reviewed next. It is due when `dueAt <= now`.
  final DateTime dueAt;

  /// Null while the item has never been reviewed.
  final DateTime? lastReviewedAt;

  /// How many times the student answered « À revoir » (again).
  final int lapses;

  /// Which algorithm produced this state ("leitner-v1"), so we can migrate later.
  final String algoVersion;

  bool get isNew => lastReviewedAt == null;

  @override
  String toString() =>
      'ScheduleState($reviewItemId, box $box, due $dueAt, lapses $lapses)';
}
