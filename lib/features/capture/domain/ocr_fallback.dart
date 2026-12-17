/// What the OCR screen offers when ML Kit read text but the spotter kept no
/// concept (a paragraph of prose, an exercise sheet, an English page).
///
/// The spotter (`concept_spotter.dart`) stays strict on purpose: « Photos de
/// cours automatiques » relies on "no notion spotted → ignore the photo". This
/// fallback is only used by the OCR screen, where the student chooses: nothing
/// here is selected for them.
///
/// Pure Dart, deterministic, no AI: three rules a student can check.
library;

import 'course_suggestion.dart';

/// At most this many read lines are shown under « Texte lu ».
const int maxLinesShown = 40;

/// True if at least one line, on any page, has 2 letters or more. Otherwise
/// the reading really found nothing (« Aucun texte reconnu »).
bool hasReadableText(List<List<String>> pages) => pages.any((page) => page.any((line) => _letters(line) >= 2));

/// Names worth suggesting, found inside the sentences, in this order:
/// 1. the student's own concepts ([knownNames]) named in the text, as whole
///    words (accents and case ignored);
/// 2. acronyms, in reading order: a word of 2 to 8 letters or digits that
///    starts with a capital, has at least 2 capitals and more capitals than
///    small letters (OSPF, TCP, IPv6; not « Dans », not « McDonald »).
/// No name is given twice.
List<String> suggestionsInText(List<List<String>> pages, {Iterable<String> knownNames = const []}) {
  final lines = [for (final page in pages) ...page];
  final haystack = ' ${foldForMatching(lines.join(' '))} ';
  final result = <String>[];
  final seen = <String>{};
  void add(String name) {
    if (seen.add(foldForMatching(name))) result.add(name);
  }

  for (final name in knownNames) {
    final needle = foldForMatching(name);
    if (needle.isNotEmpty && haystack.contains(' $needle ')) add(name);
  }
  for (final line in lines) {
    for (final word in line.split(RegExp(r'[^A-Za-z0-9]+'))) {
      if (isAcronym(word)) add(word);
    }
  }
  return result;
}

/// OSPF, TCP, IPv6: see [suggestionsInText].
bool isAcronym(String word) {
  if (word.length < 2 || word.length > 8) return false;
  if (!RegExp(r'^[A-Z][A-Za-z0-9]+$').hasMatch(word)) return false;
  final capitals = RegExp(r'[A-Z]').allMatches(word).length;
  final small = RegExp(r'[a-z]').allMatches(word).length;
  return capitals >= 2 && capitals > small;
}

/// The lines that were read, for « Texte lu »: spaces collapsed, lines with
/// fewer than 2 letters left out, each line once (case ignored), at most
/// [maxLinesShown].
List<String> linesRead(List<List<String>> pages) {
  final result = <String>[];
  final seen = <String>{};
  for (final page in pages) {
    for (final raw in page) {
      final line = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (_letters(line) < 2 || !seen.add(line.toLowerCase())) continue;
      result.add(line);
      if (result.length == maxLinesShown) return result;
    }
  }
  return result;
}

int _letters(String text) => RegExp(r'[A-Za-zÀ-ÿ]').allMatches(text).length;
