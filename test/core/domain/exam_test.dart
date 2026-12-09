import 'package:constellate/core/domain/course.dart';
import 'package:constellate/core/domain/exam.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 12, 2, 10); // Wednesday 2 December, 10:00

Course course({DateTime? exam, bool archived = false}) => Course(
      id: 'c1',
      name: 'Réseaux IP',
      colorIndex: 0,
      createdAt: DateTime(2026, 9, 1),
      archived: archived,
      examDate: exam,
    );

void main() {
  group('days until the exam (calendar days, not hours)', () {
    test('today, tomorrow, in 5 days, yesterday', () {
      expect(daysUntilExam(DateTime(2026, 12, 2), now), 0);
      expect(daysUntilExam(DateTime(2026, 12, 3), now), 1);
      expect(daysUntilExam(DateTime(2026, 12, 7), now), 5);
      expect(daysUntilExam(DateTime(2026, 12, 1), now), -1);
    });

    test('late in the evening the exam is still « tomorrow », not « today »', () {
      expect(daysUntilExam(DateTime(2026, 12, 3), DateTime(2026, 12, 2, 23, 59)), 1);
    });

    test('a change of summer time in between does not shift the count', () {
      // Europe goes to summer time on the night of 28 → 29 March 2026 (a 23-hour day).
      expect(daysUntilExam(DateTime(2026, 3, 30), DateTime(2026, 3, 28, 12)), 2);
      expect(daysUntilExam(DateTime(2026, 10, 26), DateTime(2026, 10, 24, 12)), 2);
    });
  });

  group('wording', () {
    test('« J-n », and « aujourd\'hui » on the day itself', () {
      expect(examCountdown(5), 'J-5');
      expect(examCountdown(1), 'J-1');
      expect(examCountdown(0), 'aujourd\'hui');
      expect(examChipLabel('Réseaux IP', 5), 'Examen Réseaux IP · J-5');
      expect(examChipLabel('Réseaux IP', 0), 'Examen Réseaux IP · aujourd\'hui');
    });

    test('spoken for screen readers', () {
      expect(examCountdownSpoken(0), 'aujourd\'hui');
      expect(examCountdownSpoken(1), 'demain');
      expect(examCountdownSpoken(5), 'dans 5 jours');
    });
  });

  group('when the exam shows', () {
    test('no exam: nothing', () {
      expect(daysUntilCourseExam(course(), now), isNull);
      expect(isExamSoon(course(), now), isFalse);
    });

    test('the Liste chip: from 14 days before to the day itself', () {
      expect(isExamSoon(course(exam: DateTime(2026, 12, 16)), now), isTrue); // J-14
      expect(isExamSoon(course(exam: DateTime(2026, 12, 17)), now), isFalse); // J-15
      expect(isExamSoon(course(exam: DateTime(2026, 12, 2)), now), isTrue); // today
    });

    test('a past date: the exam is gone by itself (no chip, no mode)', () {
      final past = course(exam: DateTime(2026, 12, 1));
      expect(daysUntilCourseExam(past, now), isNull);
      expect(isExamSoon(past, now), isFalse);
    });

    test('far ahead: on the course page (days known) but no chip yet', () {
      final far = course(exam: DateTime(2027, 1, 20));
      expect(daysUntilCourseExam(far, now), 49);
      expect(isExamSoon(far, now), isFalse);
    });
  });

  test('copyWith keeps the exam date', () {
    final renamed = course(exam: DateTime(2026, 12, 7)).copyWith(name: 'Réseaux');
    expect(renamed.examDate, DateTime(2026, 12, 7));
  });
}
