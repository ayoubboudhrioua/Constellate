import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/capture/presentation/ocr_screen.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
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
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .push(Routes.captureOcr, extra: CaptureInput.photo(photo));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('recognized lines become kept chips, noise is dropped', (tester) async {
    await pumpApp(tester, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF', '12/11', '  RIP ', 'ospf'])),
    ]);
    await openOcr(tester);

    expect(find.text('Étape 2 sur 2'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'OSPF'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'RIP'), findsOneWidget);
    expect(find.text('12/11'), findsNothing);
    expect(find.text('Concepts repérés · 2'), findsOneWidget);
    expect(find.text('Modeler 2 planètes'), findsOneWidget);
  });

  testWidgets('set one aside, correct one, pick a course: concepts with the photo as source',
      (tester) async {
    late String courseId;
    final db = await pumpApp(tester,
        reduceMotion: true,
        seed: (db) async => courseId = (await DriftCourseRepository(db).create('Réseaux IP')).id,
        overrides: [
          Provider<TextRecognitionService>.value(
              value: FakeRecognizer(['Routage dynamiqe', 'Métrique', 'Bruit'])),
        ]);
    await openOcr(tester);

    // The only course is chosen for you.
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Réseaux IP')).selected, isTrue);
    // × sets a wrong line aside (and can bring it back).
    await tester.tap(find.byTooltip('Écarter « Bruit »'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Garder « Bruit »'), findsOneWidget);
    // Tapping a chip corrects it.
    await tester.tap(find.text('Routage dynamiqe'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Routage dynamique');
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Modeler 2 planètes'));
    await tester.pumpAndSettle();

    expect(find.text('2 concepts tournent autour de Réseaux IP.'), findsOneWidget);
    expect(find.text('2 créés'), findsOneWidget);
    await tester.runAsync(() async {
      final concept = await DriftConceptRepository(db).findByName('Routage dynamique');
      expect(concept, isNotNull);
      expect(await DriftConceptRepository(db).findByName('Bruit'), isNull);
      final evidence = await DriftSourceRepository(db).getEvidence(concept!.id);
      expect(evidence.single.source.localPath, photo);
      expect((await DriftCourseRepository(db).getLinks()).map((l) => l.courseId).toSet(), {courseId});
    });

    await tester.tap(find.text('Voir dans la galaxie'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Rechercher un concept'), findsOneWidget);
  });

  testWidgets('a line that is already a concept is linked, not duplicated', (tester) async {
    await pumpApp(tester, seed: seedDemo, reduceMotion: true, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF'])),
    ]);
    await openOcr(tester);
    await tester.tap(find.text('Modeler 1 planète'));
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
    expect(find.text('La lecture de l\'image a échoué.'), findsOneWidget);
  });

  testWidgets('« Écrire » in the + sheet opens the concept form', (tester) async {
    await pumpApp(tester, reduceMotion: true);
    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écrire'));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau concept'), findsOneWidget);
  });
}
