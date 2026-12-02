import '../../../core/domain/grade.dart';
import 'priority.dart';
import 'schedule_state.dart';

/// Builds the honest French sentence shown under a concept in « Aujourd'hui ».
///
/// Shape: `when : why`, for example
///   « À revoir aujourd'hui : 2 rappels difficiles récemment »
///   « En retard de 3 jours : boîte 2 »
///   « Prochaine révision dans 7 jours »
/// Wording rule: we estimate, we never say « tu as oublié ».
String reviewReason({
  required ScheduleState state,
  required DateTime now,
  List<Grade> recentGrades = const [],
  int prerequisiteOutDegree = 0,
  bool flagged = false,
}) {
  if (state.dueAt.isAfter(now)) {
    final days = (state.dueAt.difference(now).inHours / 24).ceil();
    return days <= 1
        ? 'Prochaine révision demain'
        : 'Prochaine révision dans $days jours';
  }

  final overdueDays = now.difference(state.dueAt).inDays;
  final when = overdueDays >= 1
      ? 'En retard de $overdueDays ${_plural(overdueDays, 'jour', 'jours')}'
      : "À revoir aujourd'hui";

  // Pick the single most useful explanation, in this order.
  final difficult = Priority.difficultRecalls(recentGrades);
  final String why;
  if (flagged) {
    why = 'tu as demandé à le revoir';
  } else if (difficult >= 2) {
    why = '$difficult rappels difficiles récemment';
  } else if (state.isNew) {
    why = 'nouveau concept, première révision';
  } else if (prerequisiteOutDegree >= 1) {
    final concepts =
        _plural(prerequisiteOutDegree, 'autre concept', 'autres concepts');
    why = 'prérequis de $prerequisiteOutDegree $concepts';
  } else {
    why = 'boîte ${state.box}';
  }
  return '$when : $why';
}

String _plural(int n, String one, String many) => n == 1 ? one : many;
