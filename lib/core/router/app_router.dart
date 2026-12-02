import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/capture/presentation/capture_flow.dart';
import '../../features/capture/presentation/capture_sheet.dart';
import '../../features/capture/presentation/ocr_screen.dart';
import '../../features/concept_detail/presentation/concept_detail_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/review/presentation/review_session_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/sky/presentation/sky_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../settings/app_settings.dart';
import 'app_shell.dart';
import 'routes.dart';

// The router is the one place in core/ that imports feature screens: it is
// where the app is put together (see "Folder layout" in CLAUDE.md).

/// Builds the app's router.
///
/// - The 4 tabs live in a StatefulShellRoute: each tab keeps its own history
///   while you switch tabs, and the bottom bar stays visible.
/// - Concept detail, review and OCR are full-screen routes above the shell.
/// - Until onboarding is done, every location redirects to /onboarding.
GoRouter createRouter(AppSettings settings, {String initialLocation = Routes.today}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: settings, // re-run redirect when onboardingDone changes
    redirect: (context, state) {
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      if (!settings.onboardingDone) return atOnboarding ? null : Routes.onboarding;
      if (atOnboarding) return Routes.today;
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
        ),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.today,
              builder: (context, state) => const TodayScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.sky,
              builder: (context, state) => const SkyScreen(),
              routes: [
                GoRoute(
                  path: ':courseId',
                  builder: (context, state) =>
                      SkyScreen(courseId: state.pathParameters['courseId']),
                ),
              ],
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
        path: '/concept/:id',
        builder: (context, state) =>
            ConceptDetailScreen(conceptId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.review,
        builder: (context, state) =>
            ReviewSessionScreen(conceptId: state.uri.queryParameters['conceptId']),
      ),
      GoRoute(
        path: Routes.captureOcr,
        builder: (context, state) => OcrScreen(imagePath: state.extra as String?),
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
