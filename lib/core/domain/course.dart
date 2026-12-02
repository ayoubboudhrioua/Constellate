/// A course: a star in the sky. Concepts are linked to courses, not owned by them.
class Course {
  const Course({
    required this.id,
    required this.name,
    required this.colorIndex,
    required this.createdAt,
    this.archived = false,
  });

  /// UUID v4.
  final String id;
  final String name;

  /// Index into the 6 clay colors, used for the course's small star and chips.
  final int colorIndex;
  final DateTime createdAt;

  /// Archived courses are hidden from the Sky and from course pickers.
  final bool archived;

  Course copyWith({String? name, bool? archived}) => Course(
        id: id,
        name: name ?? this.name,
        colorIndex: colorIndex,
        createdAt: createdAt,
        archived: archived ?? this.archived,
      );
}

/// A course with the number of concepts linked to it (for the library list).
class CourseSummary {
  const CourseSummary({required this.course, required this.conceptCount});

  final Course course;
  final int conceptCount;
}

/// "This concept belongs to this course", with how important it is there (0–1).
/// One concept can be linked to several courses. Stored in `course_concepts`.
class CourseLink {
  const CourseLink({
    required this.courseId,
    required this.conceptId,
    this.importance = defaultImportance,
  });

  static const double defaultImportance = 0.5;

  final String courseId;
  final String conceptId;
  final double importance;
}
