/// Wikipédia, used on demand: the only part of Constellate that needs the
/// internet, and only when the student taps « Chercher sur Wikipédia ».
/// Everything else keeps working offline.
library;

/// The start of an encyclopedia article.
class WikiSummary {
  const WikiSummary({required this.title, required this.extract, required this.language, this.description = ''});

  /// The article's title (« Open Shortest Path First »).
  final String title;

  /// Its first paragraph, plain text.
  final String extract;

  /// A short description, when Wikipédia has one (« protocole de routage »).
  final String description;

  /// « fr » or « en »: which Wikipédia answered.
  final String language;

  /// Credit, as the CC BY-SA licence asks.
  String get credit => 'Source : Wikipédia${language == 'fr' ? '' : ' (anglais)'}, CC BY-SA';

  /// A definition short enough for a review card: the first sentences, up to
  /// about [maxLength] characters, cut at the end of a sentence.
  String shortDefinition({int maxLength = 280}) => shortenText(extract, maxLength: maxLength);
}

/// The encyclopedia could not be reached (no network, timeout, server error),
/// or it asked to slow down ([busy]: too many requests).
class EncyclopediaUnavailable implements Exception {
  const EncyclopediaUnavailable([this.reason = '']) : busy = false;

  /// Wikipédia answered « too many requests » (HTTP 429) or « overloaded » (503).
  const EncyclopediaUnavailable.busy() : reason = 'busy', busy = true;

  final String reason;
  final bool busy;

  @override
  String toString() => 'EncyclopediaUnavailable($reason)';
}

/// Looks things up in an encyclopedia. The app uses Wikipédia; tests use a fake.
abstract interface class Encyclopedia {
  /// The summary of the article that best matches [term], or null if there is
  /// none. Throws [EncyclopediaUnavailable] when offline.
  Future<WikiSummary?> summary(String term);

  /// Titles of articles close to [term] (« notions voisines »), best first.
  /// Throws [EncyclopediaUnavailable] when offline.
  Future<List<String>> related(String term, {int limit = 8});
}

/// Cuts [text] after the last full sentence that fits in [maxLength]; if even
/// the first sentence is longer, cuts at a word and adds « … ».
String shortenText(String text, {int maxLength = 280}) {
  final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= maxLength) return clean;
  final sentences = RegExp(r'[^.!?]+[.!?]+(\s|$)').allMatches(clean).map((m) => m.group(0)!).toList();
  final buffer = StringBuffer();
  for (final sentence in sentences) {
    if (buffer.length + sentence.length > maxLength) break;
    buffer.write(sentence);
  }
  if (buffer.isNotEmpty) return buffer.toString().trim();
  final cut = clean.substring(0, maxLength);
  final lastSpace = cut.lastIndexOf(' ');
  return '${(lastSpace > 0 ? cut.substring(0, lastSpace) : cut).trim()}…';
}

/// Keeps the neighbours worth suggesting: not the concept itself, not a
/// concept the student already has (case and accents ignored), not lists or
/// disambiguation pages, at most [limit].
List<String> newNeighbours(
  List<String> titles, {
  required String conceptName,
  required Iterable<String> existingNames,
  int limit = 5,
}) {
  String key(String s) => s.toLowerCase().replaceAll(RegExp(r'\s*\(.*\)$'), '').trim();
  final known = {key(conceptName), for (final name in existingNames) key(name)};
  final result = <String>[];
  for (final title in titles) {
    final k = key(title);
    if (k.isEmpty || known.contains(k)) continue;
    if (RegExp(r'^(liste|list|portail|catégorie|category)\b').hasMatch(k)) continue;
    if (title.contains('(homonymie)') || title.contains('(disambiguation)')) continue;
    known.add(k);
    result.add(title);
    if (result.length == limit) break;
  }
  return result;
}
