import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/clay_button.dart';
import '../../../core/ui/status_message.dart';
import '../domain/compass.dart';
import '../domain/galaxy_layout.dart';
import '../domain/heading_source.dart';
import 'galaxy_view_model.dart';
import 'sky_mode_controller.dart';

/// « Mode Ciel »: lift the phone and look around; each course is a
/// constellation at its own place on the horizon. An arrow shows where the most
/// urgent concept is; « Viser le plus prioritaire » turns the view to it, then
/// « Réviser X » opens its review.
///
/// Always in the dark Galaxie look, whatever the app's theme: it is the night sky.
class SkyModeScreen extends StatelessWidget {
  const SkyModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => GalaxyViewModel(
            courses: context.read(),
            relations: context.read(),
            reviews: context.read(),
            now: context.read<Clock>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => SkyModeController(context.read<HeadingSource>()),
        ),
      ],
      child: Theme(
        data: buildConstellateTheme(appearance: Appearance.galaxie),
        child: const _SkyModeView(),
      ),
    );
  }
}

/// How wide the view is, in degrees of horizon (a phone camera sees about this much).
const double fieldOfView = 70;

/// Within this angle of the centre, the target counts as « visé ».
const double aimTolerance = 12;

class _SkyModeView extends StatelessWidget {
  const _SkyModeView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalaxyViewModel>();
    final compass = context.watch<SkyModeController>();
    if (vm.error != null) {
      return const AppScaffold(
        leading: HeaderLeading.close,
        body: StatusMessage.error(message: 'Impossible de charger ton ciel.'),
      );
    }
    if (vm.isLoading) {
      return const AppScaffold(leading: HeaderLeading.close, body: Center(child: CircularProgressIndicator()));
    }
    final systems = vm.systems;
    if (systems.isEmpty) {
      return const AppScaffold(
        leading: HeaderLeading.close,
        body: StatusMessage(icon: Icons.blur_circular, message: 'Ta galaxie est vide.\nAllume une étoile d\'abord.'),
      );
    }

    final bearings = courseBearings(systems.length);
    final target = vm.mostUrgent;
    final targetIndex = target == null ? -1 : systems.indexWhere((s) => s.id == target.systemId);
    final targetDelta = targetIndex < 0 ? null : angleDelta(compass.heading, bearings[targetIndex]);
    final aimed = targetDelta != null && targetDelta.abs() <= aimTolerance;
    final textTheme = Theme.of(context).textTheme;

    final Widget button;
    if (target == null || targetDelta == null) {
      button = const ClayButton(label: 'Rien à revoir', expand: true, onPressed: null);
    } else if (aimed) {
      button = ClayButton(
        label: 'Réviser ${target.conceptName}',
        expand: true,
        onPressed: () => context.push(Routes.reviewConcept(target.conceptId)),
      );
    } else {
      button = ClayButton(
        label: 'Viser le plus prioritaire',
        expand: true,
        onPressed: () => compass.aimAt(bearings[targetIndex]),
      );
    }

    return AppScaffold(
      leading: HeaderLeading.close,
      body: Column(
        children: [
          _HeadingPill(heading: compass.heading),
          const SizedBox(height: Spacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.screen),
            child: Text(
              compass.state == CompassState.unavailable
                  ? 'Pas de boussole sur ce téléphone : fais glisser le ciel avec le doigt.'
                  : 'Lève le téléphone : tes cours sont des constellations.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => _Sky(
                size: constraints.biggest,
                systems: systems,
                bearings: bearings,
                heading: compass.heading,
                targetSystemId: target?.systemId,
                targetName: target?.conceptName,
                targetDelta: targetDelta,
                aimed: aimed,
                onDrag: compass.turnBy,
              ),
            ),
          ),
        ],
      ),
      bottom: button,
    );
  }
}

/// « Sud-Est · 150° ».
class _HeadingPill extends StatelessWidget {
  const _HeadingPill({required this.heading});

  final double heading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final degrees = heading.round() % 360;
    final name = cardinalName(heading);
    return Semantics(
      label: 'Direction : $name, $degrees degrés',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
        decoration: BoxDecoration(
          color: palette.surfaceStrong,
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: -heading * pi / 180, // the needle keeps pointing north
              child: const Icon(Icons.navigation, size: 16, color: Brand.soleil),
            ),
            const SizedBox(width: Spacing.sm),
            Text('$name · $degrees°', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _Sky extends StatelessWidget {
  const _Sky({
    required this.size,
    required this.systems,
    required this.bearings,
    required this.heading,
    required this.targetSystemId,
    required this.targetName,
    required this.targetDelta,
    required this.aimed,
    required this.onDrag,
  });

  final Size size;
  final List<SkySystem> systems;
  final List<double> bearings;
  final double heading;
  final String? targetSystemId;
  final String? targetName;
  final double? targetDelta;
  final bool aimed;
  final ValueChanged<double> onDrag;

  static const double _boxWidth = 170;
  static const double _boxHeight = 150;

  /// Each course keeps its own height in the sky (from its id, like planets).
  double _yOf(String id) {
    final seed = PlanetParams.fromId(id).speckleSeed % 1000 / 1000;
    return size.height * (0.22 + 0.3 * seed);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final degreesPerDp = fieldOfView / size.width;
    final children = <Widget>[];

    for (final (i, system) in systems.indexed) {
      final delta = angleDelta(heading, bearings[i]);
      final x = size.width / 2 + delta / degreesPerDp;
      if (x < -_boxWidth || x > size.width + _boxWidth) continue; // behind you
      final isTarget = system.id == targetSystemId;
      final count = system.concepts.length;
      children.add(Positioned(
        left: x - _boxWidth / 2,
        top: _yOf(system.id) - _boxHeight / 2,
        width: _boxWidth,
        height: _boxHeight,
        child: Semantics(
          container: true, // one node per constellation, not merged into the sky
          label: 'Cours ${system.name}, $count planète${count >= 2 ? 's' : ''}, '
              'vers le ${cardinalName(bearings[i])}',
          excludeSemantics: true,
          child: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _ConstellationPainter(system: system, highlighted: isTarget && aimed),
                ),
              ),
              Text(
                system.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: serifItalic(textTheme.bodyLarge),
              ),
            ],
          ),
        ),
      ));
    }

    // The guide: an arrow on the side to turn to, or « X est là » once aimed.
    final delta = targetDelta;
    final name = targetName;
    final targetIndex = systems.indexWhere((s) => s.id == targetSystemId);
    if (delta != null && name != null && targetIndex >= 0) {
      final y = _yOf(systems[targetIndex].id);
      if (aimed) {
        children.add(Positioned(
          left: 0,
          right: 0,
          top: y + _boxHeight / 2 + Spacing.xs,
          child: Text(
            '$name est là',
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(color: Brand.soleil),
          ),
        ));
      } else {
        final right = delta > 0;
        children.add(Positioned(
          left: right ? null : Spacing.screen,
          right: right ? Spacing.screen : null,
          top: y.clamp(0, size.height - 48),
          child: _Guide(name: name, right: right),
        ));
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Drag the sky with a finger: right to look left, like a photo sphere.
      onHorizontalDragUpdate: (d) => onDrag(-d.delta.dx * degreesPerDp),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // The horizon: a darker ground under a faint line, as in the mockup.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: size.height * 0.22,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Brand.navy.withValues(alpha: 0.55), Brand.navy.withValues(alpha: 0.85)],
                ),
                border: Border(top: BorderSide(color: Brand.white.withValues(alpha: 0.18))),
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// « ← Modèle OSI par ici ».
class _Guide extends StatelessWidget {
  const _Guide({required this.name, required this.right});

  final String name;
  final bool right;

  @override
  Widget build(BuildContext context) {
    final arrow = Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(color: Brand.soleil, shape: BoxShape.circle),
      child: Icon(right ? Icons.arrow_forward : Icons.arrow_back, color: Brand.navy, size: 20),
    );
    final label = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Text(
        '$name par ici',
        maxLines: 2,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Brand.soleil),
      ),
    );
    return Semantics(
      container: true,
      label: '$name : tourne-toi vers la ${right ? 'droite' : 'gauche'}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: right
            ? [label, const SizedBox(width: Spacing.sm), arrow]
            : [arrow, const SizedBox(width: Spacing.sm), label],
      ),
    );
  }
}

/// A course as a constellation: its sun (yellow) and its planets as small
/// stars joined by thin lines. Due planets are pink, like their pills.
class _ConstellationPainter extends CustomPainter {
  _ConstellationPainter({required this.system, required this.highlighted});

  final SkySystem system;
  final bool highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = min(size.width, size.height) / 2 - 8;
    // Planets are spread evenly around the sun, each nudged by its id's seed:
    // every course has its own shape, the same at every visit, never a clump.
    final concepts = [...system.concepts]..sort((a, b) => a.id.compareTo(b.id));
    final turn = PlanetParams.fromId(system.id).speckleSeed % 360 * pi / 180;
    final points = [
      for (final (k, concept) in concepts.indexed)
        () {
          final seed = PlanetParams.fromId(concept.id).speckleSeed;
          final jitter = ((seed % 41) - 20) * pi / 180; // ±20°
          final angle = turn + 2 * pi * k / concepts.length + jitter;
          final radius = maxRadius * (0.5 + 0.5 * ((seed ~/ 41) % 100) / 100);
          return (concept, center + Offset(cos(angle), sin(angle)) * radius);
        }(),
    ];

    final line = Paint()
      ..color = Brand.white.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    if (points.isNotEmpty) canvas.drawLine(center, points.first.$2, line);
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1].$2, points[i].$2, line);
    }

    if (highlighted) {
      canvas.drawCircle(center, maxRadius + 4, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Brand.soleil.withValues(alpha: 0.8));
    }
    canvas.drawCircle(center, 10, Paint()
      ..color = Brand.soleil.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(center, 6, Paint()..color = Brand.soleil);
    for (final (concept, point) in points) {
      canvas.drawCircle(point, 3.5, Paint()..color = concept.isDue ? Brand.roseOubli : Brand.glace);
    }
  }

  @override
  bool shouldRepaint(_ConstellationPainter oldDelegate) =>
      oldDelegate.system != system || oldDelegate.highlighted != highlighted;
}
