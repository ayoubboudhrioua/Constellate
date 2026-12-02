import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/planet_params.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/concept_status_style.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/planet/clay_planet_painter.dart';
import '../domain/galaxy_layout.dart';
import '../domain/orbit_layout.dart';
import '../domain/planet_hit_test.dart';
import '../domain/sky_models.dart';
import 'galaxy_painter.dart';

/// The interactive galaxy map: every course as a system of clay planets.
/// Pinch / pan to explore. Tap a planet → its Planète page; long press → quick
/// review; tap a sun → its course.
///
/// Grew out of the mini_sky snippet's canvas.
class GalaxyCanvas extends StatefulWidget {
  const GalaxyCanvas({
    super.key,
    required this.systems,
    required this.relations,
    required this.onPlanetTap,
    required this.onPlanetLongPress,
    required this.onStarTap,
    required this.recenterSignal,
    this.topPadding = 0,
    this.bottomPadding = 0,
    this.planetSize = 40,
  });

  final List<SkySystem> systems;
  final List<ConceptRelation> relations;
  final ValueChanged<String> onPlanetTap;
  final ValueChanged<String> onPlanetLongPress;
  final ValueChanged<String> onStarTap;

  /// Each time this notifies, the view goes back to the start.
  final Listenable recenterSignal;

  /// Room left at the top / bottom of the map for the floating controls.
  final double topPadding;
  final double bottomPadding;
  final double planetSize;

  @override
  State<GalaxyCanvas> createState() => _GalaxyCanvasState();
}

class _GalaxyCanvasState extends State<GalaxyCanvas> with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();

  /// Idle drift: a 6 s loop moving planets by at most 2 dp (never when
  /// animations are reduced).
  late final AnimationController _drift =
      AnimationController(vsync: this, duration: Motion.planetDrift);

  @override
  void initState() {
    super.initState();
    widget.recenterSignal.addListener(_recenter);
  }

  @override
  void didUpdateWidget(GalaxyCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recenterSignal != widget.recenterSignal) {
      oldWidget.recenterSignal.removeListener(_recenter);
      widget.recenterSignal.addListener(_recenter);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
      _drift.value = 0;
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    widget.recenterSignal.removeListener(_recenter);
    _drift.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _recenter() => _transform.value = Matrix4.identity();

  double get _hitRadius =>
      max(widget.planetSize / 2 * ClayPlanetPainter.bodyScale, Sizes.minTapTarget / 2);

  /// Which concept (or else which course star) is under the finger.
  ({String? conceptId, String? courseId}) _hit(Offset point, GalaxyLayout layout) {
    for (final system in layout.systems) {
      final id = hitTestPlanet(system.planets, x: point.dx, y: point.dy, hitRadius: _hitRadius);
      if (id != null) return (conceptId: id, courseId: null);
    }
    for (final system in layout.systems) {
      final d = (point - Offset(system.centerX, system.centerY)).distance;
      if (d <= max(widget.planetSize * 0.6, Sizes.minTapTarget / 2)) {
        return (conceptId: null, courseId: system.system.id);
      }
    }
    return (conceptId: null, courseId: null);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final serifItalicStyle = serifItalic(textTheme.titleLarge);

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = layoutGalaxy(
          widget.systems,
          width: constraints.maxWidth,
          planetSize: widget.planetSize,
          topPadding: widget.topPadding,
          bottomPadding: widget.bottomPadding,
        );
        final height = max(layout.height, constraints.maxHeight);

        return InteractiveViewer(
          transformationController: _transform,
          constrained: false, // the map can be taller than the screen
          minScale: 0.5,
          maxScale: 2.5,
          boundaryMargin: const EdgeInsets.all(80),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Screen readers use each planet's and star's own action instead.
            excludeFromSemantics: true,
            onTapUp: (details) {
              final hit = _hit(details.localPosition, layout);
              if (hit.conceptId != null) widget.onPlanetTap(hit.conceptId!);
              if (hit.courseId != null) widget.onStarTap(hit.courseId!);
            },
            onLongPressStart: (details) {
              final hit = _hit(details.localPosition, layout);
              if (hit.conceptId != null) widget.onPlanetLongPress(hit.conceptId!);
            },
            child: SizedBox(
              width: constraints.maxWidth,
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: GalaxyPainter(
                          layout: layout,
                          relations: widget.relations,
                          planetSize: widget.planetSize,
                          orbitColor: palette.orbit,
                          courseNameStyle: serifItalicStyle.copyWith(fontSize: 18, color: palette.text),
                          planetNameStyle: serifItalicStyle.copyWith(fontSize: 13, color: palette.text),
                          noteStyle: (textTheme.labelSmall ?? const TextStyle())
                              .copyWith(fontSize: 10, color: palette.textMuted),
                        ),
                      ),
                    ),
                  ),
                  for (final system in layout.systems) ..._starSemantics(system),
                  for (final system in layout.systems)
                    for (final concept in system.system.concepts)
                      if (system.planets[concept.id] != null)
                        _planet(context, concept, system.planets[concept.id]!),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// An invisible button on each sun, so TalkBack can open the course.
  List<Widget> _starSemantics(SystemPlacement system) {
    final size = max(widget.planetSize * 1.2, Sizes.minTapTarget);
    final count = system.system.concepts.length;
    return [
      Positioned(
        left: system.centerX - size / 2,
        top: system.centerY - size / 2,
        width: size,
        height: size,
        child: Semantics(
          label: 'Cours ${system.system.name}, $count planète${count >= 2 ? 's' : ''}',
          button: true,
          excludeSemantics: true,
          onTap: () => widget.onStarTap(system.system.id),
          child: const SizedBox.expand(),
        ),
      ),
    ];
  }

  Widget _planet(BuildContext context, SkyConcept concept, PlanetPlacement placement) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final size = widget.planetSize;
    // The semantics box is at least 48 dp, like the finger hit test; the planet
    // is drawn centered inside it at its own size.
    final box = max(size, Sizes.minTapTarget);
    final params = PlanetParams.fromId(concept.id);
    // Each planet drifts on its own phase (from its seed), so they don't move together.
    final phase = (params.speckleSeed % 628) / 100;

    final planet = Semantics(
      label: '${concept.name}, ${concept.status.label}',
      hint: 'Appui long pour réviser',
      button: true,
      excludeSemantics: true,
      onTap: () => widget.onPlanetTap(concept.id),
      onLongPress: () => widget.onPlanetLongPress(concept.id),
      // Fingers are handled by the map's own hit test, not by each planet.
      child: IgnorePointer(
        // Each planet is cached as its own layer: panning doesn't repaint it.
        child: RepaintBoundary(
          child: Center(
            child: ClayPlanet(params: params, status: concept.status, size: size),
          ),
        ),
      ),
    );

    return Positioned(
      left: placement.x - box / 2,
      top: placement.y - box / 2,
      width: box,
      height: box,
      child: reduceMotion
          ? planet
          : AnimatedBuilder(
              animation: _drift,
              builder: (context, child) {
                final t = _drift.value * 2 * pi + phase;
                return Transform.translate(
                  offset: Offset(cos(t), sin(t)) * Motion.planetDriftMax,
                  child: child,
                );
              },
              child: planet,
            ),
    );
  }
}
