import 'package:constellate/features/reminders/data/local_reminder_notifier.dart';
import 'package:constellate/features/reminders/domain/reminder_plan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// The real Android notifications: reminders are planned in Android's alarm
// system and read back, then cancelled.
//
//   flutter test integration_test/reminders_test.dart -d <device>

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('planned reminders reach Android, and switching off cancels them', (tester) async {
    final notifier = LocalReminderNotifier();
    final soon = DateTime.now().add(const Duration(hours: 1));
    await notifier.replaceAll([
      PlannedReminder(id: 1, at: soon, title: '1 planète à revoir', body: 'OSPF : 1 min ?'),
      PlannedReminder(
        id: 2,
        at: soon.add(const Duration(days: 1)),
        title: '2 planètes à revoir',
        body: 'RIP : 1 min ?',
      ),
    ]);

    final plugin = FlutterLocalNotificationsPlugin();
    final pending = await plugin.pendingNotificationRequests();
    expect(pending.map((p) => p.id).toSet(), {1, 2});
    expect(pending.firstWhere((p) => p.id == 1).body, 'OSPF : 1 min ?');

    await notifier.replaceAll(const []);
    expect(await plugin.pendingNotificationRequests(), isEmpty);
  });
}
