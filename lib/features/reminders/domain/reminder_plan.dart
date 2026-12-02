import '../../../core/settings/reminder_settings.dart';
import '../../review/domain/concept_review_info.dart';
import '../../review/domain/review_queue.dart';

/// One notification to show at [at] (local time).
class PlannedReminder {
  const PlannedReminder({required this.id, required this.at, required this.title, required this.body});

  /// Stable per day (yyyymmdd), so planning again replaces the same reminder.
  final int id;
  final DateTime at;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder && other.id == id && other.at == at && other.title == title && other.body == body;

  @override
  int get hashCode => Object.hash(id, at, title, body);

  @override
  String toString() => 'PlannedReminder($at, $body)';
}

/// How many days ahead reminders are planned. The plan is made again at every
/// launch and after every review, so this only matters if the app stays closed.
const int reminderHorizonDays = 14;

/// The reminders of the next [reminderHorizonDays] days, from the student's
/// [settings] and the review state [infos] as of [now].
///
/// Honest by design: a day when nothing will be due gets no reminder, and each
/// reminder names the concept that will be the most urgent at that moment, as
/// the review schedule stands now (« Table de routage : 2 min ? »).
List<PlannedReminder> planReminders({
  required ReminderSettings settings,
  required List<ConceptReviewInfo> infos,
  required DateTime now,
}) {
  if (!settings.enabled || settings.weekdays.isEmpty) return const [];
  final result = <PlannedReminder>[];
  for (var day = 0; day <= reminderHorizonDays; day++) {
    // Calendar arithmetic (not + 24 h), so daylight saving time never shifts the hour.
    final at = DateTime(now.year, now.month, now.day + day, settings.hour, settings.minute);
    if (!at.isAfter(now) || !settings.weekdays.contains(at.weekday)) continue;
    final due = dueQueue(infos, at, limit: maxCardsPerSession);
    if (due.isEmpty) continue;
    result.add(PlannedReminder(
      id: at.year * 10000 + at.month * 100 + at.day,
      at: at,
      title: due.length == 1 ? '1 planète à revoir' : '${due.length} planètes à revoir',
      body: '${due.first.concept.name} : ${estimatedMinutes(due.length)} min ?',
    ));
  }
  return result;
}

/// The line under « Rappel quotidien » in Réglages: what the next reminder
/// will say, or why there is none.
String reminderPreview(List<PlannedReminder> plan) =>
    plan.isEmpty ? 'Rien à revoir sur les prochains jours' : '« ${plan.first.body} »';
