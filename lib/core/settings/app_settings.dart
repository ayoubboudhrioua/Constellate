import 'package:flutter/foundation.dart';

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
/// it is done) and MaterialApp listens to it (to apply « Réduire les animations »).
class AppSettings extends ChangeNotifier {
  AppSettings._(this._store, Map<String, String> values)
      : _onboardingDone = values[_onboardingKey] == 'true',
        _reduceMotion = values[_reduceMotionKey] == 'true';

  static const _onboardingKey = 'onboardingDone';
  static const _reduceMotionKey = 'reduceMotion';

  static Future<AppSettings> load(SettingsStore store) async =>
      AppSettings._(store, await store.readAll());

  final SettingsStore _store;
  bool _onboardingDone;
  bool _reduceMotion;

  /// False on first launch: the router then shows the onboarding.
  bool get onboardingDone => _onboardingDone;

  /// The in-app « Réduire les animations » switch (the OS setting is honoured too).
  bool get reduceMotion => _reduceMotion;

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
