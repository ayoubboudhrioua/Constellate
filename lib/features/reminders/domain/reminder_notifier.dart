import 'reminder_plan.dart';

/// Shows the reminders as phone notifications. The app uses Android's local
/// notifications (no server, no account); tests use a fake.
abstract interface class ReminderNotifier {
  /// Asks Android for the right to show notifications (Android 13+), only when
  /// the student switches the reminder on. True if allowed.
  Future<bool> requestPermission();

  /// Cancels every planned reminder, then plans [plan] instead.
  Future<void> replaceAll(List<PlannedReminder> plan);
}
