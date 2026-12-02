/// Where a concept came from.
enum SourceType {
  /// Typed or pasted by the student.
  manual,

  /// A photo of the board or of notes (the original image is kept on the phone).
  photo,

  /// A PDF imported from the phone (a copy is kept on the phone).
  pdf,
}

/// A piece of course material: a photo or a typed note. Stored in `sources`.
class Source {
  const Source({
    required this.id,
    required this.type,
    required this.createdAt,
    this.localPath,
    this.rawText,
  });

  final String id;
  final SourceType type;
  final DateTime createdAt;

  /// The photo file inside the app's storage (photo sources only).
  final String? localPath;

  /// All the text recognized or typed.
  final String? rawText;
}

/// "This concept comes from this source, here is the passage". Stored in `evidence_links`.
class Evidence {
  const Evidence({
    required this.id,
    required this.conceptId,
    required this.source,
    required this.excerpt,
  });

  final String id;
  final String conceptId;
  final Source source;
  final String excerpt;
}
