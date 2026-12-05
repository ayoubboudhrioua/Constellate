import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/encyclopedia.dart';

/// Wikipédia's public APIs, called with `dart:io` (no extra package).
///
/// French first, then English when the French Wikipédia has no article.
/// Only the searched term is sent: no account, no identifier, no personal data.
/// The User-Agent names the app, as Wikimedia asks of automated clients.
class WikipediaClient implements Encyclopedia {
  WikipediaClient({
    HttpClient? http,
    this.languages = const ['fr', 'en'],
    this.timeout = const Duration(seconds: 8),
    this.retryDelay = const Duration(seconds: 1),
  }) : _http = http ?? HttpClient();

  final HttpClient _http;
  final List<String> languages;
  final Duration timeout;

  /// When Wikipédia asks to slow down, the client waits this long and tries once more.
  final Duration retryDelay;

  static const userAgent = 'Constellate/1.0 (student project; Flutter app)';

  @override
  Future<WikiSummary?> summary(String term) async {
    for (final language in languages) {
      final key = parseSearchKey(await _getJson(language, '/w/rest.php/v1/search/title', {'q': term, 'limit': '1'}));
      if (key == null) continue;
      final json = await _getJson(language, '/api/rest_v1/page/summary/${Uri.encodeComponent(key)}');
      final summary = parseSummary(json, language: language);
      if (summary != null) return summary;
    }
    return null;
  }

  @override
  Future<List<String>> related(String term, {int limit = 8}) async {
    for (final language in languages) {
      final json = await _getJson(language, '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': 'morelike:$term',
        'srlimit': '$limit',
        'srprop': '',
        'format': 'json',
      });
      final titles = parseSearchTitles(json);
      if (titles.isNotEmpty) return titles;
    }
    return const [];
  }

  /// One polite retry when Wikipédia is busy, then [EncyclopediaUnavailable.busy].
  Future<Object?> _getJson(String language, String path, [Map<String, String>? query]) async {
    try {
      return await _getJsonOnce(language, path, query);
    } on EncyclopediaUnavailable catch (e) {
      if (!e.busy) rethrow;
      await Future<void>.delayed(retryDelay);
      return _getJsonOnce(language, path, query);
    }
  }

  Future<Object?> _getJsonOnce(String language, String path, Map<String, String>? query) async {
    final uri = Uri.https('$language.wikipedia.org', path, query);
    try {
      final request = await _http.getUrl(uri).timeout(timeout);
      request.headers
        ..set(HttpHeaders.userAgentHeader, userAgent)
        ..set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      if (response.statusCode == HttpStatus.notFound) return null;
      if (response.statusCode == HttpStatus.tooManyRequests || response.statusCode == HttpStatus.serviceUnavailable) {
        throw const EncyclopediaUnavailable.busy();
      }
      if (response.statusCode != HttpStatus.ok) {
        throw EncyclopediaUnavailable('HTTP ${response.statusCode}');
      }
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
      throw EncyclopediaUnavailable(e.message);
    }
  }
}

// The parsing is separate from the network, so it is unit-tested on real answers.

/// `/w/rest.php/v1/search/title` → the key of the first page, or null.
String? parseSearchKey(Object? json) {
  if (json is! Map) return null;
  final pages = json['pages'];
  if (pages is! List || pages.isEmpty) return null;
  final first = pages.first;
  return first is Map ? first['key'] as String? : null;
}

/// `/api/rest_v1/page/summary/{key}` → a [WikiSummary], or null for a
/// disambiguation page or an empty article.
WikiSummary? parseSummary(Object? json, {required String language}) {
  if (json is! Map) return null;
  if (json['type'] == 'disambiguation') return null;
  final extract = (json['extract'] as String? ?? '').trim();
  final title = (json['title'] as String? ?? '').trim();
  if (extract.isEmpty || title.isEmpty) return null;
  return WikiSummary(
    title: title,
    extract: extract,
    description: (json['description'] as String? ?? '').trim(),
    language: language,
  );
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
