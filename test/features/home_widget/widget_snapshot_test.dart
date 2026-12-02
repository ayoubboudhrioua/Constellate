import 'package:constellate/core/domain/course.dart';
import 'package:constellate/features/home_widget/domain/widget_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../reminders/reminder_plan_test.dart' show info, now;

final reseaux = Course(id: 'c1', name: 'Réseaux IP', colorIndex: 0, createdAt: now);

class RecordingPublisher implements HomeWidgetPublisher {
  final published = <WidgetSnapshot>[];

  @override
  Future<void> publish(WidgetSnapshot snapshot) async => published.add(snapshot);
}

void main() {
  group('widgetSnapshot', () {
    test('the most urgent concept, its course, and how long it takes', () {
      final snapshot = widgetSnapshot(
        infos: [
          info('Table de routage', dueAt: now, courseIds: ['c1']),
          info('OSPF', dueAt: now.subtract(const Duration(hours: 1))),
        ],
        courses: [reseaux],
        now: now,
      );
      // Same priority: the one due for longer comes first, as in the review session.
      expect(snapshot.title, 'OSPF');
      expect(snapshot.subtitle, 'Sans cours');
      expect(snapshot.countLine, '2 planètes à revoir · environ 1 min');
      expect(snapshot.buttonLabel, 'Réviser · 1 min');
    });

    test('names the course, or says « Sans cours »', () {
      final inside = widgetSnapshot(infos: [info('Table de routage', dueAt: now, courseIds: ['c1'])], courses: [reseaux], now: now);
      expect(inside.subtitle, 'Réseaux IP');
      final loose = widgetSnapshot(infos: [info('Table de routage', dueAt: now)], courses: [reseaux], now: now);
      expect(loose.subtitle, 'Sans cours');
    });

    test('nothing due: « Rien à revoir », and the button just opens the app', () {
      final later = widgetSnapshot(
        infos: [info('OSPF', dueAt: now.add(const Duration(days: 2)))],
        courses: const [],
        now: now,
      );
      expect(later.title, 'Rien à revoir');
      expect(later.subtitle, 'Ton ciel est à jour.');
      expect(later.countLine, isEmpty);
      expect(later.buttonLabel, 'Ouvrir');
      expect(widgetSnapshot(infos: const [], courses: const [], now: now).subtitle, 'Ajoute un premier concept.');
    });
  });

  test('HomeWidgetSync publishes once both streams are in, and only real changes', () async {
    final publisher = RecordingPublisher();
    final sync = HomeWidgetSync(
      infos: Stream.fromIterable([
        [info('Table de routage', dueAt: now)],
        [info('Table de routage', dueAt: now)], // same texts: not published again
        const [],
      ]),
      courses: Stream.value(const []),
      publisher: publisher,
      now: () => now,
    );
    addTearDown(sync.dispose);
    await Future<void>.delayed(Duration.zero);
    await sync.idle;
    expect(publisher.published.map((s) => s.title), ['Table de routage', 'Rien à revoir']);
  });
}
