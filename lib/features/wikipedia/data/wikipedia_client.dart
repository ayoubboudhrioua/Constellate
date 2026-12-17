import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/encyclopedia.dart';

/// Gets one JSON answer from `https://<language>.wikipedia.org<path>?<query>`;
/// null for a 404. Tests replace it with recorded answers.
typedef JsonFetcher = Future<Object?> Function(String language, String path, Map<String, String> query);

/// Wikipédia's public APIs, called with `dart:io` (no extra package).
///
/// Only the concept's name and its course's name are sent: no account, no
/// identifier, nothing else. The User-Agent names the app and its public
/// repository, as Wikimedia asks of automated clients.
class WikipediaClient implements Encyclopedia {
  WikipediaClient({
    HttpClient? http,
    JsonFetcher? fetch,
    this.timeout = const Duration(seconds: 8),
    this.retryDelay = const Duration(seconds: 1),
  }) : _http = http ?? HttpClient() {
    _fetch = fetch ?? _getJsonOnce;
  }

  final HttpClient _http;
  late final JsonFetcher _fetch;
  final Duration timeout;

  /// When Wikipédia asks to slow down, the client waits this long and tries once more.
  final Duration retryDelay;

  static const userAgent = 'Constellate/1.0 (student project; https://github.com/ayoubboudhrioua/Constellate)';

  /// The fields asked for every article: first two sentences, short
  /// description, and whether it is a disambiguation page.
  static const pageFields = {
    'action': 'query',
    'format': 'json',
    'formatversion': '2',
    'prop': 'extracts|pageprops|description',
    'exintro': '1',
    'explaintext': '1',
    'exsentences': '2',
    'exlimit': 'max',
    'ppprop': 'disambiguation',
  };

  /// Three searches at once (the title search; the full text with the course
  /// name; the full text with the exact name in quotes), merged by title; then
  /// one call for the title-search hits the full text did not bring back.
  @override
  Future<List<WikiCandidate>> candidates(String name, {String? courseName, String language = 'fr'}) async {
    final course = courseName?.trim() ?? '';
    final answers = await Future.wait([
      _getJson(language, '/w/rest.php/v1/search/title', {'q': name, 'limit': '5'}),
      if (course.isNotEmpty) _fullText(language, '$name $course'),
      _fullText(language, '"$name"'),
    ]);
    final titleHits = parseTitleSearch(answers.first);
    final pages = <String, WikiPage>{};
    for (final answer in answers.skip(1)) {
      for (final page in parsePages(answer)) {
        pages.putIfAbsent(page.title, () => page);
      }
    }
    final missing = [for (final hit in titleHits) if (!pages.containsKey(hit.title)) hit.title];
    if (missing.isNotEmpty) {
      final answer = await _getJson(language, '/w/api.php', {...pageFields, 'redirects': '1', 'titles': missing.join('|')});
      for (final page in parsePages(answer)) {
        pages.putIfAbsent(page.title, () => page);
      }
    }
    final matched = {for (final hit in titleHits) hit.title: hit.matchedTitle};
    return [
      for (final page in pages.values)
        if (!page.missing)
          WikiCandidate(
            title: page.title,
            language: language,
            description: page.description,
            extract: page.extract,
            matchedTitle: matched[page.title],
            disambiguation: page.disambiguation,
          ),
    ];
  }

  /// Exactly this article, by its title (redirects followed): no search.
  @override
  Future<WikiSummary?> summary(WikiArticleRef article) async {
    final answer = await _getJson(article.language, '/w/api.php', {...pageFields, 'redirects': '1', 'titles': article.title});
    for (final page in parsePages(answer)) {
      if (page.missing || page.disambiguation || page.extract.trim().isEmpty) continue;
      return WikiCandidate(
        title: page.title,
        language: article.language,
        description: page.description,
        extract: page.extract,
      ).toSummary();
    }
    return null;
  }

  /// « morelike: » on the article's own Wikipédia, so an English article
  /// gets English neighbours.
  @override
  Future<List<WikiArticleRef>> related(WikiArticleRef article, {int limit = 8}) async {
    final answer = await _getJson(article.language, '/w/api.php', {
      'action': 'query',
      'format': 'json',
      'formatversion': '2',
      'list': 'search',
      'srsearch': 'morelike:${article.title}',
      'srlimit': '$limit',
      'srprop': '',
    });
    return [for (final title in parseSearchTitles(answer)) WikiArticleRef(title, article.language)];
  }

  Future<Object?> _fullText(String language, String search) =>
      _getJson(language, '/w/api.php', {...pageFields, 'generator': 'search', 'gsrsearch': search, 'gsrlimit': '10'});

  /// One polite retry when Wikipédia is busy, then [EncyclopediaUnavailable.busy].
  Future<Object?> _getJson(String language, String path, Map<String, String> query) async {
    try {
      return checkApiError(await _fetch(language, path, query));
    } on EncyclopediaUnavailable catch (e) {
      if (!e.busy) rethrow;
      await Future<void>.delayed(retryDelay);
      return checkApiError(await _fetch(language, path, query));
    }
  }

  Future<Object?> _getJsonOnce(String language, String path, Map<String, String> query) async {
    final uri = Uri.https('$language.wikipedia.org', path, query);
    try {
      final request = await _http.getUrl(uri).timeout(timeout);
      request.headers
        ..set(HttpHeaders.userAgentHeader, userAgent)
        ..set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      throwForStatus(response.statusCode);
      if (response.statusCode == HttpStatus.notFound) return null;
      return jsonDecode(body);
    } on EncyclopediaUnavailable {
      rethrow;
    } on SocketException catch (e) {
      throw EncyclopediaUnavailable(e.message);
    } on TimeoutException {
      throw const EncyclopediaUnavailable('timeout');
    } on HandshakeException catch (e) {
      throw EncyclopediaUnavailable(e.message);
    } on HttpException catch (e) {
      throw EncyclopediaUnavailable(e.message);
    } on FormatException catch (e) {
      throw EncyclopediaUnavailable.server(e.message);
    }
  }
}

/// 200 and 404 pass; 429 and 503 mean « busy »; anything else (403, 500…)
/// is Wikipédia refusing or failing, not the student's connection.
void throwForStatus(int status) {
  if (status == HttpStatus.ok || status == HttpStatus.notFound) return;
  if (status == HttpStatus.tooManyRequests || status == HttpStatus.serviceUnavailable) {
    throw const EncyclopediaUnavailable.busy();
  }
  throw EncyclopediaUnavailable.server('HTTP $status');
}

/// The Action API can answer HTTP 200 with `{"error": {...}}`. « Search too
/// busy » and « maxlag » are [EncyclopediaUnavailable.busy]; any other error
/// is a server error. Otherwise [json] is returned unchanged.
Object? checkApiError(Object? json) {
  if (json is! Map) return json;
  final error = json['error'];
  if (error is! Map) return json;
  final code = '${error['code'] ?? ''}';
  if (code.contains('too-busy') || code == 'maxlag' || code == 'ratelimited') {
    throw const EncyclopediaUnavailable.busy();
  }
  throw EncyclopediaUnavailable.server(code);
}

// The parsing is separate from the network, so it is unit-tested on real answers.

/// One page of an Action API answer (`formatversion=2`).
class WikiPage {
  const WikiPage({
    required this.title,
    this.description = '',
    this.extract = '',
    this.disambiguation = false,
    this.missing = false,
  });

  final String title;
  final String description;
  final String extract;
  final bool disambiguation;
  final bool missing;
}

/// A hit of the title search, with the other name it matched, if any.
class TitleHit {
  const TitleHit(this.title, this.matchedTitle);

  final String title;
  final String? matchedTitle;
}

/// `/w/rest.php/v1/search/title` → its hits, in order.
List<TitleHit> parseTitleSearch(Object? json) {
  if (json is! Map) return const [];
  final pages = json['pages'];
  if (pages is! List) return const [];
  return [
    for (final page in pages)
      if (page is Map && page['title'] is String)
        TitleHit(page['title'] as String, page['matched_title'] is String ? page['matched_title'] as String : null),
  ];
}

/// `action=query` with `prop=extracts|pageprops|description` → its pages,
/// in search order when a search produced them.
List<WikiPage> parsePages(Object? json) {
  if (json is! Map) return const [];
  final query = json['query'];
  if (query is! Map) return const [];
  final pages = query['pages'];
  if (pages is! List) return const [];
  final result = [
    for (final page in pages)
      if (page is Map && page['title'] is String)
        (
          index: page['index'] is int ? page['index'] as int : 1 << 20,
          page: WikiPage(
            title: page['title'] as String,
            description: (page['description'] as String? ?? '').trim(),
            extract: (page['extract'] as String? ?? '').trim(),
            disambiguation: page['pageprops'] is Map && (page['pageprops'] as Map).containsKey('disambiguation'),
            missing: page['missing'] == true || page['invalid'] == true,
          ),
        ),
  ];
  // Dart's sort is not stable: the position in the answer breaks ties.
  final ordered = [for (var i = 0; i < result.length; i++) (i: i, r: result[i])]
    ..sort((a, b) => a.r.index != b.r.index ? a.r.index.compareTo(b.r.index) : a.i.compareTo(b.i));
  return [for (final o in ordered) o.r.page];
}

/// `/w/api.php?action=query&list=search` → the titles found.
List<String> parseSearchTitles(Object? json) {
  if (json is! Map) return const [];
  final query = json['query'];
  if (query is! Map) return const [];
  final search = query['search'];
  if (search is! List) return const [];
  return [
    for (final hit in search)
      if (hit is Map && hit['title'] is String) hit['title'] as String,
  ];
}
