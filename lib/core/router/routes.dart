/// Every route of the app (design brief, « Navigation »). Use these instead of
/// writing paths by hand: `context.go(Routes.today)`, `context.push(Routes.concept(id))`.
abstract final class Routes {
  static const String onboarding = '/onboarding';
  static const String today = '/today';
  static const String sky = '/sky';
  static const String library = '/library';
  static const String settings = '/settings';
  static const String review = '/review';
  static const String captureOcr = '/capture/ocr';

  /// The constellation of one course.
  static String skyCourse(String courseId) => '$sky/$courseId';

  static String concept(String conceptId) => '/concept/$conceptId';

  /// « Réviser maintenant »: a session with only this concept.
  static String reviewConcept(String conceptId) => '$review?conceptId=$conceptId';
}
