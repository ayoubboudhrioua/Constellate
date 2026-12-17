import 'dart:convert';
import 'dart:io';

import 'package:constellate/features/wikipedia/data/wikipedia_client.dart';

/// Real Wikipédia answers for the 12 demo concepts, recorded once
/// (`test/fixtures/wikipedia/demo_answers.json`, 17 Dec 2026), so the ranking
/// is tested on what Wikipédia really returns, without the network.
///
/// A request that was not recorded fails the test with its key: record it
/// rather than guess an answer.
class RecordedWikipedia {
  RecordedWikipedia._(this._answers);

  factory RecordedWikipedia.load() {
    final file = File('test/fixtures/wikipedia/demo_answers.json');
    return RecordedWikipedia._(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _answers;

  /// Every request made, as its key, in order.
  final requests = <String>[];

  /// « fr /w/api.php action=query&format=json&… », parameters sorted by name,
  /// values not encoded: the format the recording script used.
  static String keyOf(String language, String path, Map<String, String> query) {
    final names = query.keys.toList()..sort();
    return '$language $path ${[for (final name in names) '$name=${query[name]}'].join('&')}';
  }

  Future<Object?> fetch(String language, String path, Map<String, String> query) async {
    final key = keyOf(language, path, query);
    requests.add(key);
    if (!_answers.containsKey(key)) throw StateError('Not recorded: $key');
    return _answers[key];
  }

  WikipediaClient client() => WikipediaClient(fetch: fetch, retryDelay: Duration.zero);
}
