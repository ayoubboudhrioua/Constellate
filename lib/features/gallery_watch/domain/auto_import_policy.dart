/// Step C: what to do with a photo once ML Kit has read it, on top of the
/// unchanged `sortDocument` of « Import intelligent ».
///
/// Pure Dart, deterministic, no AI. The rules, in this order (the first that
/// applies wins):
/// 1. Almost no text → ignore (a selfie, a landscape, a meme with two words).
/// 2. `sortDocument` says « personal » → ignore.
/// 3. A screenshot with 2 or more chat words → ignore: it is a conversation,
///    even if it names a course word (`sortDocument` calls any text with a course
///    match « course », so this rule is what keeps a chat about OSPF out).
/// 4. No notion spotted → ignore: there would be nothing to add.
/// 5. Clear course (score ≥ 2) + enough strong notions (2, or 3 for a
///    screenshot) + no chat word at all → add automatically.
/// 6. Anything else that looks like course material → « À vérifier », with the
///    first missing condition as the reason.
library;

import '../../capture/domain/concept_spotter.dart';
import '../../capture/domain/course_suggestion.dart';
import '../../capture/domain/document_sorter.dart';

/// A course is « clearly » recognized from 2 points: one word of its name, or
/// two of its concepts. One known concept alone is too thin to file a photo
/// without asking.
const int minAutoCourseScore = 2;

/// Two strong notions make a photo of the board worth filing on its own.
const int minAutoConcepts = 2;

/// Screenshots need one more: chats, memes and social posts are screenshots
/// too, and a slide has several notions anyway.
const int minAutoConceptsScreenshot = 3;

/// From this many chat words (« slt », « tkt », « ce soir »…), a screenshot is a
/// conversation. One alone can be on a slide (« message », « vu »…), so it only
/// stops the automatic add.
const int chatWordsForConversation = 2;

enum AutoImportDecision {
  /// Surely course material, in a clearly recognized course.
  autoAdd,

  /// Looks like course material, but one condition is missing: the student checks.
  ask,

  /// Personal, or no text: only its gallery id and this verdict are kept.
  ignore,
}

/// The verdict for one photo, with its reason in French for the inbox.
class AutoImportVerdict {
  const AutoImportVerdict({
    required this.decision,
    required this.reason,
    this.courseId,
    this.courseIsClear = false,
    this.concepts = const [],
  });

  final AutoImportDecision decision;

  /// « 3 notions de Réseaux IP repérées », « Peu de texte : photo personnelle ? ».
  final String reason;

  /// The recognized course (null when none stands out).
  final String? courseId;

  /// The course passed the « clear » bar: in « À vérifier », the photo then starts checked.
  final bool courseIsClear;

  /// The strong notions that would become planets (empty when ignored).
  final List<SpottedConcept> concepts;
}

/// Decides for the [lines] ML Kit read on one photo.
AutoImportVerdict decideAutoImport(
  List<String> lines, {
  required bool isScreenshot,
  List<CourseVocabulary> courses = const [],
}) {
  final text = lines.join('\n');
  final sorted = sortDocument([lines], courses: courses);
  final chatWords = countChatWords(text);
  AutoImportVerdict ignore(String reason) => AutoImportVerdict(decision: AutoImportDecision.ignore, reason: reason);

  // 1–4: not course material, or nothing to add.
  if (countLetters(text) < minCourseLetters) return ignore('Peu de texte : photo personnelle ?');
  if (sorted.kind == DocumentKind.personal) {
    return ignore(chatWords >= chatWordsForConversation
        ? 'Ressemble à une conversation.'
        : 'Pas de notion de cours repérée : photo personnelle ?');
  }
  if (isScreenshot && chatWords >= chatWordsForConversation) return ignore('Capture d\'une conversation.');
  final concepts = sorted.likelyConcepts;
  if (concepts.isEmpty) return ignore('Aucune notion de cours repérée.');

  // 5: every condition for filing it without asking.
  final match = sorted.match;
  final courseName = courses.where((c) => c.id == match?.courseId).firstOrNull?.name;
  final needed = isScreenshot ? minAutoConceptsScreenshot : minAutoConcepts;
  final clearCourse = match != null && match.score >= minAutoCourseScore && courseName != null;
  final n = concepts.length;
  final notions = '$n notion${n >= 2 ? 's' : ''}';
  if (clearCourse && n >= needed && chatWords == 0) {
    return AutoImportVerdict(
      decision: AutoImportDecision.autoAdd,
      reason: '$notions de $courseName repérée${n >= 2 ? 's' : ''}.',
      courseId: match.courseId,
      courseIsClear: true,
      concepts: concepts,
    );
  }

  // 6: « À vérifier », with the first missing condition.
  final String reason;
  if (match == null || courseName == null) {
    reason = '$notions repérée${n >= 2 ? 's' : ''}, cours pas reconnu : choisis-le.';
  } else if (!clearCourse) {
    reason = 'Un seul indice pour $courseName : vérifie le cours.';
  } else if (n < needed) {
    reason = isScreenshot
        ? 'Capture d\'écran avec seulement $notions : vérifie.'
        : 'Une seule notion repérée : vérifie.';
  } else {
    reason = 'Des mots de conversation : vérifie.';
  }
  return AutoImportVerdict(
    decision: AutoImportDecision.ask,
    reason: reason,
    courseId: match?.courseId,
    courseIsClear: clearCourse,
    concepts: concepts,
  );
}
