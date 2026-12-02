import 'dart:async';

import '../../../core/domain/clock.dart';
import '../../../core/settings/reminder_settings.dart';
import '../../review/domain/concept_review_info.dart';
import 'reminder_notifier.dart';
import 'reminder_plan.dart';

/// Keeps the phone's planned reminders in step with the app: every time the
/// review state or the reminder settings change, the plan is made again, and
/// Android is told only if the plan really changed.
///
/// Started once in main.dart; lives as long as the app.
class ReminderScheduler {
  ReminderScheduler({
    required Stream<List<ConceptReviewInfo>> infos,
    required this._settings,
    required this._notifier,
    required this._now,
  }) {
    _subscription = infos.listen((value) {
      _infos = value;
      _replan();
    });
  }

  final ReminderNotifier _notifier;
  final Clock _now;
  late final StreamSubscription<List<ConceptReviewInfo>> _subscription;
  ReminderSettings _settings;
  List<ConceptReviewInfo>? _infos;
  List<PlannedReminder>? _applied;

  /// Each update waits for the previous one: Android never gets two plans at once.
  Future<void> _queue = Future.value();

  /// The last plan sent to Android (null before the first one).
  List<PlannedReminder>? get applied => _applied;

  /// Waits until every pending update has reached the notifier (for tests).
  Future<void> get idle => _queue;

  void updateSettings(ReminderSettings settings) {
    if (settings == _settings) return;
    _settings = settings;
    _replan();
  }

  void _replan() {
    final infos = _infos;
    if (infos == null) return; // the review state is not loaded yet
    _queue = _queue.then((_) async {
      final plan = planReminders(settings: _settings, infos: infos, now: _now());
      if (_applied != null && _sameAs(_applied!, plan)) return;
      try {
        await _notifier.replaceAll(plan);
        _applied = plan;
      } catch (_) {
        // A failure here must never break the app: the next change tries again.
      }
    });
  }

  static bool _sameAs(List<PlannedReminder> a, List<PlannedReminder> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> dispose() => _subscription.cancel();
}
