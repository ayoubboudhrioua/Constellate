import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/domain/concept_relation.dart';
import '../../../core/domain/concept_status.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/course_star.dart';
import '../domain/galaxy_layout.dart';

/// Paints everything of the galaxy map except the planets themselves (those are
/// ClayPlanet widgets on top): each system's orbits, the relations as dashed
/// yellow lines, the glowing suns, and the italic serif names.
class GalaxyPainter extends CustomPainter {
  GalaxyPainter({
    required this.layout,
    required this.relations,
    required this.planetSize,
    required this.orbitColor,
    required this.courseNameStyle,
    required this.planetNameStyle,
    required this.noteStyle,
    // Repaint when fonts finish loading: names are painted with the bundled
    // Instrument Serif, which loads after the first frame.
  }) : super(repaint: PaintingBinding.instance.systemFonts);

  final GalaxyLayout layout;
  final List<ConceptRelation> relations;
  final double planetSize;
  final Color orbitColor;
  final TextStyle courseNameStyle;
  final TextStyle planetNameStyle;
  final TextStyle noteStyle;

  double get starSize => planetSize * 1.05;

  @override
  void paint(Canvas canvas, Size size) {
    for (final system in layout.systems) {
      _paintOrbits(canvas, system);
      _paintRelations(canvas, system);
      _paintStar(canvas, system);
      _paintNames(canvas, system);
    }
  }

  void _paintOrbits(Canvas canvas, SystemPlacement system) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = orbitColor;
    final center = Offset(system.centerX, system.centerY);
    for (final radius in system.orbitRadii) {
      canvas.drawCircle(center, radius, paint);
    }
    if (system.orbitRadii.isEmpty) {
      canvas.drawCircle(center, planetSize * 1.15, paint); // an empty orbit waiting for planets
    }
  }

  /// Dashed yellow lines between related planets of the same system.
  void _paintRelations(Canvas canvas, SystemPlacement system) {
    final paint = Paint()
      ..color = Brand.soleil.withValues(alpha: 0.7)
      ..strokeWidth = 1.3;
    for (final relation in relations) {
      final from = system.planets[relation.fromConceptId];
      final to = system.planets[relation.toConceptId];
      if (from == null || to == null) continue;
      final a = Offset(from.x, from.y);
      final b = Offset(to.x, to.y);
      final length = (b - a).distance;
      if (length == 0) continue;
      final direction = (b - a) / length;
      final start = a + direction * planetSize * 0.32;
      final end = b - direction * planetSize * 0.32;
      final total = (end - start).distance;
      for (var d = 0.0; d < total; d += 8) {
        canvas.drawLine(start + direction * d, start + direction * min(d + 4, total), paint);
      }
    }
  }

  void _paintStar(Canvas canvas, SystemPlacement system) {
    canvas.save();
    canvas.translate(system.centerX - starSize, system.centerY - starSize);
    const SunPainter().paint(canvas, Size.square(starSize * 2));
    canvas.restore();
  }

  void _paintNames(Canvas canvas, SystemPlacement system) {
    // The course name, in italic serif, under its star.
    _text(canvas, system.system.name, courseNameStyle,
        Offset(system.centerX, system.centerY + starSize * 0.55));

    // Only the course's most important planet carries its name (and the
    // honest word), like « Modèle OSI » on the deck's galaxy.
    for (final concept in system.system.concepts) {
      if (concept.id != system.system.spotlightId) continue;
      final p = system.planets[concept.id];
      if (p == null) continue;
      final note = switch (concept.status) {
        ConceptStatus.due => 'à revoir',
        ConceptStatus.fragile => 'fragile',
        ConceptStatus.fresh => 'nouveau',
        ConceptStatus.stable || ConceptStatus.none => null,
      };
      if (note == null) continue;
      final name = _layout(concept.name, planetNameStyle);
      final word = _layout(note, noteStyle);
      // The label goes on the side away from the star, so it never covers the
      // sun or the course name (a planet above its star gets its label above).
      final gap = planetSize * 0.36;
      final top = p.y < system.centerY ? p.y - gap - name.height - word.height : p.y + gap;
      _paintCentred(canvas, name, Offset(p.x, top));
      _paintCentred(canvas, word, Offset(p.x, top + name.height));
    }
  }

  /// Draws [text] centred horizontally on [top].
  void _text(Canvas canvas, String text, TextStyle style, Offset top) =>
      _paintCentred(canvas, _layout(text, style), top);

  TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: planetSize * 3.2);

  void _paintCentred(Canvas canvas, TextPainter painter, Offset top) =>
      painter.paint(canvas, top - Offset(painter.width / 2, 0));

  @override
  bool shouldRepaint(GalaxyPainter oldDelegate) =>
      !identical(oldDelegate.layout, layout) ||
      !identical(oldDelegate.relations, relations) ||
      oldDelegate.orbitColor != orbitColor ||
      oldDelegate.courseNameStyle != courseNameStyle;
}
