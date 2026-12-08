import 'dart:typed_data';

import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/gallery_watch/data/drift_gallery_repository.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_item.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_watch_service.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

/// A watcher whose list of photos cannot be read: the inbox's error state.
class BrokenGalleryWatch implements GalleryWatchService {
  @override
  Stream<List<GalleryItem>> watchItems() => Stream.error(StateError('database closed'));

  @override
  void markNewsSeen() {}

  @override
  Future<Uint8List?> thumbnail(String assetId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The demo courses, plus one photo of each kind: added on its own, waiting
/// for a check, ignored.
Future<void> seedInbox(AppDatabase db) async {
  await seedDemo(db);
  final courses = await DriftCourseRepository(db, now: () => testNow).getCourses();
  final reseauxIp = courses.firstWhere((c) => c.name == 'Réseaux IP');
  final repository = DriftGalleryRepository(db, concepts: DriftConceptRepository(db));
  await repository.save(GalleryItem(
    assetId: 'board',
    seenAt: testNow,
    verdict: GalleryVerdict.autoAdded,
    reason: '3 notions de Réseaux IP repérées.',
    courseId: reseauxIp.id,
  ));
  await repository.save(GalleryItem(
    assetId: 'slide',
    seenAt: testNow,
    verdict: GalleryVerdict.pending,
    reason: '2 notions repérées, cours pas reconnu : choisis-le.',
    pending: const PendingSuggestion(
      concepts: [SuggestedConcept('BGP'), SuggestedConcept('Route statique')],
      rawText: 'BGP\nRoute statique',
    ),
  ));
  await repository.save(GalleryItem(
    assetId: 'selfie',
    seenAt: testNow,
    verdict: GalleryVerdict.ignored,
    reason: 'Peu de texte : photo personnelle ?',
  ));
}

void main() {
  testWidgets('empty: says what to do', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery);

    expect(find.textContaining('Aucune photo repérée pour l\'instant'), findsOneWidget);
    expect(find.textContaining('Modeler'), findsNothing);
  });

  testWidgets('error: an honest message, no crash', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery, overrides: [
      Provider<GalleryWatchService>.value(value: BrokenGalleryWatch()),
    ]);

    expect(find.text('Impossible de charger les photos repérées.'), findsOneWidget);
  });

  testWidgets('data: added, to check and ignored, each in its place', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery, seed: seedInbox);

    expect(find.text('Ajoutées automatiquement'), findsOneWidget);
    expect(find.text('3 notions de Réseaux IP repérées.'), findsOneWidget);
    expect(find.text('Réseaux IP'), findsOneWidget);
    expect(find.text('Retirer'), findsOneWidget);

    expect(find.text('À vérifier'), findsWidgets);
    expect(find.text('2 notions : BGP, Route statique'), findsOneWidget);
    // Course not recognised: unchecked until the student says yes.
    expect(find.text('Rien à modeler'), findsOneWidget);

    // Ignored photos are collapsed: their count, not their content.
    expect(find.text('1 photo ignorée'), findsOneWidget);
    expect(find.text('Peu de texte : photo personnelle ?'), findsNothing);
  });

  testWidgets('a waiting photo: switch it on and pick a course', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery, seed: seedInbox);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Modeler 2 planètes'), findsOneWidget);

    // Course chips appear; « Aucun cours » is chosen until one is picked.
    final ip = find.widgetWithText(ChoiceChip, 'Réseaux IP');
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Aucun cours')).selected, isTrue);
    await tester.tap(ip);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(ip).selected, isTrue);
  });

  testWidgets('« Mettre de côté »: the waiting photo leaves the list', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery, seed: seedInbox);

    await tester.tap(find.byTooltip('Mettre de côté'));
    await tester.pumpAndSettle();

    expect(find.text('2 notions : BGP, Route statique'), findsNothing);
    expect(find.text('Rien à modeler'), findsNothing);
  });

  testWidgets('« Retirer » asks first, then removes the added photo', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery, seed: seedInbox);

    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    expect(find.text('Retirer cette photo ?'), findsOneWidget);
    await tester.tap(find.text('Retirer').last); // the dialog's button
    await tester.pumpAndSettle();

    expect(find.text('Ajoutées automatiquement'), findsNothing);
    expect(find.text('3 notions de Réseaux IP repérées.'), findsNothing);
  });

  testWidgets('ignored photos are shown only on demand', (tester) async {
    await pumpApp(tester, location: Routes.captureGallery, seed: seedInbox);

    await tester.tap(find.text('Voir quand même'));
    await tester.pumpAndSettle();
    expect(find.text('Peu de texte : photo personnelle ?'), findsOneWidget);
    expect(find.text('Lire quand même'), findsOneWidget);

    await tester.tap(find.text('Masquer'));
    await tester.pumpAndSettle();
    expect(find.text('Peu de texte : photo personnelle ?'), findsNothing);
  });

  testWidgets('every photo and button is labelled for TalkBack', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.captureGallery, seed: seedInbox);

    // Read with its row: « Photo, Réseaux IP, 3 notions de Réseaux IP repérées. »
    expect(find.bySemanticsLabel(RegExp(r'^Photo\n')), findsWidgets);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
