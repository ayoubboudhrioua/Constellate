/// Wikipédia, used on demand: the only part of Constellate that needs the
/// internet, and only when the student taps « Chercher sur Wikipédia ».
/// Everything else keeps working offline.
library;

/// One article, known by its exact title **and** its language: « Handover » on
/// the French Wikipédia is not « Handover » on the English one. Neighbours are
/// asked in the same language, and an article is fetched by this exact title,
/// never searched again.
class WikiArticleRef {
  const WikiArticleRef(this.title, this.language);

  final String title;

  /// « fr » or « en ».
  final String language;

  @override
  bool operator ==(Object other) => other is WikiArticleRef && other.title == title && other.language == language;

  @override
  int get hashCode => Object.hash(title, language);

  @override
  String toString() => '$language:$title';
}

/// An article a search found, with what the ranking needs to judge it.
class WikiCandidate {
  const WikiCandidate({
    required this.title,
    required this.language,
    this.description = '',
    this.extract = '',
    this.matchedTitle,
    this.disambiguation = false,
  });

  final String title;
  final String language;

  /// Wikidata's short description (« protocole réseau »), or ''.
  final String description;

  /// The first sentences of the article, plain text, or ''.
  final String extract;

  /// The other name the title search matched (« Masque de sous-réseau » finds
  /// the article « Sous-réseau »), or null.
  final String? matchedTitle;

  /// A disambiguation page (« Métrique peut désigner : … »): never an answer.
  final bool disambiguation;

  WikiArticleRef get ref => WikiArticleRef(title, language);

  /// What the card shows once this article is chosen.
  WikiSummary toSummary() =>
      WikiSummary(title: title, extract: cleanExtract(extract), description: description, language: language);
}

/// The start of an encyclopedia article.
class WikiSummary {
  const WikiSummary({required this.title, required this.extract, required this.language, this.description = ''});

  /// The article's title (« Open Shortest Path First »).
  final String title;

  /// Its first sentences, plain text.
  final String extract;

  /// A short description, when Wikipédia has one (« protocole de routage »).
  final String description;

  /// « fr » or « en »: which Wikipédia answered.
  final String language;

  WikiArticleRef get ref => WikiArticleRef(title, language);

  /// Credit, as the CC BY-SA licence asks.
  String get credit => 'Source : Wikipédia${language == 'fr' ? '' : ' (anglais)'}, CC BY-SA';

  /// A definition short enough for a review card: the first sentences, up to
  /// about [maxLength] characters, cut at the end of a sentence.
  String shortDefinition({int maxLength = 280}) => shortenText(extract, maxLength: maxLength);
}

/// Why the encyclopedia could not answer.
enum Unavailability {
  /// No network, a timeout, a broken connection.
  offline,

  /// Wikipédia asked to slow down (HTTP 429 or 503, or « search too busy »).
  busy,

  /// Wikipédia refused or failed (HTTP 403, other 5xx, an API error).
  server,
}

/// The encyclopedia could not be reached or did not answer.
class EncyclopediaUnavailable implements Exception {
  const EncyclopediaUnavailable([this.reason = '']) : kind = Unavailability.offline;

  const EncyclopediaUnavailable.busy() : reason = 'busy', kind = Unavailability.busy;

  const EncyclopediaUnavailable.server(this.reason) : kind = Unavailability.server;

  final String reason;
  final Unavailability kind;

  bool get busy => kind == Unavailability.busy;

  @override
  String toString() => 'EncyclopediaUnavailable(${kind.name}: $reason)';
}

/// Looks things up in an encyclopedia. The app uses Wikipédia; tests use a fake.
/// Every method throws [EncyclopediaUnavailable] when it cannot answer.
abstract interface class Encyclopedia {
  /// Articles that may match the concept [name], in [language]. Only [name]
  /// and [courseName] are sent. The ranking (`article_ranking.dart`) judges them.
  Future<List<WikiCandidate>> candidates(String name, {String? courseName, String language = 'fr'});

  /// The summary of exactly this article (no search), or null if it is gone.
  Future<WikiSummary?> summary(WikiArticleRef article);

  /// Articles close to [article] (« notions voisines »), in its own language, best first.
  Future<List<WikiArticleRef>> related(WikiArticleRef article, {int limit = 8});
}

/// Removes what an extract can start with once Wikipédia has taken out a
/// pronunciation or a parenthesis: « ), est un protocole » → « est un protocole ».
String cleanExtract(String text) {
  var clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  clean = clean.replaceFirst(RegExp(r'^[\s),;:.\-–—]+'), '');
  // « Le RIP (; protocole…) » → « Le RIP (protocole…) »; « ( ) » left by a removed pronunciation.
  clean = clean.replaceAll(RegExp(r'\(\s*[;,]\s*'), '(').replaceAll(RegExp(r'\s*\(\s*\)'), '');
  return clean.trim();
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
