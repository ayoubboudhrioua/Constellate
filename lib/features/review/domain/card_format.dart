import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/edge_type.dart';

/// How a review card asks about its concept. The card is still the concept's
/// one review item (Decision 11): only the question changes, and the grade
/// goes to the same schedule. The scheduler never sees the format.
enum CardFormat {
  /// « Que sais-tu de X ? » → the definition. Always possible.
  definition('Définition'),

  /// The definition with its most telling word(s) hidden.
  cloze('Texte à trous'),

  /// « Qu'est-ce qui distingue X de Y ? » → both definitions.
  comparison('Comparaison'),

  /// « De quoi X a-t-il besoin ? » → its prerequisites.
  relation('Relation');

  const CardFormat(this.label);

  /// The small label on the card.
  final String label;
}

/// A definition shorter than this has too little to hide.
const int minClozeWords = 6;

/// Short words (« IP », « est », « des ») never become a hole.
const int minHiddenWordLength = 4;

/// From this many words, two words are hidden instead of one.
const int twoHolesFromWords = 12;

/// French « mots vides » of 4 letters or more, plus generic verbs of
/// definitions (« indique », « permet »…): hiding them would teach nothing.
const Set<String> clozeStopWords = {
  'afin', 'ainsi', 'alors', 'après', 'assez', 'aucun', 'aucune', 'aussi', 'autre', 'autres', 'avant',
  'avec', 'avoir', 'ayant', 'cela', 'celle', 'celles', 'celui', 'certains', 'certaines', 'cette', 'ceux',
  'chacun', 'chacune', 'chaque', 'comme', 'contre', 'dans', 'depuis', 'deux', 'donc', 'dont', 'elle',
  'elles', 'encore', 'enfin', 'ensuite', 'entre', 'était', 'étant', 'être', 'fait', 'faire', 'font',
  'jamais', 'laquelle', 'lequel', 'lesquels', 'lesquelles', 'leur', 'leurs', 'lors', 'lorsque', 'mais',
  'même', 'mêmes', 'moins', 'notre', 'nous', 'parce', 'parmi', 'pendant', 'peut', 'peuvent', 'plus',
  'plusieurs', 'pour', 'puis', 'quand', 'quel', 'quelle', 'quelles', 'quels', 'sans', 'selon', 'sera',
  'sinon', 'soit', 'sont', 'sous', 'souvent', 'tant', 'toujours', 'tous', 'tout', 'toute', 'toutes',
  'très', 'trop', 'vers', 'votre', 'vous',
  // Generic verbs of definitions.
  'appelle', 'appelé', 'appelée', 'consiste', 'contient', 'correspond', 'désigne', 'indique', 'permet',
  'permettent', 'représente', 'sert', 'servent', 'signifie', 'utilise', 'utilisé', 'utilisée', 'utiliser',
};

/// The words of a text, with where they are. Letters and digits only: an
/// apostrophe or a hyphen splits (« l'interface » → « l », « interface »).
final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// One piece of a « texte à trous »: plain text, or a hidden word.
class ClozePart {
  const ClozePart(this.text, {this.hidden = false});

  final String text;
  final bool hidden;

  @override
  bool operator ==(Object other) => other is ClozePart && other.text == text && other.hidden == hidden;

  @override
  int get hashCode => Object.hash(text, hidden);

  @override
  String toString() => hidden ? '[$text]' : text;
}

/// The words to hide in [definition], lowercase: the longest that are not stop
/// words, never ≤ 3 letters, never a word of [conceptName] (the question shows
/// it). Ties go to the first in the text. Empty when the definition has fewer
/// than [minClozeWords] words or no word qualifies.
List<String> clozeWords(String definition, {String conceptName = ''}) {
  final words = [for (final m in _word.allMatches(definition)) m.group(0)!];
  if (words.length < minClozeWords) return const [];
  final nameWords = {for (final m in _word.allMatches(conceptName)) m.group(0)!.toLowerCase()};
  final candidates = <String>[];
  for (final word in words) {
    final lower = word.toLowerCase();
    if (word.length < minHiddenWordLength) continue;
    if (clozeStopWords.contains(lower) || nameWords.contains(lower)) continue;
    if (!candidates.contains(lower)) candidates.add(lower);
  }
  // Stable sort: longest first, then the order of the text.
  final ranked = [for (final (i, w) in candidates.indexed) (i, w)]
    ..sort((a, b) => b.$2.length != a.$2.length ? b.$2.length - a.$2.length : a.$1 - b.$1);
  final holes = words.length >= twoHolesFromWords ? 2 : 1;
  return [for (final (_, w) in ranked.take(holes)) w];
}

/// [definition] cut into parts, every occurrence of [hidden] (lowercase) hidden.
List<ClozePart> clozeParts(String definition, List<String> hidden) {
  final parts = <ClozePart>[];
  var plainFrom = 0;
  for (final m in _word.allMatches(definition)) {
    if (!hidden.contains(m.group(0)!.toLowerCase())) continue;
    if (m.start > plainFrom) parts.add(ClozePart(definition.substring(plainFrom, m.start)));
    parts.add(ClozePart(m.group(0)!, hidden: true));
    plainFrom = m.end;
  }
  if (plainFrom < definition.length) parts.add(ClozePart(definition.substring(plainFrom)));
  return parts;
}

/// Name and definition of a concept, as the card shows them.
class CardConcept {
  const CardConcept({required this.id, required this.name, required this.definition});

  final String id;
  final String name;
  final String definition;
}

/// Another concept on the card, and how it relates.
class RelatedCardConcept {
  const RelatedCardConcept(this.concept, this.type);

  final CardConcept concept;
  final EdgeType type;
}

/// Concepts to compare [conceptId] with: `contrastsWith` or `similarTo`, either
/// direction. « Contraste avec » first, then by name.
List<RelatedCardConcept> comparisonPartners(
  String conceptId,
  List<ConceptRelation> relations,
  Map<String, CardConcept> concepts,
) {
  final found = <RelatedCardConcept>[];
  for (final r in relations) {
    if (r.type != EdgeType.contrastsWith && r.type != EdgeType.similarTo) continue;
    final otherId = r.fromConceptId == conceptId
        ? r.toConceptId
        : r.toConceptId == conceptId
            ? r.fromConceptId
            : null;
    final other = concepts[otherId];
    if (other != null && found.every((f) => f.concept.id != other.id)) found.add(RelatedCardConcept(other, r.type));
  }
  int rank(EdgeType t) => t == EdgeType.contrastsWith ? 0 : 1;
  return found
    ..sort((a, b) =>
        rank(a.type) != rank(b.type) ? rank(a.type) - rank(b.type) : a.concept.name.compareTo(b.concept.name));
}

/// What [conceptId] needs first: the concepts that are `prerequisiteOf` it,
/// by name. Being a prerequisite of something else does not count, and
/// `similarTo` never does (CLAUDE.md).
List<CardConcept> prerequisitesOf(
  String conceptId,
  List<ConceptRelation> relations,
  Map<String, CardConcept> concepts,
) {
  final found = <CardConcept>[
    for (final r in relations)
      if (r.type == EdgeType.prerequisiteOf && r.toConceptId == conceptId && concepts[r.fromConceptId] != null)
        concepts[r.fromConceptId]!,
  ];
  return found..sort((a, b) => a.name.compareTo(b.name));
}

/// The question of one card, ready for the screen.
class CardQuestion {
  const CardQuestion({
    required this.format,
    this.cloze = const [],
    this.partner,
    this.prerequisites = const [],
  });

  final CardFormat format;

  /// [CardFormat.cloze]: the definition in parts.
  final List<ClozePart> cloze;

  /// [CardFormat.comparison]: the concept to tell apart.
  final RelatedCardConcept? partner;

  /// [CardFormat.relation]: what the concept needs first.
  final List<CardConcept> prerequisites;
}

/// The formats that apply to [concept], in a fixed order.
List<CardFormat> applicableFormats({
  required CardConcept concept,
  required List<ConceptRelation> relations,
  required Map<String, CardConcept> concepts,
}) =>
    [
      CardFormat.definition,
      if (clozeWords(concept.definition, conceptName: concept.name).isNotEmpty) CardFormat.cloze,
      if (comparisonPartners(concept.id, relations, concepts).isNotEmpty) CardFormat.comparison,
      if (prerequisitesOf(concept.id, relations, concepts).isNotEmpty) CardFormat.relation,
    ];

/// Picks and builds the card's question. Deterministic: the format is
/// `pastAnswers % (formats that apply)`, so a new concept starts with
/// « Définition » and each answer moves it to the next format.
CardQuestion questionFor({
  required CardConcept concept,
  required int pastAnswers,
  required List<ConceptRelation> relations,
  required Map<String, CardConcept> concepts,
}) {
  final formats = applicableFormats(concept: concept, relations: relations, concepts: concepts);
  final format = formats[pastAnswers % formats.length];
  return switch (format) {
    CardFormat.definition => const CardQuestion(format: CardFormat.definition),
    CardFormat.cloze => CardQuestion(
        format: format,
        cloze: clozeParts(concept.definition, clozeWords(concept.definition, conceptName: concept.name)),
      ),
    CardFormat.comparison =>
      CardQuestion(format: format, partner: comparisonPartners(concept.id, relations, concepts).first),
    CardFormat.relation =>
      CardQuestion(format: format, prerequisites: prerequisitesOf(concept.id, relations, concepts)),
  };
}

/// « de » or « d' » before a name: « distingue RIP d'OSPF », « de Routage ».
String deBefore(String name) =>
    RegExp(r'^[aeiouyàâäéèêëîïôöùûüœæ]', caseSensitive: false, unicode: true).hasMatch(name) ? 'd\'' : 'de ';
