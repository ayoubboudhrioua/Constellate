import 'package:flutter/foundation.dart';

import '../domain/grade.dart';
import '../domain/leitner_scheduler.dart';
import '../domain/review_log.dart';
import '../domain/review_reason.dart';
import '../domain/schedule_state.dart';

/// One line of the demo log: the event that was recorded and the state it produced.
class LogEntry {
  const LogEntry(this.event, this.stateAfter);
  final ReviewEvent event;
  final ScheduleState stateAfter;
}

/// ViewModel of the scheduler demo: one concept, a fake clock, the review log.
/// The screen only reads getters and calls [grade] / [advanceOneDay].
class SchedulerDemoViewModel extends ChangeNotifier {
  SchedulerDemoViewModel({DateTime? start})
      : startedAt = start ?? DateTime.now() {
    _now = startedAt;
    _state = scheduler.start(reviewItemId);
  }

  static const String reviewItemId = 'demo-ospf';

  final DateTime startedAt;
  late DateTime _now;

  // The scheduler reads our fake clock: « +1 jour » just moves _now.
  late final LeitnerScheduler scheduler = LeitnerScheduler(now: () => _now);
  final ReviewLog _log = ReviewLog();
  final List<LogEntry> _entries = [];
  late ScheduleState _state;

  DateTime get now => _now;
  ScheduleState get state => _state;
  bool get isDue => scheduler.isDue(_state);

  /// Newest first, for the on-screen journal.
  List<LogEntry> get entries => _entries.reversed.toList();

  String get reason => reviewReason(
        state: _state,
        now: _now,
        recentGrades: _log.recentGrades(reviewItemId),
      );

  int nextIntervalDays(Grade grade) =>
      scheduler.nextIntervalDays(_state.box, grade);

  /// Day number relative to the start of the demo (J+0, J+1...).
  int dayOf(DateTime date) => date.difference(startedAt).inDays;

  void grade(Grade grade) {
    final event = _log.record(
      reviewItemId: reviewItemId,
      grade: grade,
      reviewedAt: _now,
    );
    _state = scheduler.apply(_state, grade);
    _entries.add(LogEntry(event, _state));
    notifyListeners();
  }

  void advanceOneDay() {
    _now = _now.add(const Duration(days: 1));
    notifyListeners();
  }
}
