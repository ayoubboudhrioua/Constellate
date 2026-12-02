/// Réglages → Rappels: the daily reminder, as the student set it.
///
/// Pure value (no Flutter): saved as text by AppSettings, read by the reminder
/// planner.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.hour = 18,
    this.minute = 0,
    this.weekdays = const {1, 2, 3, 4, 5, 6, 7},
  });

  /// The 4 times offered in Réglages (mockup: 07:30 · 12:30 · 18:00 · 21:00).
  static const List<(int, int)> times = [(7, 30), (12, 30), (18, 0), (21, 0)];

  final bool enabled;
  final int hour;
  final int minute;

  /// Days with a reminder, as [DateTime.weekday]: 1 = lundi … 7 = dimanche.
  final Set<int> weekdays;

  /// « 18:00 ».
  String get timeLabel => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  ReminderSettings copyWith({bool? enabled, int? hour, int? minute, Set<int>? weekdays}) =>
      ReminderSettings(
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        weekdays: weekdays ?? this.weekdays,
      );

  /// Saved as « on|18:00|1,2,3,4,5 ».
  String encode() => '${enabled ? 'on' : 'off'}|$timeLabel|${(weekdays.toList()..sort()).join(',')}';

  /// The default settings when [text] is missing or damaged.
  static ReminderSettings decode(String? text) {
    final parts = text?.split('|');
    if (parts == null || parts.length != 3) return const ReminderSettings();
    final time = parts[1].split(':');
    final hour = int.tryParse(time.first);
    final minute = time.length == 2 ? int.tryParse(time[1]) : null;
    if (hour == null || minute == null || hour > 23 || minute > 59) return const ReminderSettings();
    return ReminderSettings(
      enabled: parts[0] == 'on',
      hour: hour,
      minute: minute,
      weekdays: {
        for (final d in parts[2].split(','))
          if (int.tryParse(d) case final day? when day >= 1 && day <= 7) day,
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.enabled == enabled &&
      other.hour == hour &&
      other.minute == minute &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays);

  @override
  int get hashCode => Object.hash(enabled, hour, minute, Object.hashAllUnordered(weekdays));
}
