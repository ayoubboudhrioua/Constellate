import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/capture/domain/pdf_pages.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/capture/presentation/batch_import_screen.dart';
import 'package:constellate/features/capture/presentation/batch_import_view_model.dart';
import 'package:constellate/features/capture/presentation/ocr_screen.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../helpers/ocr_pages.dart';
import '../../helpers/pump_app.dart';
import 'ocr_screen_test.dart' show RecordingPdfRenderer;

/// Stands in for ML Kit: each picked file has its own text.
class TextPerFile implements TextRecognitionService {
  TextPerFile(this.text);

  final Map<String, List<String>> text;

  @override
  Future<List<String>> recognizeLines(String imagePath) async {
    if (imagePath.contains('broken')) throw StateError('unreadable');
    return text[imagePath] ?? const [];
  }
}

/// Records which files were copied into the app.
class RecordingPhotoStore implements PhotoStore {
  final kept = <String>[];

  @override
  Future<String> keep(String pickedPath) async {
    kept.add(pickedPath);
    return '/app/photos/${kept.length}.jpg';
  }

  @override
  Future<void> deleteAll() async {}
}

const notes = '/picked/notes.jpg';
const selfie = '/picked/selfie.jpg';
const chat = '/picked/chat.png';
const broken = '/picked/broken.jpg';

void main() {
  testWidgets('course notes go to their course; personal photos are left out and not copied',
      (tester) async {
    final photos = RecordingPhotoStore();
    final db = await pumpApp(tester, seed: seedDemo, reduceMotion: true, overrides: [
      Provider<PhotoStore>.value(value: photos),
      Provider<TextRecognitionService>.value(
        value: TextPerFile({
          notes: ['Handover', 'Cellule', "Roaming : utilisation du réseau d'un autre opérateur"],
          selfie: [],
          chat: ['Salut ! on se voit demain ?', 'Ok mdr', 'Tapez un message'],
        }),
      ),
    ]);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.captureBatch, extra: [notes, selfie, chat, broken]);
    await tester.pumpAndSettle();

    expect(find.text('Document de cours'), findsOneWidget);
    expect(find.text('Photo personnelle'), findsNWidgets(2));
    expect(find.text('Illisible'), findsOneWidget);
    expect(find.text('3 mis de côté.'), findsOneWidget);
    // The notes name 2 concepts of « Réseaux cellulaires »: that course is chosen.
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Réseaux cellulaires')).selected, isTrue);
    expect(find.text('Cours reconnu à ses mots : Réseaux cellulaires.'), findsOneWidget);

    await tester.tap(find.text('Modeler 3 planètes'));
    await tester.pumpAndSettle();

    expect(find.text('3 planètes de plus'), findsOneWidget);
    expect(photos.kept, [notes]); // the selfie and the chat were never copied
    await tester.runAsync(() async {
      final roaming = await DriftConceptRepository(db).findByName('Roaming');
      expect(roaming!.definition, "utilisation du réseau d'un autre opérateur");
    });
  });

  testWidgets('a PDF is read page by page, then its rendered pages are deleted', (tester) async {
    final pdfs = RecordingPdfRenderer();
    await pumpApp(tester, reduceMotion: true, overrides: [
      Provider<PhotoStore>.value(value: RecordingPhotoStore()),
      Provider<PdfPageRenderer>.value(value: pdfs),
      Provider<TextRecognitionService>.value(
        value: TextPerFile({
          '/tmp/pdf_pages_1/page_1.png': ['Entropie', 'Enthalpie libre de Gibbs'],
          '/tmp/pdf_pages_1/page_2.png': ['Premier principe'],
        }),
      ),
    ]);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.captureBatch, extra: ['/picked/cours.pdf']);
    await tester.pumpAndSettle();

    expect(find.text('Illisible'), findsNothing); // its pages were read
    expect(pdfs.discarded, [
      ['/tmp/pdf_pages_1/page_1.png', '/tmp/pdf_pages_1/page_2.png'],
    ]);
  });

  testWidgets('a personal photo can be switched on by hand', (tester) async {
    await pumpApp(tester, reduceMotion: true, overrides: [
      Provider<PhotoStore>.value(value: RecordingPhotoStore()),
      Provider<TextRecognitionService>.value(
        value: TextPerFile({
          selfie: ['Bonjour', 'Thermodynamique'],
          notes: ['Entropie', 'Enthalpie libre de Gibbs', 'Premier principe'],
        }),
      ),
    ]);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.captureBatch, extra: [selfie, notes]);
    await tester.pumpAndSettle();

    expect(find.text('Modeler 3 planètes'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Modeler 5 planètes'), findsOneWidget);
  });

  test('the summary says what was kept and what was not', () {
    expect(
      batchSummary(const BatchReport(created: 4, alreadyThere: 2, documents: 3, ignored: 2)),
      "3 documents rangés · 4 nouveaux concepts, 2 déjà présents · 2 mis de côté, rien n'en a été gardé.",
    );
    expect(
      batchSummary(const BatchReport(created: 1, alreadyThere: 0, documents: 1, ignored: 0)),
      '1 document rangé · 1 nouveau concept.',
    );
  });

  testWidgets('a page of prose: « Texte lu, aucun concept repéré », and it opens in the reading', (tester) async {
    const prose = '/picked/cours_redige.jpg';
    final photos = RecordingPhotoStore();
    await pumpApp(tester, reduceMotion: true, overrides: [
      Provider<PhotoStore>.value(value: photos),
      Provider<TextRecognitionService>.value(value: TextPerFile({
        prose: frenchParagraph,
        notes: boardWithShortTerms,
        '/app/photos/1.jpg': frenchParagraph, // the app's copy, read by the OCR screen
      })),
    ]);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.captureBatch, extra: [prose, notes]);
    await tester.pumpAndSettle();

    expect(find.text('Photo personnelle'), findsOneWidget); // the sorting rule is unchanged
    expect(find.text('Texte lu, aucun concept repéré.'), findsOneWidget);
    expect(photos.kept, isEmpty);

    await tester.tap(find.text('Ouvrir dans la lecture'));
    await tester.pumpAndSettle();
    expect(find.byType(OcrScreen), findsOneWidget);
    expect(find.text('Texte lu, mais aucun concept repéré. Choisis toi-même ce qui compte.'), findsOneWidget);
    expect(photos.kept, [prose]); // copied only now, because the student asked
  });
}
