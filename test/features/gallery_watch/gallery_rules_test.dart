import 'package:constellate/core/settings/gallery_watch_settings.dart';
import 'package:constellate/features/capture/domain/document_sorter.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_item.dart';
import 'package:constellate/features/gallery_watch/domain/undo_plan.dart';
import 'package:flutter_test/flutter_test.dart';

/// The small pure pieces: settings text, pending suggestions, the undo plan,
/// and the chat-word count exposed by the document sorter.
void main() {
  group('GalleryWatchSettings', () {
    test('off by default, also when the saved text is missing or damaged', () {
      expect(GalleryWatchSettings.decode(null).enabled, isFalse);
      expect(GalleryWatchSettings.decode('not json'), const GalleryWatchSettings());
    });

    test('survives a round trip', () {
      final settings = GalleryWatchSettings(
        enabled: true,
        mode: GalleryWatchMode.ask,
        watchFrom: DateTime(2026, 12, 8, 9, 30),
        albums: const {'whatsapp': true, 'camera': false},
      );
      expect(GalleryWatchSettings.decode(settings.encode()), settings);
    });
  });

  test('a pending suggestion survives a round trip', () {
    const pending = PendingSuggestion(
      concepts: [SuggestedConcept('OSPF', definition: 'protocole à état de liens'), SuggestedConcept('RIP')],
      rawText: 'OSPF : protocole à état de liens\nRIP',
      courseId: 'ip',
      checked: true,
    );
    final back = PendingSuggestion.decode(pending.encode())!;
    expect(back.concepts.map((c) => (c.name, c.definition)), [('OSPF', 'protocole à état de liens'), ('RIP', '')]);
    expect(back.rawText, pending.rawText);
    expect(back.courseId, 'ip');
    expect(back.checked, isTrue);
    expect(PendingSuggestion.decode('{'), isNull);
  });

  group('planUndo', () {
    test('created concepts go, unless they have another source or a review', () {
      final plan = planUndo(
        createdConceptIds: ['new', 'also-elsewhere', 'reviewed', 'deleted-since'],
        linkedConceptIds: ['existing'],
        withOtherSource: {'also-elsewhere'},
        reviewed: {'reviewed'},
        existing: {'new', 'also-elsewhere', 'reviewed', 'existing'},
      );
      expect(plan.deleteConceptIds, ['new']);
      expect(plan.unlinkConceptIds, ['existing']);
    });
  });

  test('countChatWords counts each chat word once, accents and case ignored', () {
    expect(countChatWords('Slt ! tkt, on se voit CE SOIR. slt'), 3);
    expect(countChatWords('OSPF : protocole à état de liens'), 0);
  });
}
