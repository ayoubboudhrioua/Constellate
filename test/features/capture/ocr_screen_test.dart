import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';

/// Stands in for ML Kit: returns fixed lines (or fails).
class FakeRecognizer implements TextRecognitionService {
  FakeRecognizer(this.lines, {this.fails = false});

  final List<String> lines;
  final bool fails;

  @override
  Future<List<String>> recognizeLines(String imagePath) async {
    if (fails) throw StateError('ML Kit error');
    return lines;
  }
}

const photo = '/data/app/photos/board.jpg';

Future<void> openOcr(WidgetTester tester) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.captureOcr, extra: photo);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('recognized lines become chips, noise is dropped', (tester) async {
    await pumpApp(tester, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF', '12/11', '  RIP ', 'ospf'])),
    ]);
    await openOcr(tester);

    expect(find.widgetWithText(InputChip, 'OSPF'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'RIP'), findsOneWidget);
    expect(find.text('12/11'), findsNothing);
    expect(find.text('Choisis des lignes'), findsOneWidget);
  });

  testWidgets('choose, correct, pick a course, create: concepts with the photo as source',
      (tester) async {
    late String courseId;
    // Reduced motion: creating opens the course's sky, whose drift never settles.
    final db = await pumpApp(tester,
        reduceMotion: true,
        seed: (db) async => courseId = (await DriftCourseRepository(db).create('Réseaux IP')).id,
        overrides: [
          Provider<TextRecognitionService>.value(value: FakeRecognizer(['Routage dynamiqe', 'Métrique'])),
        ]);
    await openOcr(tester);

    await tester.tap(find.text('Métrique'));
    await tester.pumpAndSettle();
    // Correct the misread line: correcting also selects it.
    await tester.tap(find.byTooltip('Corriger « Routage dynamiqe »'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Routage dynamique');
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    expect(find.text('Créer 2 concepts'), findsOneWidget);
    await tester.tap(find.text('Créer 2 concepts'));
    await tester.pumpAndSettle();

    expect(find.text('2 concepts créés'), findsOneWidget);
    expect(find.text('Réseaux IP'), findsOneWidget); // the course's sky
    await tester.runAsync(() async {
      final concept = await DriftConceptRepository(db).findByName('Routage dynamique');
      expect(concept, isNotNull);
      final evidence = await DriftSourceRepository(db).getEvidence(concept!.id);
      expect(evidence.single.source.localPath, photo);
      expect((await DriftCourseRepository(db).getLinks()).map((l) => l.courseId).toSet(), {courseId});
    });
  });

  testWidgets('a line that is already a concept is linked, not duplicated', (tester) async {
    await pumpApp(tester, seed: seedDemo, reduceMotion: true, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF'])),
    ]);
    await openOcr(tester);
    await tester.tap(find.text('OSPF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer 1 concept'));
    await tester.pumpAndSettle();
    expect(find.text('1 déjà présent, ajouté au cours'), findsOneWidget);
  });

  testWidgets('no text found: a clear message and a way to retake the photo', (tester) async {
    await pumpApp(tester, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(['', '—', '42'])),
    ]);
    await openOcr(tester);
    expect(find.textContaining('Aucun texte reconnu.'), findsOneWidget);
    expect(find.text('Reprendre une photo'), findsOneWidget);
  });

  testWidgets('a recognition error is said plainly', (tester) async {
    await pumpApp(tester, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(const [], fails: true)),
    ]);
    await openOcr(tester);
    expect(find.text('La lecture de la photo a échoué.'), findsOneWidget);
  });

  testWidgets('« Écrire un concept » in the + sheet opens the concept form', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écrire un concept'));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau concept'), findsOneWidget);
  });
}
