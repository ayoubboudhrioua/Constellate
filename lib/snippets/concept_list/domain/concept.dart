/// A concept: one idea, independent of courses and sources (CLAUDE.md data model).
/// Immutable: editing creates a new Concept with [copyWith].
class Concept {
  const Concept({
    required this.id,
    required this.name,
    required this.definition,
    required this.createdAt,
  });

  /// UUID v4.
  final String id;

  /// As the student typed it (trimmed), e.g. « OSPF ».
  final String name;
  final String definition;
  final DateTime createdAt;

  /// The name used to detect duplicates: « OSPF », « ospf » and «  Ospf » are the same concept.
  String get normalizedName => normalizeConceptName(name);

  Concept copyWith({String? name, String? definition}) => Concept(
        id: id,
        name: name ?? this.name,
        definition: definition ?? this.definition,
        createdAt: createdAt,
      );
}

/// Trimmed + lowercase, as in the CLAUDE.md data model.
String normalizeConceptName(String name) => name.trim().toLowerCase();
