import 'dart:convert';

import 'package:constellate/features/wikipedia/data/wikipedia_client.dart';
import 'package:constellate/features/wikipedia/domain/encyclopedia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/recorded_wikipedia.dart';

void main() {
  group('parsing real Wikipédia answers (trimmed)', () {
    test('title search: the titles, with the other name each one matched', () {
      final hits = parseTitleSearch(jsonDecode(
          '{"pages":[{"key":"Sous-réseau","title":"Sous-réseau","matched_title":"Masque de sous-réseau"},'
          '{"key":"Masque","title":"Masque"}]}'));
      expect([for (final h in hits) h.title], ['Sous-réseau', 'Masque']);
      expect(hits.first.matchedTitle, 'Masque de sous-réseau');
      expect(hits.last.matchedTitle, isNull);
      expect(parseTitleSearch(null), isEmpty);
    });

    test('pages: search order, description, extract, disambiguation and missing pages', () {
      final pages = parsePages(jsonDecode('{"query":{"pages":['
          '{"title":"RIP","index":2,"pageprops":{"disambiguation":""},"extract":"RIP peut désigner :"},'
          '{"title":"Routing Information Protocol","index":1,"description":"protocole réseau",'
          '"extract":"Routing Information Protocol (RIP) est un protocole de routage IP."},'
          '{"title":"Rien","missing":true}]}}'));
      expect([for (final p in pages) p.title], ['Routing Information Protocol', 'RIP', 'Rien']);
      expect(pages[0].description, 'protocole réseau');
      expect(pages[0].disambiguation, isFalse);
      expect(pages[1].disambiguation, isTrue);
      expect(pages[2].missing, isTrue);
      expect(parsePages(jsonDecode('{"batchcomplete":true}')), isEmpty);
    });

    test('morelike search: the titles', () {
      final json = jsonDecode('{"query":{"search":[{"ns":0,"title":"IS-IS"},'
          '{"ns":0,"title":"Protocole \\u00e0 \\u00e9tat de liens"},{"ns":0,"title":"Adresse IP"}]}}');
      expect(parseSearchTitles(json), ['IS-IS', 'Protocole à état de liens', 'Adresse IP']);
      expect(parseSearchTitles(jsonDecode('{}')), isEmpty);
    });
  });

  group('when Wikipédia does not answer normally', () {
    test('HTTP 429 and 503 are « busy »; 403 and other 5xx are Wikipédia\'s side, not the connection', () {
      expect(() => throwForStatus(200), returnsNormally);
      expect(() => throwForStatus(404), returnsNormally);
      for (final status in [429, 503]) {
        expect(() => throwForStatus(status),
            throwsA(isA<EncyclopediaUnavailable>().having((e) => e.kind, 'kind', Unavailability.busy)));
      }
      for (final status in [403, 500, 502]) {
        expect(() => throwForStatus(status),
            throwsA(isA<EncyclopediaUnavailable>().having((e) => e.kind, 'kind', Unavailability.server)));
      }
    });

    test('an HTTP 200 carrying « search too busy » is « busy »; another API error is a server error', () {
      expect(() => checkApiError({'error': {'code': 'cirrussearch-too-busy-error'}}),
          throwsA(isA<EncyclopediaUnavailable>().having((e) => e.busy, 'busy', isTrue)));
      expect(() => checkApiError({'error': {'code': 'internal_api_error_DBQueryError'}}),
          throwsA(isA<EncyclopediaUnavailable>().having((e) => e.kind, 'kind', Unavailability.server)));
      expect(checkApiError({'query': {}}), {'query': {}});
    });

    test('busy: one polite retry, then it says so', () async {
      var calls = 0;
      Future<Object?> busyOnce(String language, String path, Map<String, String> query) async {
        calls++;
        if (calls == 1) return {'error': {'code': 'cirrussearch-too-busy-error'}};
        return {'query': {'search': [{'title': 'IS-IS'}]}};
      }

      final client = WikipediaClient(fetch: busyOnce, retryDelay: Duration.zero);
      expect(await client.related(const WikiArticleRef('OSPF', 'fr')), [const WikiArticleRef('IS-IS', 'fr')]);
      expect(calls, 2);

      Future<Object?> alwaysBusy(String language, String path, Map<String, String> query) async =>
          {'error': {'code': 'cirrussearch-too-busy-error'}};
      final busy = WikipediaClient(fetch: alwaysBusy, retryDelay: Duration.zero);
      await expectLater(busy.related(const WikiArticleRef('OSPF', 'fr')),
          throwsA(isA<EncyclopediaUnavailable>().having((e) => e.busy, 'busy', isTrue)));
    });
  });

  group('the client, on recorded answers', () {
    test('candidates: the three searches, then one call for the title hits still missing', () async {
      final wiki = RecordedWikipedia.load();
      final candidates = await wiki.client().candidates('Masque de sous-réseau', courseName: 'Réseaux IP');
      expect(wiki.requests[0], contains('/w/rest.php/v1/search/title limit=5&q=Masque de sous-réseau'));
      expect(wiki.requests[1], contains('gsrsearch=Masque de sous-réseau Réseaux IP'));
      expect(wiki.requests[2], contains('gsrsearch="Masque de sous-réseau"'));
      expect(wiki.requests.length, lessThanOrEqualTo(4));
      if (wiki.requests.length == 4) expect(wiki.requests[3], contains('redirects=1&titles='));
      final subnet = candidates.firstWhere((c) => c.title == 'Sous-réseau');
      expect(subnet.matchedTitle, 'Masque de sous-réseau');
      expect(subnet.language, 'fr');
    });

    test('an English article gets its neighbours from the English Wikipédia', () async {
      final wiki = RecordedWikipedia.load();
      final related = await wiki.client().related(const WikiArticleRef('Handover', 'en'));
      expect(wiki.requests.single, startsWith('en /w/api.php '));
      expect(related, isNotEmpty);
      expect(related.every((r) => r.language == 'en'), isTrue);
      expect(related.map((r) => r.title), contains('Cellular network'));
    });

    test('a neighbour is fetched by its exact title in its own language, never searched', () async {
      final asked = <String>[];
      Future<Object?> fetch(String language, String path, Map<String, String> query) async {
        asked.add('$language ${query['titles']} ${query['generator']} ${query['srsearch']}');
        return jsonDecode('{"query":{"pages":[{"title":"Cellular network","description":"radio network",'
            '"extract":"), is a communication network where the link is wireless."}]}}');
      }

      final summary = await WikipediaClient(fetch: fetch).summary(const WikiArticleRef('Cellular network', 'en'));
      expect(asked, ['en Cellular network null null']);
      expect(summary!.title, 'Cellular network');
      expect(summary.language, 'en');
      expect(summary.extract, 'is a communication network where the link is wireless.');
      expect(summary.credit, 'Source : Wikipédia (anglais), CC BY-SA');
    });
  });

  group('cleanExtract', () {
    test('drops what a removed pronunciation leaves at the start', () {
      expect(cleanExtract('), est un protocole de routage.'), 'est un protocole de routage.');
      expect(cleanExtract(' ; – Le routage est le choix.'), 'Le routage est le choix.');
      expect(cleanExtract('Le RIP (; Routing Information Protocol) est un protocole.'),
          'Le RIP (Routing Information Protocol) est un protocole.');
      expect(cleanExtract('Handover ( ) est un transfert.'), 'Handover est un transfert.');
      expect(cleanExtract('OSPF (Open Shortest Path First) est un protocole.'),
          'OSPF (Open Shortest Path First) est un protocole.');
    });
  });

  group('shortenText', () {
    test('keeps whole sentences that fit', () {
      expect(shortenText('Une phrase. Deux phrases. Trois.', maxLength: 26), 'Une phrase. Deux phrases.');
    });

    test('a short text is kept as is; a long first sentence is cut at a word', () {
      expect(shortenText('Court.'), 'Court.');
      expect(shortenText('un deux trois quatre cinq six', maxLength: 12), 'un deux…');
    });
  });

  group('newNeighbours', () {
    test('leaves out the concept itself, known concepts, lists and disambiguation pages', () {
      expect(
        newNeighbours(
          ['OSPF', 'IS-IS', 'Adresse IP', 'Liste des protocoles', 'RIP (homonymie)', 'Multicast', 'IPv6', 'BGP', 'NAT'],
          conceptName: 'OSPF',
          existingNames: ['adresse ip'],
        ),
        ['IS-IS', 'Multicast', 'IPv6', 'BGP', 'NAT'],
      );
    });
  });

  test('the User-Agent names the app and its public repository (no personal data)', () {
    expect(WikipediaClient.userAgent,
        'Constellate/1.0 (student project; https://github.com/ayoubboudhrioua/Constellate)');
  });
}
