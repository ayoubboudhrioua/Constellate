import 'dart:math';

import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../../clay_planet/domain/planet_params.dart';
import '../../clay_planet/presentation/clay_planet.dart';
import '../../clay_planet/presentation/clay_planet_painter.dart';
import '../../clay_planet/presentation/planet_status_style.dart';
import '../domain/demo_course.dart';
import '../domain/orbit_layout.dart';
import '../domain/planet_hit_test.dart';
import '../domain/sky_models.dart';
import 'sky_painter.dart';

/// Demo of the `mini_sky` snippet: the course « Réseaux IP » as a star with its
/// concepts on orbits. Pinch / pan to explore, tap a planet to see what it is.
class MiniSkyDemoScreen extends StatefulWidget {
  const MiniSkyDemoScreen({super.key, this.course = demoCourse});

  final SkyCourse course;

  @override
  State<MiniSkyDemoScreen> createState() => _MiniSkyDemoScreenState();
}

/// Sizes and positions for one screen size. Recomputed only when the size changes.
class _SkyGeometry {
  _SkyGeometry(SkyCourse course, this.size) {
    final shortest = size.shortestSide;
    planetSize = (shortest * 0.17).clamp(64.0, 96.0);
    final outer = shortest / 2 - planetSize * 0.55;
    orbitRadii = [outer * 0.52, outer * 0.77, outer];
    params = {for (final c in course.concepts) c.id: PlanetParams.fromId(c.id)};
    final maxBody = planetSize / 2 * ClayPlanetPainter.bodyScale;
    bodyRadii = {
      for (final entry in params.entries) entry.key: maxBody * entry.value.radiusFactor,
    };
    // Accessibility: even a small planet gets a 48 dp touch circle.
    hitRadius = max(maxBody, Sizes.minTapTarget / 2);
    placements = layoutOrbits(course.concepts, orbitRadii: orbitRadii);
  }

  final Size size;
  late final double planetSize;
  late final List<double> orbitRadii;
  late final Map<String, PlanetParams> params;
  late final Map<String, double> bodyRadii;
  late final double hitRadius;
  late final Map<String, PlanetPlacement> placements;

  Offset get center => size.center(Offset.zero);
}

class _MiniSkyDemoScreenState extends State<MiniSkyDemoScreen> {
  final TransformationController _transform = TransformationController();
  _SkyGeometry? _geometry;
  String? _selectedId;

  SkyCourse get _course => widget.course;

  _SkyGeometry _geometryFor(Size size) {
    if (_geometry?.size != size) _geometry = _SkyGeometry(_course, size);
    return _geometry!;
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  /// Tap anywhere on the sky: convert to star-centered coordinates, then ask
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
    final concept = _course.concepts.firstWhere((c) => c.id == id);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _PlanetSheet(course: _course, concept: concept),
    );
    if (mounted) setState(() => _selectedId = null); // back on its orbit
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final edgeLabelStyle = (textTheme.labelSmall ?? const TextStyle())
        .copyWith(color: BlueprintColors.cyan, fontSize: 9);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini ciel'),
        actions: [
          IconButton(
            tooltip: 'Recentrer',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: () => _transform.value = Matrix4.identity(),
          ),
        ],
      ),
      // TODO(mvp): BlueprintBackground from the shared UI kit behind the sky.
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final geometry = _geometryFor(constraints.biggest);
              return InteractiveViewer(
                transformationController: _transform,
                minScale: 0.8,
                maxScale: 3,
                boundaryMargin: const EdgeInsets.all(120),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _onSkyTap(details, geometry),
                  child: SizedBox.fromSize(
                    size: geometry.size,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: SkyPainter(
                              placements: geometry.placements,
                              edges: _course.edges,
                              orbitRadii: geometry.orbitRadii,
                              bodyRadii: geometry.bodyRadii,
                              starRadius: geometry.planetSize * 0.2,
                              labelStyle: edgeLabelStyle,
                            ),
                          ),
                        ),
                        for (final concept in _course.concepts)
                          _buildPlanet(context, concept, geometry),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: Spacing.screen,
            bottom: Spacing.screen,
            child: IgnorePointer(
              child: Text(
                'PL. ${_course.plateNumber.toString().padLeft(2, '0')} — '
                '${_course.name.toUpperCase()} · ${_course.concepts.length} CONCEPTS',
                style: textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanet(BuildContext context, SkyConcept concept, _SkyGeometry geometry) {
    final placement = geometry.placements[concept.id]!;
    final selected = concept.id == _selectedId;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final half = geometry.planetSize / 2;

    return Positioned(
      left: geometry.center.dx + placement.x - half,
      top: geometry.center.dy + placement.y - half,
      width: geometry.planetSize,
      height: geometry.planetSize,
      // Screen readers can't "tap at x, y", so each planet also has its own label + tap action.
      child: Semantics(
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
            child: ClayPlanet(
              params: geometry.params[concept.id]!,
              status: concept.status,
              size: geometry.planetSize,
              lifted: selected,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanetSheet extends StatelessWidget {
  const _PlanetSheet({required this.course, required this.concept});

  final SkyCourse course;
  final SkyConcept concept;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final relations = course.edges
        .where((e) => e.fromId == concept.id || e.toId == concept.id)
        .length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.xl, 0, Spacing.xl, Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CONCEPT · ${course.name.toUpperCase()}', style: textTheme.labelSmall),
            const SizedBox(height: Spacing.sm),
            Text(concept.name, style: textTheme.headlineMedium),
            const SizedBox(height: Spacing.md),
            Row(
              children: [
                Icon(concept.status.icon, color: concept.status.color, size: 20),
                const SizedBox(width: Spacing.sm),
                Text(concept.status.label, style: textTheme.bodyLarge),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Text('BOX ${concept.box} · $relations RELATION${relations == 1 ? '' : 'S'}',
                style: textTheme.labelMedium),
            // TODO(mvp): « Ouvrir » and « Réviser maintenant » buttons.
          ],
        ),
      ),
    );
  }
}
