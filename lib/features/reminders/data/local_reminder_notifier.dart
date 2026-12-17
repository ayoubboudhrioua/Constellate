import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder_notifier.dart';
import '../domain/reminder_plan.dart';

/// Android local notifications (`flutter_local_notifications`): planned on the
/// phone, shown by Android even when the app is closed, never sent anywhere.
///
/// Each reminder is planned at an exact instant (the local time converted to
/// UTC), so no time-zone name is needed. Android may show it a few minutes
/// late to save battery (inexact alarms need no special permission).
class LocalReminderNotifier implements ReminderNotifier {
  LocalReminderNotifier({this.onOpen});

  /// Called with the payload when the student taps a reminder while the app runs.
  final void Function(String payload)? onOpen;

  /// What a tapped reminder opens.
  static const String reviewPayload = 'review';

  static const _channel = AndroidNotificationDetails(
    'daily_reminder',
    'Rappel quotidien',
    channelDescription: 'Le rappel de révision choisi dans Réglages.',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= () async {
        tz_data.initializeTimeZones();
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@drawable/ic_stat_constellate'),
          ),
          onDidReceiveNotificationResponse: (response) => onOpen?.call(response.payload ?? reviewPayload),
        );
      }();

  /// True when the app was started by tapping a reminder (then it opens the review).
  Future<bool> launchedFromReminder() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    // Before Android 13 there is nothing to ask: notifications are allowed.
    return await android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> plan) async {
    await _init();
    await _plugin.cancelAll();
    for (final reminder in plan) {
      await _plugin.zonedSchedule(
        id: reminder.id,
        scheduledDate: tz.TZDateTime.from(reminder.at.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(android: _channel),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: reminder.title,
        body: reminder.body,
        payload: reviewPayload,
      );
    }
    // Debug builds only: a release build writes nothing to the system log.
    if (kDebugMode) debugPrint('Constellate: ${plan.length} rappel(s) planifié(s)');
  }
}
