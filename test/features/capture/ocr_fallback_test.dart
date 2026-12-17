import 'package:constellate/features/capture/domain/concept_spotter.dart';
import 'package:constellate/features/capture/domain/ocr_fallback.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ocr_pages.dart';

void main() {
  group('the A1 pages: text is read, but the spotter may keep nothing', () {
    // The spotter stays strict (the gallery watcher relies on it): these numbers
    // are the reason the OCR screen needs its own fallback.
    test('lines read vs lines kept by spotConcepts', () {
      expect(spotConcepts([frenchParagraph]), isEmpty);
      expect(spotConcepts([exerciseSheet]), isEmpty);
      expect(spotConcepts([englishParagraph]), isEmpty);
      expect(spotConcepts([boardWithShortTerms]).map((c) => c.name), boardWithShortTerms);
    });

    test('all four have readable text', () {
      for (final page in [frenchParagraph, exerciseSheet, englishParagraph, boardWithShortTerms]) {
        expect(hasReadableText([page]), isTrue, reason: page.first);
      }
    });
  });

  group('hasReadableText', () {
    test('no line with two letters: nothing was read', () {
      expect(hasReadableText([
        ['', '—', '42'],
      ]), isFalse);
      expect(hasReadableText(const []), isFalse);
      expect(hasReadableText([
        ['3/4', 'a 1'],
      ]), isFalse);
    });

    test('one line with two letters on any page is enough', () {
      expect(hasReadableText([
        ['42'],
        ['', 'IP'],
      ]), isTrue);
    });
  });

  group('suggestionsInText', () {
    test('known concept names found as whole words, then acronyms, no duplicates', () {
      final found = suggestionsInText(
        [frenchParagraph],
        knownNames: ['Table de routage', 'Routage', 'OSPF', 'Handover', 'Route'],
      );
      // Whole words only: « Route » is not found inside « routes » or « routeur ».
      expect(found, ['Table de routage', 'Routage', 'OSPF', 'IP', 'RIP']);
    });

    test('acronyms: 2 to 8 characters, more capitals than small letters, at least 2 capitals', () {
      final found = suggestionsInText([
        ['Le TCP et IPv6 passent par le NAT, pas par McDonald ni par 2026 ou A4.', 'Route 66 : OK'],
      ]);
      expect(found, ['TCP', 'IPv6', 'NAT', 'OK']);
    });

    test('an exercise sheet gives its acronyms and the known concepts it names', () {
      final found = suggestionsInText([exerciseSheet], knownNames: ['Métrique', 'Distance administrative']);
      expect(found, ['Métrique', 'Distance administrative', 'OSPF', 'RIP']);
    });

    test('nothing to suggest in plain English prose without known names', () {
      expect(suggestionsInText([englishParagraph]), ['TCP', 'IP']);
    });
  });

  group('linesRead', () {
    test('cleaned, without letterless or repeated lines', () {
      expect(
        linesRead([
          ['  Le   routage  ', '—', '42', 'le routage'],
          ['OSPF'],
        ]),
        ['Le routage', 'OSPF'],
      );
    });

    test('at most 40 lines', () {
      expect(linesRead([List.generate(60, (i) => 'ligne numéro ${'x' * (i + 1)}')]), hasLength(40));
    });
  });
}
