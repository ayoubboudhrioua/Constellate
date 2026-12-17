import 'package:constellate/app.dart';
import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/concept_detail/data/drift_relation_repository.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_source.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/onboarding/domain/demo_seeder.dart';
import 'package:constellate/features/reminders/domain/reminder_notifier.dart';
import 'package:constellate/features/reminders/domain/reminder_plan.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:constellate/features/sky/domain/heading_source.dart';
import 'package:constellate/features/wikipedia/domain/encyclopedia.dart';
import 'package:constellate/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'fake_gallery_source.dart';
import 'test_database.dart';

/// Tests never reach the real Wikipédia: by default it is « not reachable ».
class OfflineEncyclopedia implements Encyclopedia {
  const OfflineEncyclopedia();

  @override
  Future<List<WikiCandidate>> candidates(String name, {String? courseName, String language = 'fr'}) async =>
      throw const EncyclopediaUnavailable('test');

  @override
  Future<WikiSummary?> summary(WikiArticleRef article) async => throw const EncyclopediaUnavailable('test');

  @override
  Future<List<WikiArticleRef>> related(WikiArticleRef article, {int limit = 8}) async =>
      throw const EncyclopediaUnavailable('test');
}

/// A phone without a compass: emits nothing. The default in screen tests (the
/// real sensor plugin does not exist on the test machine).
class NoCompass implements HeadingSource {
  const NoCompass();

  @override
  Stream<double> watchHeading() => const Stream.empty();
}

/// Notifications without the phone: records what was asked. The default in
/// screen tests; [allow] says what the student answers to the permission.
class FakeReminders implements ReminderNotifier {
  FakeReminders({this.allow = true});

  bool allow;
  int permissionRequests = 0;
  List<PlannedReminder>? planned;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allow;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> plan) async => planned = plan;
}

/// The fixed "now" of screen tests: Wednesday 2 December 2026, 10:00.
final DateTime testNow = DateTime(2026, 12, 2, 10);

/// Fills [db] with the two demo courses, as « Explorer un cours démo » does.
Future<void> seedDemo(AppDatabase db, {DateTime? now}) => DemoSeeder(
      concepts: DriftConceptRepository(db),
      courses: DriftCourseRepository(db, now: () => now ?? testNow),
      relations: DriftRelationRepository(db, now: () => now ?? testNow),
      reviews: DriftReviewRepository(db),
      sources: DriftSourceRepository(db, now: () => now ?? testNow),
      now: () => now ?? testNow,
    ).seed();

/// Starts the whole app (real router, real theme, real repositories) on an
/// in-memory database at [location], with the clock frozen at [testNow].
///
/// [seed] fills the database before the app starts; [overrides] replace
/// providers (e.g. a repository that fails, to test error states).
/// [reduceMotion] turns « Réduire les animations » on: needed on the Sky, whose
/// idle drift never ends (pumpAndSettle would wait forever).
/// [gallery] is the phone's gallery: a [FakeGallerySource] by default, and
/// « Photos de cours automatiques » stays off unless [settings] turn it on.
/// [recognizer] replaces ML Kit for the gallery watcher (and Capture).
Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  String location = Routes.galaxy,
  Future<void> Function(AppDatabase db)? seed,
  bool onboarded = true,
  bool reduceMotion = false,
  AppSettings? settings,
  List<SingleChildWidget> overrides = const [],
  ValueNotifier<String?>? routeRequests,
  GallerySource? gallery,
  TextRecognitionService? recognizer,
}) async {
  // A real phone screen (412 × 915 dp), not the default 800 × 600 test window.
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // French dates, as main() does.
  Intl.defaultLocale = 'fr_FR';
  await initializeDateFormatting('fr_FR');

  final db = newTestDatabase();
  // Database work before the app starts runs on the real clock (runAsync).
  if (seed != null) await tester.runAsync(() => seed(db));

  await tester.pumpWidget(ConstellateApp(
    settings: settings ??
        await AppSettings.load(InMemorySettingsStore({
          'onboardingDone': '$onboarded',
          'reduceMotion': '$reduceMotion',
        })),
    providers: [
      ...buildProviders(db, now: () => testNow, gallery: gallery ?? FakeGallerySource(), recognizer: recognizer),
      Provider<HeadingSource>.value(value: const NoCompass()),
      Provider<Encyclopedia>.value(value: const OfflineEncyclopedia()),
      Provider<ReminderNotifier>.value(value: FakeReminders()),
      ...overrides,
    ],
    initialLocation: location,
    routeRequests: routeRequests,
  ));
  await tester.pumpAndSettle();

  addTearDown(() async {
    // Remove the app first so its database streams are cancelled, then close.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
  return db;
}

/// The main list of the current screen (not the search field's own scrollable).
Finder get listScrollable =>
    find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;

/// Scrolls the main list until [finder] is built, then brings it fully on screen
/// (scrollUntilVisible alone can stop while the item is still below the screen).
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: listScrollable);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
