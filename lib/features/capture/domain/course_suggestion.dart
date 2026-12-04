/// Which course a document belongs to, guessed from the words it contains.
///
/// Pure Dart, deterministic: a course scores 2 points per word of its name
/// found in the text, and 1 point per concept of the course found in the text.
/// The best course wins only if it beats every other one: when two courses tie,
/// the app does not guess.
library;

/// What the app knows about a course: its name and the names of its concepts.
class CourseVocabulary {
  const CourseVocabulary({required this.id, required this.name, this.conceptNames = const []});

  final String id;
  final String name;
  final List<String> conceptNames;
}

/// The suggested course and why (shown to the student).
class CourseMatch {
  const CourseMatch({required this.courseId, required this.knownConcepts, required this.score});

  final String courseId;

  /// Concepts of that course already named in the document.
  final List<String> knownConcepts;
  final int score;
}

/// Words too common to tell two courses apart.
const _stopWords = {
  'cours', 'les', 'des', 'une', 'aux', 'and', 'the', 'pour', 'par', 'sur', 'dans', 'avec',
  'introduction', 'chapitre', 'partie', 'module', 'notes',
};

/// Returns the course [text] most likely belongs to, or null if none stands out.
CourseMatch? suggestCourse(String text, List<CourseVocabulary> courses) {
  final haystack = ' ${foldForMatching(text)} ';
  bool found(String phrase) {
    final needle = foldForMatching(phrase);
    return needle.isNotEmpty && haystack.contains(' $needle ');
  }

  final matches = <CourseMatch>[];
  for (final course in courses) {
    final nameWords = foldForMatching(course.name)
        .split(' ')
        .where((w) => w.length >= 3 && !_stopWords.contains(w))
        .toSet();
    final nameHits = nameWords.where(found).length;
    final known = [for (final name in course.conceptNames) if (found(name)) name];
    final score = nameHits * 2 + known.length;
    if (score > 0) matches.add(CourseMatch(courseId: course.id, knownConcepts: known, score: score));
  }
  if (matches.isEmpty) return null;
  matches.sort((a, b) => b.score.compareTo(a.score));
  if (matches.length > 1 && matches[0].score == matches[1].score) return null; // a tie: don't guess
  return matches.first;
}

/// Lowercase, without accents, punctuation turned into single spaces:
/// « Réseaux IP — Métrique » → « reseaux ip metrique ».
String foldForMatching(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_accents[char] ?? (RegExp(r'[a-z0-9]').hasMatch(char) ? char : ' '));
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'î': 'i', 'ï': 'i', 'í': 'i', 'ô': 'o', 'ö': 'o', 'ó': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ú': 'u', 'ÿ': 'y', 'ñ': 'n', 'œ': 'oe', 'æ': 'ae',
};
