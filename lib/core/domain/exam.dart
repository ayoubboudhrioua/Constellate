import 'course.dart';

/// « Mode examen »: when a course's exam is, counted in calendar days.
///
/// Pure Dart, shared by the course page (« Préparer un examen »), the Liste
/// (the countdown chip) and the review (« Révision d'examen »). Nothing is ever
/// cleaned up: once the day is past, these rules simply stop showing the exam.

/// The Liste shows the countdown from this many days before the exam.
const int examSoonDays = 14;

/// Whole calendar days from [now]'s day to [examDay]: 0 = today, 1 = tomorrow,
/// negative = past. Counted on dates, not hours, so a change to or from
/// summer time (a 23 or 25 hour day) does not shift it.
int daysUntilExam(DateTime examDay, DateTime now) {
  final exam = DateTime.utc(examDay.year, examDay.month, examDay.day);
  final today = DateTime.utc(now.year, now.month, now.day);
  return exam.difference(today).inDays;
}

/// Days until [course]'s exam if it is today or later; null if it has none or
/// it is past.
int? daysUntilCourseExam(Course course, DateTime now) {
  final day = course.examDate;
  if (day == null) return null;
  final days = daysUntilExam(day, now);
  return days < 0 ? null : days;
}

/// True when the exam is today or within [examSoonDays] days: the Liste chip.
bool isExamSoon(Course course, DateTime now) {
  final days = daysUntilCourseExam(course, now);
  return days != null && days <= examSoonDays;
}

/// « J-5 », « J-1 », and « aujourd'hui » on the day itself (« J-0 » reads oddly).
String examCountdown(int days) => days == 0 ? 'aujourd\'hui' : 'J-$days';

/// The Liste chip: « Examen Réseaux IP · J-5 ».
String examChipLabel(String courseName, int days) => 'Examen $courseName · ${examCountdown(days)}';

/// For screen readers: « dans 5 jours », « demain », « aujourd'hui ».
String examCountdownSpoken(int days) => switch (days) {
      0 => 'aujourd\'hui',
      1 => 'demain',
      _ => 'dans $days jours',
    };
