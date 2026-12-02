import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/theme/palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/grade_style.dart';
import '../../review/domain/review_event.dart';

/// « Historique »: the place of the mockup's « Courbe d'oubli », without
/// inventing a memory curve. It only shows facts: each past answer as a dot
/// with its grade's letter and color (never the color alone), today, and the
/// next planned review (dashed, yellow), on an axis from J−14 to J+7.
class ReviewTimeline extends StatelessWidget {
  const ReviewTimeline({
    super.key,
    required this.events,
    required this.now,
    required this.nextDue,
  });

  final List<ReviewEvent> events;
  final DateTime now;
  final DateTime? nextDue;

  static const int daysBefore = 14;
  static const int daysAfter = 7;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final recent = [
      for (final e in events)
        if (now.difference(e.reviewedAt).inDays <= daysBefore) e,
    ];
    final dayFormat = DateFormat('d MMMM', 'fr_FR');
    // A screen reader hears every answer, not only a count.
    final label = recent.isEmpty
        ? 'Aucune réponse ces 14 derniers jours'
        : [for (final e in recent) '${e.grade.label}, le ${dayFormat.format(e.reviewedAt)}'].join(' · ');
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 92,
        child: CustomPaint(
          size: Size.infinite,
          painter: _TimelinePainter(
            events: events,
            now: now,
            nextDue: nextDue,
            axisColor: palette.textMuted,
            labelStyle: (textTheme.labelSmall ?? const TextStyle()).copyWith(fontSize: 10),
          ),
        ),
      ),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({
    required this.events,
    required this.now,
    required this.nextDue,
    required this.axisColor,
    required this.labelStyle,
  });

  final List<ReviewEvent> events;
  final DateTime now;
  final DateTime? nextDue;
  final Color axisColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const total = ReviewTimeline.daysBefore + ReviewTimeline.daysAfter;
    final axisY = size.height * 0.5;
    double xOf(DateTime date) {
      final days = date.difference(now).inMinutes / Duration.minutesPerDay;
      final t = (days + ReviewTimeline.daysBefore) / total;
      return 8 + t.clamp(0.0, 1.0) * (size.width - 16);
    }

    // The axis.
    canvas.drawLine(Offset(8, axisY), Offset(size.width - 8, axisY), Paint()
      ..color = axisColor.withValues(alpha: 0.5)
      ..strokeWidth = 1);

    // Labels J−14, J−7, Aujourd'hui, J+7.
    for (final (days, text) in [(-14, 'J−14'), (-7, 'J−7'), (0, 'Aujourd\'hui'), (7, 'J+7')]) {
      final x = xOf(now.add(Duration(days: days)));
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle.copyWith(color: axisColor)),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset((x - painter.width / 2).clamp(0, size.width - painter.width), axisY + 18));
      canvas.drawLine(Offset(x, axisY - 3), Offset(x, axisY + 3), Paint()..color = axisColor);
    }

    // Today: a bright tick.
    final todayX = xOf(now);
    canvas.drawLine(Offset(todayX, axisY - 16), Offset(todayX, axisY + 10), Paint()
      ..color = Brand.white.withValues(alpha: 0.8)
      ..strokeWidth = 1.5);

    // The next planned review: a dashed yellow line from today to it.
    final next = nextDue;
    if (next != null && next.isAfter(now)) {
      final nextX = xOf(next);
      final paint = Paint()
        ..color = Brand.soleil
        ..strokeWidth = 2;
      for (var x = todayX; x < nextX; x += 8) {
        canvas.drawLine(Offset(x, axisY - 10), Offset(min(x + 4, nextX), axisY - 10), paint);
      }
      canvas.drawCircle(Offset(nextX, axisY - 10), 4, Paint()..color = Brand.soleil);
    }

    // Each past answer: a dot in its grade's color, with its letter (O/H/B/F).
    for (final event in events) {
      if (now.difference(event.reviewedAt).inDays > ReviewTimeline.daysBefore) continue;
      final center = Offset(xOf(event.reviewedAt), axisY);
      canvas.drawCircle(center, 8, Paint()..color = event.grade.color);
      canvas.drawCircle(center, 8, Paint()
        ..style = PaintingStyle.stroke
        ..color = Brand.navy.withValues(alpha: 0.4));
      final letter = TextPainter(
        text: TextSpan(
          text: event.grade.letter,
          style: labelStyle.copyWith(color: Brand.navy, fontWeight: FontWeight.w800),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      letter.paint(canvas, center - Offset(letter.width / 2, letter.height / 2));
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter oldDelegate) =>
      oldDelegate.events != events || oldDelegate.now != now || oldDelegate.nextDue != nextDue;
}
