import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/domain/planet_params.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/concept_status_style.dart';
import '../../../core/ui/planet/clay_planet.dart';
import '../../../core/ui/planet/clay_planet_painter.dart';
import '../domain/orbit_layout.dart';
import '../domain/planet_hit_test.dart';
import '../domain/sky_models.dart';
import 'sky_painter.dart';

/// Sizes and positions of one constellation for one screen size.
class _SkyGeometry {
  _SkyGeometry(SkyCourse course, this.viewport) {
    final shortest = viewport.shortestSide;
    final count = course.concepts.length;
    // Planets shrink for big courses, but never below 44 dp (still easy to tap).
    var size = (shortest * 0.17).clamp(64.0, 96.0);
    if (count > 12) size = max(44.0, size * sqrt(12 / count));
    planetSize = size;

    final outer = shortest / 2 - planetSize * 0.55;
    params = {for (final c in course.concepts) c.id: PlanetParams.fromId(c.id)};
    final maxBody = planetSize / 2 * ClayPlanetPainter.bodyScale;
    bodyRadii = {
      for (final entry in params.entries) entry.key: maxBody * entry.value.radiusFactor,
    };
    // Accessibility: even a small planet gets a 48 dp touch circle.
    hitRadius = max(maxBody, Sizes.minTapTarget / 2);
    placements = layoutOrbits(
      course.concepts,
      orbitRadii: [outer * 0.52, outer * 0.77, outer],
      minSpacing: planetSize * 0.85,
    );

    // Big courses may need rings beyond the screen: the canvas grows, and the
    // view starts zoomed out so everything fits.
    final farthest = placements.values
        .fold(0.0, (m, p) => max(m, Offset(p.x, p.y).distance));
    final needed = 2 * (farthest + planetSize * 0.6);
    canvasSize = Size(max(viewport.width, needed), max(viewport.height, needed));
  }

  final Size viewport;
  late final double planetSize;
  late final Map<String, PlanetParams> params;
  late final Map<String, double> bodyRadii;
  late final double hitRadius;
  late final Map<String, PlanetPlacement> placements;
  late final Size canvasSize;

  Offset get center => canvasSize.center(Offset.zero);

  /// The view that shows the whole canvas, centred (identity when it already fits).
  Matrix4 get fittedView {
    final scale = min(1.0, min(viewport.width / canvasSize.width, viewport.height / canvasSize.height));
    return Matrix4.identity()
      ..translateByDouble(
        (viewport.width - canvasSize.width * scale) / 2,
        (viewport.height - canvasSize.height * scale) / 2,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }
}

/// The interactive constellation of one course: star, orbits, relations and
/// clay planets. Pinch / pan to explore; tap a planet to select it.
///
/// Started as the mini_sky snippet's demo screen.
class SkyCanvas extends StatefulWidget {
  const SkyCanvas({
    super.key,
    required this.sky,
    required this.onPlanetSelected,
    required this.recenterSignal,
  });

  final SkyCourse sky;

  /// Called with the tapped concept; the planet stays lifted until the returned
  /// Future completes (e.g. while its bottom sheet is open).
  final Future<void> Function(SkyConcept concept) onPlanetSelected;

  /// Each time this notifies, the view goes back to the fitted, centred position.
  final Listenable recenterSignal;

  @override
  State<SkyCanvas> createState() => _SkyCanvasState();
}

class _SkyCanvasState extends State<SkyCanvas> with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();

  /// Idle drift: a 6 s loop moving planets by at most 2 dp (Sky only, never when
  /// animations are reduced).
  late final AnimationController _drift =
      AnimationController(vsync: this, duration: Motion.planetDrift);
  _SkyGeometry? _geometry;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    widget.recenterSignal.addListener(_recenter);
  }

  @override
  void didUpdateWidget(SkyCanvas oldWidget) {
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

  void _recenter() {
    final geometry = _geometry;
    if (geometry != null) _transform.value = geometry.fittedView;
  }

  _SkyGeometry _geometryFor(Size viewport) {
    final old = _geometry;
    if (old != null && old.viewport == viewport && identical(_lastSky, widget.sky)) return old;
    final geometry = _SkyGeometry(widget.sky, viewport);
    // A new canvas size (new course, rotation): start from the fitted view.
    if (old == null || old.canvasSize != geometry.canvasSize) {
      _transform.value = geometry.fittedView;
    }
    _lastSky = widget.sky;
    return _geometry = geometry;
  }

  SkyCourse? _lastSky;

  /// Tap anywhere on the sky: convert to star-centred coordinates, then ask
  /// the pure hit-test which planet (if any) is under the finger.
  void _onSkyTap(TapUpDetails details, _SkyGeometry geometry) {
    final point = details.localPosition - geometry.center;
    final id = hitTestPlanet(
      geometry.placements,
      x: point.dx,
      y: point.dy,
      hitRadius: geometry.hitRadius,
    );
    if (id != null) _select(id);
  }

  Future<void> _select(String id) async {
    if (_selectedId != null) return; // a sheet is already open
    setState(() => _selectedId = id); // the planet lifts
    final concept = widget.sky.concepts.firstWhere((c) => c.id == id);
    await widget.onPlanetSelected(concept);
    if (mounted) setState(() => _selectedId = null); // back on its orbit
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final edgeLabelStyle = (textTheme.labelSmall ?? const TextStyle())
        .copyWith(color: BlueprintColors.cyan, fontSize: 9);

    return LayoutBuilder(
      builder: (context, constraints) {
        final geometry = _geometryFor(constraints.biggest);
        return InteractiveViewer(
          transformationController: _transform,
          constrained: false, // the canvas may be bigger than the screen
          minScale: 0.3,
          maxScale: 3,
          boundaryMargin: const EdgeInsets.all(160),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Screen readers use each planet's own tap action, not "tap the sky".
            excludeFromSemantics: true,
            onTapUp: (details) => _onSkyTap(details, geometry),
            child: SizedBox.fromSize(
              size: geometry.canvasSize,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: SkyPainter(
                          placements: geometry.placements,
                          edges: widget.sky.edges,
                          bodyRadii: geometry.bodyRadii,
                          starRadius: geometry.planetSize * 0.2,
                          labelStyle: edgeLabelStyle,
                        ),
                      ),
                    ),
                  ),
                  for (final concept in widget.sky.concepts)
                    _buildPlanet(context, concept, geometry),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlanet(BuildContext context, SkyConcept concept, _SkyGeometry geometry) {
    final placement = geometry.placements[concept.id]!;
    final selected = concept.id == _selectedId;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final half = geometry.planetSize / 2;
    final params = geometry.params[concept.id]!;
    // Each planet drifts on its own phase (from its seed), so they don't move together.
    final phase = (params.speckleSeed % 628) / 100;

    final planet = Semantics(
      // Screen readers can't "tap at x, y", so each planet has its own label + action.
      label: '${concept.name}, ${concept.status.label}',
      button: true,
      excludeSemantics: true,
      onTap: () => _select(concept.id),
      // Fingers are handled by _onSkyTap on the whole sky, not by each planet.
      child: IgnorePointer(
        child: AnimatedScale(
          scale: selected ? 1.08 : 1,
          duration: reduceMotion ? Duration.zero : Motion.short,
          curve: Motion.curve,
          // Each planet is cached as its own layer: panning and zooming don't repaint it.
          child: RepaintBoundary(
            child: ClayPlanet(
              params: params,
              status: concept.status,
              size: geometry.planetSize,
              lifted: selected,
            ),
          ),
        ),
      ),
    );

    return Positioned(
      left: geometry.center.dx + placement.x - half,
      top: geometry.center.dy + placement.y - half,
      width: geometry.planetSize,
      height: geometry.planetSize,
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
