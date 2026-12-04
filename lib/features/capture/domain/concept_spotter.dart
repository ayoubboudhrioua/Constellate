/// Finds the concepts in what the OCR read, and leaves out the rest: titles,
/// dates, page numbers, teacher and school names, headers repeated on every
/// page, exercise questions and long sentences.
///
/// Pure Dart and deterministic: no AI, no network. Simple, explainable rules
/// that a student can check on the screen (each one is unit-tested).
library;

/// How sure the spotter is that a line names a concept.
///
/// Strong candidates start selected on the OCR screen; weak ones are shown
/// unselected, one tap away.
enum Confidence { strong, weak }

/// A candidate concept found in the document.
class SpottedConcept {
  const SpottedConcept(this.name, {this.definition = '', this.confidence = Confidence.strong});

  final String name;

  /// Filled when the document said it: « OSPF : protocole à état de liens ».
  final String definition;
  final Confidence confidence;

  SpottedConcept copyWith({String? definition, Confidence? confidence}) => SpottedConcept(
        name,
        definition: definition ?? this.definition,
        confidence: confidence ?? this.confidence,
      );

  @override
  String toString() => 'SpottedConcept($name, ${confidence.name}${definition.isEmpty ? '' : ', « $definition »'})';
}

/// A concept name is short: at most this many words.
const int maxConceptWords = 5;

/// Reads the lines of every page (one list per photo or PDF page) and returns
/// the candidate concepts, strong ones first, in reading order.
///
/// Lines equal to one of [courseNames] are left out: on a handout, the course
/// name is the title, not a concept.
List<SpottedConcept> spotConcepts(List<List<String>> pages, {Iterable<String> courseNames = const []}) {
  final repeated = _repeatedLines(pages);
  final titles = {for (final name in courseNames) _trimEnd(name).toLowerCase()};
  final found = <SpottedConcept>[];
  final byKey = <String, int>{}; // lowercase name → index in found

  void keep(SpottedConcept concept) {
    final key = concept.name.toLowerCase();
    final at = byKey[key];
    if (at == null) {
      byKey[key] = found.length;
      found.add(concept);
    } else if (found[at].definition.isEmpty && concept.definition.isNotEmpty) {
      // Seen twice (a chapter title, then its definition): keep the defined one.
      found[at] = concept.copyWith(confidence: Confidence.strong);
    }
  }

  for (final page in pages) {
    SpottedConcept? lastDefined; // a definition may continue on the next lines
    for (final raw in page) {
      final line = _clean(raw);
      if (line.isEmpty || repeated.contains(_pageKey(line))) {
        lastDefined = null;
        continue;
      }

      // « … » continuing the previous definition (starts with a lowercase letter).
      if (lastDefined != null && _startsLowercase(line) && !isNoise(line)) {
        final grown = lastDefined.copyWith(definition: '${lastDefined.definition} $line');
        found[byKey[grown.name.toLowerCase()]!] = grown;
        lastDefined = grown;
        continue;
      }
      lastDefined = null;

      final candidate = spotLine(line);
      if (candidate == null || titles.contains(candidate.name.toLowerCase())) continue;
      keep(candidate);
      if (candidate.definition.isNotEmpty) lastDefined = found[byKey[candidate.name.toLowerCase()]!];
    }
  }

  return [
    ...found.where((c) => c.confidence == Confidence.strong),
    ...found.where((c) => c.confidence == Confidence.weak),
  ];
}

/// One cleaned line → a candidate, or null when it is not a concept.
SpottedConcept? spotLine(String line) {
  if (isNoise(line)) return null;

  // « Chapitre 2 : Le routage dynamique » → maybe a concept, but a title: weak.
  final heading = _heading.firstMatch(line);
  if (heading != null) {
    final rest = _withoutLeadingDe(_withoutArticle(_trimEnd(heading.namedGroup('rest') ?? '')));
    if (rest.isEmpty || !_looksLikeName(rest)) return null;
    return SpottedConcept(_capitalized(rest), confidence: Confidence.weak);
  }

  // « OSPF : protocole de routage à état de liens » → name + definition.
  final defined = _termThenDefinition.firstMatch(line);
  if (defined != null) {
    final term = _trimEnd(defined.group(1)!);
    final definition = defined.group(2)!.trim();
    // « Exemple : RIP » → the section word is not the concept, what follows may be.
    if (_bareSectionWords.hasMatch(term.toLowerCase())) return spotLine(definition);
    final realDefinition =
        _words(definition) >= 2 && !isNoise(definition) && _heading.firstMatch(definition) == null;
    if (_looksLikeName(term) && !_startsWithPronoun(term)) {
      return realDefinition ? SpottedConcept(term, definition: definition) : SpottedConcept(term);
    }
  }

  // « Le NAT est une technique qui … » → name + the whole sentence as definition.
  final sentence = _termIsSomething.firstMatch(line);
  if (sentence != null && _words(line) >= 5) {
    final term = _withoutArticle(sentence.group(1)!);
    if (_looksLikeName(term) && _words(term) <= 4 && !_startsWithPronoun(term)) {
      return SpottedConcept(_capitalized(term), definition: line);
    }
  }

  final name = _trimEnd(line);
  if (!_looksLikeName(name)) return null;
  // A short line starting with a capital or an acronym names something; one
  // starting in lowercase is more likely a piece of a sentence.
  return SpottedConcept(name, confidence: _startsLowercase(name) ? Confidence.weak : Confidence.strong);
}

/// True for a line that is never a concept: dates, times, page numbers,
/// e-mails and links, school or teacher information, exercise questions,
/// copyright, lines made mostly of digits.
bool isNoise(String line) {
  final text = line.trim();
  final lower = text.toLowerCase();
  if (!_hasLetters(text, 2)) return true;
  if (_digitShare(text) > 0.3) return true;
  if (text.endsWith('?')) return true; // an exercise question, not a notion
  if (_noise.any((pattern) => pattern.hasMatch(lower))) return true;
  if (_adminWords.hasMatch(lower)) return true;
  if (_bareSectionWords.hasMatch(lower)) return true;
  return false;
}

// ---------------------------------------------------------------------------
// Rules

const _months = 'janvier|février|fevrier|mars|avril|mai|juin|juillet|août|aout|septembre|octobre|novembre|décembre|decembre';
const _days = 'lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche';

final List<RegExp> _noise = [
  RegExp(r'\b\d{1,2}\s*[/.\-]\s*\d{1,2}(\s*[/.\-]\s*\d{2,4})?\b'), // 12/11, 12.11.2026
  RegExp('\\b\\d{1,2}(er)?\\s+($_months)\\b'), // 2 décembre
  RegExp('\\b($_months)\\s+\\d{4}\\b'), // décembre 2026
  RegExp('^($_days)\\b'), // Lundi …
  RegExp(r'\b(19|20)\d{2}\s*[-/–]\s*(19|20)\d{2}\b'), // 2026-2027
  RegExp(r'\b\d{1,2}\s*h(\d{2})?(?![a-zà-ÿ])|\b\d{1,2}:\d{2}\b'), // 8h30, 10:15
  RegExp(r'^(page|p\.)\s*\d+'), // Page 3
  RegExp(r'^\d+\s*(/|sur)\s*\d+$'), // 3/12, 3 sur 12
  RegExp(r'@|https?:|www\.|\.(com|org|net|tn|fr|edu)\b'), // e-mails, links
  RegExp(r'©|tous droits|all rights'),
];

/// Lines about the school, the teacher or the student, not the course.
/// « Nom », « Classe », « Groupe »… only count when followed by « : »
/// (« Nom de domaine » and « Classe d'adresses » are real concepts).
final RegExp _adminWords = RegExp(
  r"^(université|universite|faculté|faculte|école|ecole|institut|département|departement|"
  r"année universitaire|annee universitaire|enseignant|enseignante|professeur|prof\b|dr\b|"
  r"m\.|mme\b|mr\b|semestre|filière|filiere|examen|devoir|ds\b)"
  r"|^(nom|prénom|prenom|classe|groupe|date|durée|duree|niveau|salle|note)\s*:"
  r"|sup'?com|république|republique|ministère|ministere",
);

/// Section words alone on their line: « Introduction », « Sommaire »…
final RegExp _bareSectionWords = RegExp(
  r'^(introduction|conclusion|sommaire|plan|résumé|resume|bibliographie|références|'
  r'references|annexes?|objectifs?|table des matières|table des matieres|exercices?|'
  r'corrigé|corrige|solution|remarques?|exemples?|rappels?|notes?)\s*:?$',
);

/// « Chapitre 2 : … », « TD 3 - … », « Partie II. … », « Cours de … »: the
/// title of a part. « Tableau », « Figure »… only count with a number
/// (« Tableau de routage » is a concept).
final RegExp _heading = RegExp(
  r'^(?:(?:chapitre|chap\.|partie|leçon|lecon|séance|seance|cours)\b\.?\s*(?:\d+\b|[ivx]+\b)?'
  r'|(?:section|module|td|tp|exercice|exo|figure|fig\.|tableau)\.?\s*(?:\d+\b|[ivx]+\b))'
  r'\s*[:.\-–—]?\s*(?<rest>.*)$',
  caseSensitive: false,
);

/// « Term : definition », « Term = … », « Term – … ».
final RegExp _termThenDefinition = RegExp(r'^([^:=–—]{2,60}?)\s*(?::|=|–|—|\s-\s)\s*(.+)$');

/// « (Le) term est / sont / désigne / permet … ».
final RegExp _termIsSomething = RegExp(
  r'^(.{2,50}?)\s+(est|sont|désigne|designe|représente|represente|permet|correspond)\s+.+$',
);

final RegExp _bullet = RegExp(r'^\s*([-–—•·*▪►>→]+|\(?(\d{1,2}|[a-z]|[ivx]{1,4})[.)])\s+', caseSensitive: false);

// ---------------------------------------------------------------------------
// Helpers

/// Collapses spaces and removes bullets and enumerations (« 1. », « a) », « • »).
String _clean(String raw) {
  var text = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  text = text.replaceFirst(_bullet, '');
  return text.trim();
}

String _trimEnd(String text) => text.trim().replaceFirst(RegExp(r'[\s:;,.\-–—]+$'), '');

String _withoutLeadingDe(String text) =>
    text.trim().replaceFirst(RegExp(r"^(de|du|des|d')\s*", caseSensitive: false), '');

String _capitalized(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// « Il est… », « Ce protocole permet… »: the subject is not a concept name.
bool _startsWithPronoun(String text) => RegExp(
      r"^(il|elle|ils|elles|on|ce|cet|cette|ces|cela|ceci|ça|c'|qui|nous|vous|tout|chaque|"
      r"son|sa|ses|leur|leurs|notre|votre|it|this|that)\b",
      caseSensitive: false,
    ).hasMatch(text.trim());

String _withoutArticle(String text) =>
    text.trim().replaceFirst(RegExp(r"^((les|le|la|une|un|des)\s+|l')", caseSensitive: false), '');

/// A concept name: 1 to 5 words, with letters, not ending like a sentence piece.
bool _looksLikeName(String text) {
  if (text.length < 2 || text.length > 60) return false;
  if (!_hasLetters(text, 2)) return false;
  if (_words(text) > maxConceptWords) return false;
  if (isNoise(text)) return false;
  return true;
}

int _words(String text) => text.trim().split(' ').where((w) => w.isNotEmpty).length;

bool _hasLetters(String text, int atLeast) => RegExp(r'[A-Za-zÀ-ÿ]').allMatches(text).length >= atLeast;

bool _startsLowercase(String text) => RegExp(r'^[a-zà-ÿ]').hasMatch(text);

double _digitShare(String text) {
  final chars = text.replaceAll(' ', '');
  if (chars.isEmpty) return 0;
  return RegExp(r'\d').allMatches(chars).length / chars.length;
}

/// The same header or footer on several pages: compared without digits (page numbers).
String _pageKey(String line) => line.toLowerCase().replaceAll(RegExp(r'\d+'), '#');

/// Headers and footers: the first and last lines of a page that come back on
/// another page. A concept named on two pages, in the middle, stays.
Set<String> _repeatedLines(List<List<String>> pages) {
  if (pages.length < 2) return const {};
  final pagesPerLine = <String, int>{};
  for (final page in pages) {
    // Up to 3 lines at the top and at the bottom; fewer on a short page.
    final edge = (page.length ~/ 3).clamp(1, 3);
    final edges = page.length <= edge * 2 ? page : [...page.take(edge), ...page.skip(page.length - edge)];
    for (final key in {for (final line in edges) _pageKey(_clean(line))}) {
      if (key.isEmpty) continue;
      pagesPerLine[key] = (pagesPerLine[key] ?? 0) + 1;
    }
  }
  return {
    for (final entry in pagesPerLine.entries)
      if (entry.value >= 2) entry.key,
  };
}
