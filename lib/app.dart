import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/theme.dart';

/// The root widget: provides the app-wide objects (settings, repositories) to
/// every screen, then hands navigation to go_router.
class ConstellateApp extends StatefulWidget {
  const ConstellateApp({
    super.key,
    required this.settings,
    this.providers = const [],
    this.initialLocation = Routes.galaxy,
    this.routeRequests,
  });

  final AppSettings settings;

  /// Repositories and other app-wide objects (see main.dart).
  final List<SingleChildWidget> providers;

  /// Tests can start on any route.
  final String initialLocation;

  /// Routes to open from outside the widget tree (a tapped reminder, the
  /// home-screen widget, files shared from another app): set a route, the app
  /// pushes it. Until the onboarding is done the request waits, then opens
  /// above the screen the onboarding leads to.
  final ValueNotifier<String?>? routeRequests;

  @override
  State<ConstellateApp> createState() => _ConstellateAppState();
}

class _ConstellateAppState extends State<ConstellateApp> {
  late final GoRouter _router = createRouter(
    widget.settings,
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    widget.routeRequests?.addListener(_openRequestedRoute);
    // The router changes location when the onboarding ends: a waiting request opens then.
    _router.routerDelegate.addListener(_openWaitingRoute);
    // A request made before the app was built (files shared at launch).
    WidgetsBinding.instance.addPostFrameCallback((_) => _openRequestedRoute());
  }

  void _openRequestedRoute() {
    final route = widget.routeRequests?.value;
    if (route == null) return;
    // Onboarding first: its redirect would send the route back to /onboarding.
    if (!widget.settings.onboardingDone || _atOnboarding) return;
    widget.routeRequests!.value = null;
    _router.push(route);
  }

  /// Called while the router notifies: the push waits for the end of that turn.
  void _openWaitingRoute() {
    if (widget.routeRequests?.value == null) return;
    scheduleMicrotask(() {
      if (mounted) _openRequestedRoute();
    });
  }

  bool get _atOnboarding => _router.routerDelegate.currentConfiguration.uri.path == Routes.onboarding;

  @override
  void dispose() {
    widget.routeRequests?.removeListener(_openRequestedRoute);
    _router.routerDelegate.removeListener(_openWaitingRoute);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSettings>.value(value: widget.settings),
        ...widget.providers,
      ],
      // Rebuilt when the settings change: Plan / Galaxie switches the whole app.
      child: ListenableBuilder(
        listenable: widget.settings,
        builder: (context, _) => MaterialApp.router(
          title: 'Constellate',
          debugShowCheckedModeBanner: false,
          theme: buildConstellateTheme(appearance: widget.settings.appearance),
          routerConfig: _router,
          // French for Flutter's own texts too (back tooltips, dialogs, copy/paste menu).
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => _ReduceMotion(child: child!),
        ),
      ),
    );
  }
}

/// Applies « Réduire les animations » from Réglages on top of the OS setting:
/// every widget that checks MediaQuery.disableAnimationsOf(context) then stays still.
class _ReduceMotion extends StatelessWidget {
  const _ReduceMotion({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceInApp = context.watch<AppSettings>().reduceMotion;
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: media.disableAnimations || reduceInApp,
      ),
      child: child,
    );
  }
}
