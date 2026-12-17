/// Which Wikipédia article is the student's concept? Pure Dart, no AI: two
/// small scores per article, and a rule short enough to say at the defense.
///
/// 1. **Name match** (0–3): 3 when the title (with or without its
///    parenthesis), or the name the title search matched, *is* the concept's
///    name; 2 when the name is a whole word of the article's first sentence
///    (« Routing Information Protocol (RIP, … ») ; 1 when the concept's name
///    starts with the title (« Passerelle » for « Passerelle par défaut »).
/// 2. **Shared words** (0–5): meaningful words the article (title
///    parenthesis, description, first sentences) shares with what the phone
///    knows of the concept: its course, its definition, the other concepts of
///    the course. Words that start like the concept's own name are left out,
///    or « cellulaires » would make « Cellule (biologie) » look right.
///
/// Then: an article sharing **2 words or more** is about the course. The best
/// of those (name first, then words) is **sure** when its name match is 2 or
/// 3 and it is ahead of the next one (a better name match, or 2 words more).
/// Otherwise the student is asked « Lequel correspond ? »: the broader
/// notions first (name match 1), then the articles about the course, at most
/// 5. Nothing is ever chosen for them in that case.
///
/// The English Wikipédia is only looked at when no French article has a name
/// match; its articles are labelled « en anglais » and are never sure.
library;

import '../../capture/domain/course_suggestion.dart' show foldForMatching;
import 'encyclopedia.dart';

/// What the phone knows about the concept. Only [name] and [courseName] are
/// sent to Wikipédia; the definition and the other concepts stay here.
class ConceptContext {
  const ConceptContext({
    required this.name,
    this.courseName,
    this.definition = '',
    this.otherConcepts = const [],
  });

  final String name;
  final String? courseName;
  final String definition;

  /// The names of the other concepts of the same course.
  final List<String> otherConcepts;

  /// The meaningful words of the course, the definition and the other
  /// concepts, without those that start like the concept's name.
  Set<String> get words {
    final own = meaningfulWords(name);
    final all = {
      ...meaningfulWords(courseName ?? ''),
      ...meaningfulWords(definition),
      for (final other in otherConcepts) ...meaningfulWords(other),
    };
    return {
      for (final word in all)
        if (!own.contains(word) && !own.any((n) => _samePrefix(word, n))) word,
    };
  }
}

/// An article with its two scores.
class RankedArticle {
  const RankedArticle(this.article, {required this.nameMatch, required this.sharedWords});

  final WikiCandidate article;
  final int nameMatch;
  final int sharedWords;

  bool get english => article.language != 'fr';

  @override
  String toString() => '${article.title} (${article.language}, name $nameMatch, words $sharedWords)';
}

/// What to show the student.
sealed class ArticleDecision {
  const ArticleDecision();
}

/// One article stands out: shown at once, with the others behind « Ce n'est pas le bon article ? ».
class SureArticle extends ArticleDecision {
  const SureArticle(this.best, this.others);

  final RankedArticle best;
  final List<RankedArticle> others;
}

/// « Lequel correspond ? »: the student picks (or « Aucun »).
class AskWhich extends ArticleDecision {
  const AskWhich(this.choices);

  final List<RankedArticle> choices;
}

/// No article seems to match.
class NoArticle extends ArticleDecision {
  const NoArticle();
}

/// At most this many choices are offered.
const int maxChoices = 5;

/// True when the English Wikipédia should be asked too: no French article
/// (disambiguation pages and lists left out) has any name match.
bool needsEnglish(ConceptContext concept, List<WikiCandidate> french) =>
    !_usable(french).any((c) => nameMatch(c, concept.name) >= 1);

/// Applies the rule above to the French (and, if asked, English) candidates.
ArticleDecision decideArticle(ConceptContext concept, List<WikiCandidate> candidates) {
  final contextWords = concept.words;
  final ranked = [
    for (final c in _usable(candidates))
      RankedArticle(c, nameMatch: nameMatch(c, concept.name), sharedWords: sharedWords(c, contextWords)),
  ];

  if (contextWords.isEmpty) return _decideWithoutContext(concept, candidates, ranked);

  final aboutTheCourse = _stable([for (final r in ranked) if (r.sharedWords >= 2) r], _byNameThenWords);
  final broader = _stable(
    [for (final r in ranked) if (r.nameMatch == 1 && r.sharedWords >= 1) r],
    (a, b) => b.sharedWords.compareTo(a.sharedWords),
  );
  final rest = _stable(
    [for (final r in aboutTheCourse) if (!broader.contains(r)) r],
    (a, b) => a.sharedWords != b.sharedWords
        ? b.sharedWords.compareTo(a.sharedWords)
        : b.nameMatch.compareTo(a.nameMatch),
  );
  final choices = [...broader, ...rest];

  if (aboutTheCourse.isNotEmpty) {
    final best = aboutTheCourse.first;
    final next = aboutTheCourse.length > 1 ? aboutTheCourse[1] : null;
    final ahead =
        next == null || best.nameMatch > next.nameMatch || best.sharedWords >= next.sharedWords + 2;
    if (!best.english && best.nameMatch >= 2 && ahead) {
      return SureArticle(best, [for (final r in choices) if (r != best) r].take(maxChoices).toList());
    }
  }
  if (choices.isEmpty) return const NoArticle();
  return AskWhich(choices.take(maxChoices).toList());
}

/// Without a course or a definition, the words cannot help: only an article
/// whose title is exactly the name, with no disambiguation page for it, is sure.
ArticleDecision _decideWithoutContext(
  ConceptContext concept,
  List<WikiCandidate> candidates,
  List<RankedArticle> ranked,
) {
  final name = foldForMatching(concept.name);
  final ambiguous = candidates.any((c) => c.disambiguation && _bare(c.title) == name);
  final exact = ranked.where((r) => !r.english && foldForMatching(r.article.title) == name).firstOrNull;
  final named = _stable([for (final r in ranked) if (r.nameMatch >= 1) r], _byNameThenWords);
  if (exact != null && !ambiguous) {
    return SureArticle(exact, [for (final r in named) if (r != exact) r].take(maxChoices).toList());
  }
  if (named.isEmpty) return const NoArticle();
  return AskWhich(named.take(maxChoices).toList());
}

/// Sorted by [compare]; ties keep their order (Wikipédia's), which Dart's `sort` does not promise.
List<T> _stable<T>(List<T> items, int Function(T a, T b) compare) {
  final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])]
    ..sort((a, b) {
      final order = compare(a.$2, b.$2);
      return order != 0 ? order : a.$1.compareTo(b.$1);
    });
  return [for (final pair in indexed) pair.$2];
}

int _byNameThenWords(RankedArticle a, RankedArticle b) =>
    a.nameMatch != b.nameMatch ? b.nameMatch.compareTo(a.nameMatch) : b.sharedWords.compareTo(a.sharedWords);

/// Disambiguation pages, missing pages and lists are never answers.
List<WikiCandidate> _usable(List<WikiCandidate> candidates) => [
      for (final c in candidates)
        if (!c.disambiguation &&
            !RegExp(r'^(liste|list) ').hasMatch(foldForMatching(c.title)) &&
            !foldForMatching(c.description).contains('liste de wikim'))
          c,
    ];

/// 3, 2, 1 or 0: see the library comment.
int nameMatch(WikiCandidate article, String conceptName) {
  final name = foldForMatching(conceptName);
  if (name.isEmpty) return 0;
  final bare = _bare(article.title);
  if (foldForMatching(article.title) == name || bare == name) return 3;
  final matched = article.matchedTitle;
  if (matched != null && foldForMatching(matched) == name) return 3;
  if (' ${foldForMatching(firstSentence(article.extract))} '.contains(' $name ')) return 2;
  if (bare.isNotEmpty && '$name '.startsWith('$bare ')) return 1;
  return 0;
}

/// How many of [contextWords] the article shares (title parenthesis,
/// description, first sentences), at most 5.
int sharedWords(WikiCandidate article, Set<String> contextWords) {
  if (contextWords.isEmpty) return 0;
  final parenthesis = RegExp(r'\(([^)]*)\)').allMatches(article.title).map((m) => m.group(1)).join(' ');
  final articleWords = {
    ...meaningfulWords(parenthesis),
    ...meaningfulWords(article.description),
    ...meaningfulWords(article.extract),
  };
  final shared = contextWords.where(articleWords.contains).length;
  return shared > 5 ? 5 : shared;
}

/// The text up to the first « . », « ! » or « ? » followed by a space.
String firstSentence(String text) {
  final clean = text.trim();
  final end = RegExp(r'[.!?]\s').firstMatch(clean);
  return end == null ? clean : clean.substring(0, end.start + 1);
}

/// Folded words of 3 letters or more, without the most common French and
/// English small words, simple plurals made singular (« réseaux » → « reseau »).
Set<String> meaningfulWords(String text) => {
      for (final word in foldForMatching(text).split(' '))
        if (word.length >= 3 && !_stopWords.contains(word)) _singular(word),
    };

String _singular(String word) =>
    word.length > 4 && (word.endsWith('s') || word.endsWith('x')) ? word.substring(0, word.length - 1) : word;

/// The title without a final parenthesis: « Métrique (routage) » → « metrique ».
String _bare(String title) => foldForMatching(title.replaceFirst(RegExp(r'\s*\([^)]*\)\s*$'), ''));

/// Two words of 5 letters or more that start with the same 5 letters.
bool _samePrefix(String a, String b) => a.length >= 5 && b.length >= 5 && a.substring(0, 5) == b.substring(0, 5);

const _stopWords = {
  'les', 'des', 'une', 'est', 'sont', 'dans', 'pour', 'par', 'sur', 'avec', 'que', 'qui', 'quand', 'aux',
  'autre', 'autres', 'plus', 'pas', 'ses', 'son', 'leur', 'leurs', 'ont', 'cette', 'ces', 'elle', 'elles',
  'ils', 'nous', 'vous', 'tout', 'tous', 'toute', 'toutes', 'entre', 'dont', 'comme', 'mais', 'aussi', 'etre',
  'fait', 'peut', 'chaque', 'the', 'and', 'for', 'with', 'from', 'that', 'this', 'are', 'was', 'were', 'which',
  'its', 'into', 'also', 'used',
};
