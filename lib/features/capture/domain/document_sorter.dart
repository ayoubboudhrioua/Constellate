/// « Import intelligent »: several images or PDFs picked at once are sorted.
/// Course material becomes planets in the right course; personal photos (a
/// selfie, a landscape, a chat screenshot…) are left out and never copied into
/// the app.
///
/// Pure Dart and deterministic: it only looks at the text ML Kit read on the
/// phone. No AI, no network, so the verdict can be wrong: the student sees it
/// and can switch it before anything is saved.
library;

import 'concept_spotter.dart';
import 'course_suggestion.dart';

enum DocumentKind {
  /// Has notions to learn: imported by default.
  course,

  /// Little or no course text: left out by default.
  personal,
}

/// The verdict for one picked file.
class SortedDocument {
  const SortedDocument({required this.kind, required this.concepts, this.match, this.textWithoutConcepts = false});

  final DocumentKind kind;

  /// The concepts spotted in it (strong ones first, as on the OCR screen).
  final List<SpottedConcept> concepts;

  /// The course it seems to belong to, or null if none stands out.
  final CourseMatch? match;

  /// Text was read (at least [minCourseLetters] letters) but no concept was
  /// spotted: a page of prose, an exercise sheet. It stays « personal » (the
  /// rule above does not change), but the screen says why and offers to open
  /// it in the OCR screen, where the student picks the concepts.
  final bool textWithoutConcepts;

  List<SpottedConcept> get likelyConcepts => [
        for (final c in concepts)
          if (c.confidence == Confidence.strong) c,
      ];
}

/// Below this many letters, an image holds no course text (a photo of a
/// person, a landscape, a meme with two words).
const int minCourseLetters = 25;

/// Words that mark a chat or a social screenshot rather than course notes.
const _chatMarkers = {
  'salut', 'slt', 'coucou', 'bonjour', 'bonsoir', 'mdr', 'lol', 'ptdr', 'bisous', 'merci', 'stp', 'svp',
  'demain', 'ce soir', 'tkt', 'ok', 'oki', 'jpp', 'wsh', 'vu', 'en ligne', 'tapez un message', 'message',
  'like', 'abonnés', 'story',
};

/// Sorts one document from the lines read on each of its pages.
SortedDocument sortDocument(List<List<String>> pages, {List<CourseVocabulary> courses = const []}) {
  final text = [for (final page in pages) ...page].join('\n');
  final concepts = spotConcepts(pages, courseNames: [for (final c in courses) c.name]);
  final match = suggestCourse(text, courses);
  final likely = concepts.where((c) => c.confidence == Confidence.strong).length;

  final letters = countLetters(text);
  final chatWords = countChatWords(text);

  final isCourse = match != null || (likely >= 1 && letters >= minCourseLetters && chatWords < 2);
  return SortedDocument(
    kind: isCourse ? DocumentKind.course : DocumentKind.personal,
    concepts: concepts,
    match: match,
    textWithoutConcepts: concepts.isEmpty && letters >= minCourseLetters,
  );
}

/// How many letters [text] has (accented ones included).
int countLetters(String text) => RegExp(r'[A-Za-zÀ-ÿ]').allMatches(text).length;

/// How many different chat words (« slt », « tkt », « ce soir »…) [text] contains.
/// Used by [sortDocument], and by the gallery watcher's stricter rules.
int countChatWords(String text) {
  final folded = ' ${foldForMatching(text)} ';
  return _chatMarkers.where((w) => folded.contains(' $w ')).length;
}
