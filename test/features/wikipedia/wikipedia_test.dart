import 'dart:convert';

import 'package:constellate/features/wikipedia/data/wikipedia_client.dart';
import 'package:constellate/features/wikipedia/domain/encyclopedia.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parsing real Wikipédia answers (trimmed)', () {
    test('search: the first page key', () {
      final json = jsonDecode(
          '{"pages":[{"id":54068,"key":"Open_Shortest_Path_First","title":"Open Shortest Path First",'
          '"excerpt":"OSPF","matched_title":"OSPF","description":"protocole réseau"}]}');
      expect(parseSearchKey(json), 'Open_Shortest_Path_First');
      expect(parseSearchKey(jsonDecode('{"pages":[]}')), isNull);
      expect(parseSearchKey(null), isNull);
    });

    test('summary: title, extract, description; a disambiguation page is no answer', () {
      final summary = parseSummary(
        jsonDecode('{"type":"standard","title":"Open Shortest Path First","description":"protocole réseau",'
            '"extract":"Open Shortest Path First (OSPF) est un protocole de routage interne IP de type « à état de liens »."}'),
        language: 'fr',
      )!;
      expect(summary.title, 'Open Shortest Path First');
      expect(summary.description, 'protocole réseau');
      expect(summary.extract, startsWith('Open Shortest Path First (OSPF) est'));
      expect(summary.credit, 'Source : Wikipédia, CC BY-SA');
      expect(parseSummary(jsonDecode('{"type":"disambiguation","title":"RIP","extract":"RIP peut désigner…"}'),
          language: 'fr'), isNull);
    });

    test('morelike search: the titles', () {
      final json = jsonDecode('{"query":{"search":[{"ns":0,"title":"IS-IS"},'
          '{"ns":0,"title":"Protocole \\u00e0 \\u00e9tat de liens"},{"ns":0,"title":"Adresse IP"}]}}');
      expect(parseSearchTitles(json), ['IS-IS', 'Protocole à état de liens', 'Adresse IP']);
      expect(parseSearchTitles(jsonDecode('{}')), isEmpty);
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

  test('the User-Agent names the app only (no personal data)', () {
    expect(WikipediaClient.userAgent, 'Constellate/1.0 (student project; Flutter app)');
  });
}
