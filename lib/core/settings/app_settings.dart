import 'package:flutter/foundation.dart';

import '../theme/palette.dart';
import 'reminder_settings.dart';

/// Where settings are saved. The app uses the Drift `app_settings` table;
/// tests use [InMemorySettingsStore].
abstract interface class SettingsStore {
  Future<Map<String, String>> readAll();
  Future<void> write(String key, String value);
}

class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([Map<String, String>? initial]) : _values = {...?initial};

  final Map<String, String> _values;

  @override
  Future<Map<String, String>> readAll() async => Map.of(_values);

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

/// App-wide settings, read once at startup and kept in memory.
///
/// It is a ChangeNotifier: the router listens to it (to leave the onboarding once
/// it is done) and MaterialApp listens to it (theme, « Réduire les animations »).
class AppSettings extends ChangeNotifier {
  AppSettings._(this._store, Map<String, String> values)
      : _onboardingDone = values[_onboardingKey] == 'true',
        _reduceMotion = values[_reduceMotionKey] == 'true',
        _appearance = values[_appearanceKey] == Appearance.galaxie.name
            ? Appearance.galaxie
            : Appearance.plan,
        _reminder = ReminderSettings.decode(values[_reminderKey]);

  static const _onboardingKey = 'onboardingDone';
  static const _reduceMotionKey = 'reduceMotion';
  static const _appearanceKey = 'appearance';
  static const _reminderKey = 'reminder';

  static Future<AppSettings> load(SettingsStore store) async =>
      AppSettings._(store, await store.readAll());

  final SettingsStore _store;
  bool _onboardingDone;
  bool _reduceMotion;
  Appearance _appearance;
  ReminderSettings _reminder;

  /// False on first launch: the router then shows the onboarding.
  bool get onboardingDone => _onboardingDone;

  /// The in-app « Réduire les animations » switch (the OS setting is honoured too).
  bool get reduceMotion => _reduceMotion;

  /// Réglages → Apparence: « Plan » (blue, the default) or « Galaxie » (dark).
  Appearance get appearance => _appearance;

  /// Réglages → Rappels.
  ReminderSettings get reminder => _reminder;

  Future<void> setReminder(ReminderSettings value) async {
    _reminder = value;
    notifyListeners();
    await _store.write(_reminderKey, value.encode());
  }

  Future<void> setAppearance(Appearance value) async {
    _appearance = value;
    notifyListeners();
    await _store.write(_appearanceKey, value.name);
  }

  Future<void> setOnboardingDone(bool value) async {
    _onboardingDone = value;
    notifyListeners();
    await _store.write(_onboardingKey, '$value');
  }

  Future<void> setReduceMotion(bool value) async {
    _reduceMotion = value;
    notifyListeners();
    await _store.write(_reduceMotionKey, '$value');
  }
}
