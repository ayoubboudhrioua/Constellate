import '../../../core/domain/grade.dart';

/// Everything the priority score needs to know about one due item.
class PriorityInput {
  const PriorityInput({
    required this.dueAt,
    required this.importance,
    this.recentGrades = const [],
    this.prerequisiteOutDegree = 0,
    this.flagged = false,
  });

  final DateTime dueAt;

  /// Course importance of the concept, already between 0 and 1.
  final double importance;

  /// Last grades of the item, oldest first (only the last 5 are used).
  final List<Grade> recentGrades;

  /// How many other concepts this one is a prerequisite of.
  final int prerequisiteOutDegree;

  /// The student explicitly asked « revoir ce concept ».
  final bool flagged;
}

/// The 5 normalized factors (each 0–1) and the weighted total
/// P = 0.40*U + 0.25*I + 0.20*F + 0.10*C + 0.05*D.
class PriorityScore {
  const PriorityScore({
    required this.urgency,
    required this.importance,
    required this.fragility,
    required this.prerequisite,
    required this.flag,
  });

  final double urgency; // U
  final double importance; // I
  final double fragility; // F
  final double prerequisite; // C
  final double flag; // D

  double get total =>
      Priority.weightUrgency * urgency +
      Priority.weightImportance * importance +
      Priority.weightFragility * fragility +
      Priority.weightPrerequisite * prerequisite +
      Priority.weightFlag * flag;
}

abstract final class Priority {
  static const double weightUrgency = 0.40;
  static const double weightImportance = 0.25;
  static const double weightFragility = 0.20;
  static const double weightPrerequisite = 0.10;
  static const double weightFlag = 0.05;

  /// U reaches 1 when the item is this many days overdue (or more). Not overdue = 0.
  static const int urgencyFullAfterDays = 7;

  /// F looks at the last 5 grades: F = (again + hard among them) / 5.
  static const int fragilityWindow = 5;

  /// C reaches 1 when the concept is a prerequisite of this many concepts (or more).
  static const int prerequisiteFullAt = 3;

  static PriorityScore score(PriorityInput input, DateTime now) {
    final overdueDays =
        now.difference(input.dueAt).inMinutes / Duration.minutesPerDay;
    return PriorityScore(
      urgency: _unit(overdueDays / urgencyFullAfterDays),
      importance: _unit(input.importance),
      fragility: difficultRecalls(input.recentGrades) / fragilityWindow,
      prerequisite: _unit(input.prerequisiteOutDegree / prerequisiteFullAt),
      flag: input.flagged ? 1 : 0,
    );
  }

  /// Number of « À revoir » + « Difficile » answers among the last 5 grades.
  static int difficultRecalls(List<Grade> grades) {
    final window = grades.length <= fragilityWindow
        ? grades
        : grades.sublist(grades.length - fragilityWindow);
    return window.where(isDifficult).length;
  }

  /// « Fragile » status: at least 2 difficult recalls among the last 5.
  static bool isFragile(List<Grade> grades) => difficultRecalls(grades) >= 2;

  static double _unit(double value) => value.clamp(0.0, 1.0);
}
