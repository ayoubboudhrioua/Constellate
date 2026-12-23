import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/capture/presentation/batch_import_screen.dart';
import '../../features/capture/presentation/capture_flow.dart';
import '../../features/capture/presentation/capture_sheet.dart';
import '../../features/capture/presentation/ocr_screen.dart';
import '../../features/capture/presentation/recovered_photo_screen.dart';
import '../../features/capture/presentation/shared_import_screen.dart';
import '../../features/concept_detail/presentation/concept_detail_screen.dart';
import '../../features/gallery_watch/presentation/gallery_inbox_screen.dart';
import '../../features/gallery_watch/presentation/gallery_watch_host.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/review/presentation/review_session_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/sky/presentation/course_screen.dart';
import '../../features/sky/presentation/galaxy_screen.dart';
import '../../features/sky/presentation/sky_mode_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../settings/app_settings.dart';
import 'app_shell.dart';
import 'routes.dart';

// The router is the one place in core/ that imports feature screens: it is
// where the app is put together (see "Project structure" in README.md).

/// Builds the app's router.
///
/// - The 4 tabs live in a StatefulShellRoute: each tab keeps its own history
///   while you switch tabs, and the bottom bar stays visible.
/// - Course, concept, review, capture and Mode Ciel are full-screen routes above the shell.
/// - Until onboarding is done, every location redirects to /onboarding.
GoRouter createRouter(AppSettings settings, {String initialLocation = Routes.galaxy}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: settings, // re-run redirect when onboardingDone changes
    redirect: (context, state) {
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      if (!settings.onboardingDone) return atOnboarding ? null : Routes.onboarding;
      if (atOnboarding) return Routes.galaxy;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          onCapture: () => _openCapture(context),
          // « Photos de cours automatiques »: scans on start / resume, banner on Galaxie and Liste.
          overlay: GalleryWatchHost(showBanner: navigationShell.currentIndex <= 1),
        ),
        // Galaxie · Liste · [+] · Bibliothèque · Réglages
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.galaxy,
              builder: (context, state) => const GalaxyScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.today,
              builder: (context, state) => const TodayScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.library,
              builder: (context, state) => const LibraryScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, state) => const SettingsScreen(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/course/:id',
        builder: (context, state) => CourseScreen(courseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/concept/:id',
        builder: (context, state) =>
            ConceptDetailScreen(conceptId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.review,
        builder: (context, state) => ReviewSessionScreen(
          conceptId: state.uri.queryParameters['conceptId'],
          courseId: state.uri.queryParameters['courseId'],
          exam: state.uri.queryParameters['exam'] == '1',
        ),
      ),
      GoRoute(
        path: Routes.captureOcr,
        builder: (context, state) => OcrScreen(input: state.extra as CaptureInput?),
      ),
      GoRoute(
        path: Routes.captureGallery,
        builder: (context, state) => const GalleryInboxScreen(),
      ),
      GoRoute(
        path: Routes.captureBatch,
        builder: (context, state) => BatchImportScreen(paths: state.extra as List<String>? ?? const []),
      ),
      GoRoute(
        path: Routes.captureShared,
        builder: (context, state) => const SharedImportScreen(),
      ),
      GoRoute(
        path: Routes.captureRecovered,
        builder: (context, state) => const RecoveredPhotoScreen(),
      ),
      GoRoute(
        path: Routes.skyMode,
        builder: (context, state) => const SkyModeScreen(),
      ),
    ],
  );
}

/// The centre « + »: the Capture sheet, then the chosen way to add a concept.
Future<void> _openCapture(BuildContext context) async {
  final choice = await showCaptureSheet(context);
  if (choice == null || !context.mounted) return;
  await startCapture(context, choice);
}
