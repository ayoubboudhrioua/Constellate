import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/reminders/domain/reminder_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

Future<(AppSettings, FakeReminders)> openSettings(WidgetTester tester, {bool allow = true}) async {
  final settings = await AppSettings.load(InMemorySettingsStore({'onboardingDone': 'true'}));
  final reminders = FakeReminders(allow: allow);
  await pumpApp(tester, location: Routes.settings, settings: settings, seed: seedDemo, overrides: [
    Provider<ReminderNotifier>.value(value: reminders),
  ]);
  return (settings, reminders);
}

void main() {
  testWidgets('off by default; the permission is not asked before', (tester) async {
    final (settings, reminders) = await openSettings(tester);
    expect(find.text('Rappel quotidien'), findsOneWidget);
    expect(settings.reminder.enabled, isFalse);
    expect(reminders.permissionRequests, 0);
    // Times and days wait until the reminder is on.
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '18:00')).onSelected, isNull);
  });

  testWidgets('switching on asks the permission, then says what the reminder will say',
      (tester) async {
    final (settings, reminders) = await openSettings(tester);
    await tester.tap(find.text('Rappel quotidien'));
    await tester.pumpAndSettle();

    expect(reminders.permissionRequests, 1);
    expect(settings.reminder.enabled, isTrue);
    // The demo's most urgent concept, today at 18:00.
    expect(find.text('« Table de routage : 2 min ? »'), findsOneWidget);
  });

  testWidgets('permission refused: it stays off and says how to allow it', (tester) async {
    final (settings, _) = await openSettings(tester, allow: false);
    await tester.tap(find.text('Rappel quotidien'));
    await tester.pumpAndSettle();
    expect(settings.reminder.enabled, isFalse);
    expect(
      find.text('Notifications refusées : autorise-les dans les réglages du téléphone.'),
      findsOneWidget,
    );
  });

  testWidgets('choose the time and the days', (tester) async {
    final (settings, _) = await openSettings(tester);
    await tester.tap(find.text('Rappel quotidien'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('07:30'));
    await tester.pumpAndSettle();
    expect((settings.reminder.hour, settings.reminder.minute), (7, 30));

    await tester.tap(find.bySemanticsLabel('Samedi'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Dimanche'));
    await tester.pumpAndSettle();
    expect(settings.reminder.weekdays, {1, 2, 3, 4, 5});
    expect(settings.reminder.encode(), 'on|07:30|1,2,3,4,5');
  });
}
