/// Every route of the app (design deck, slide 12 « Arborescence »). Use these
/// instead of writing paths by hand: `context.go(Routes.galaxy)`.
abstract final class Routes {
  static const String onboarding = '/onboarding';

  // The 4 tabs (the « + » in the middle is not a tab: it opens Capture).
  static const String galaxy = '/galaxie';
  static const String today = '/liste';
  static const String library = '/library';
  static const String settings = '/settings';

  // Full-screen routes (no tab bar).
  static const String review = '/review';
  static const String captureOcr = '/capture/ocr';
  static const String captureBatch = '/capture/batch'; // « Import intelligent »
  static const String captureGallery = '/capture/gallery'; // « Photos de cours automatiques »
  static const String captureShared = '/capture/shared'; // « Partager vers Constellate »
  static const String captureRecovered = '/capture/recovered'; // a camera photo lost while the app was stopped
  static const String skyMode = '/mode-ciel';

  /// « Cours · étoile »: one course and its planets.
  static String course(String courseId) => '/course/$courseId';

  /// « Planète »: one concept.
  static String concept(String conceptId) => '/concept/$conceptId';

  /// « Réviser maintenant »: a session with only this concept.
  static String reviewConcept(String conceptId) => '$review?conceptId=$conceptId';

  /// « Réviser Réseaux · 4 min »: a session with the due concepts of one course.
  static String reviewCourse(String courseId) => '$review?courseId=$courseId';

  /// « Révision d'examen »: every concept of one course (« Mode examen »).
  static String reviewExam(String courseId) => '$review?courseId=$courseId&exam=1';
}
