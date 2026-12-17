import 'package:constellate/core/domain/source.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/capture/domain/pdf_pages.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/capture/presentation/ocr_screen.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../helpers/ocr_pages.dart';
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

  testWidgets('a handout: noise left out, titles set aside, course recognized, definitions kept',
      (tester) async {
    final db = await pumpApp(tester, seed: seedDemo, reduceMotion: true, overrides: [
      Provider<TextRecognitionService>.value(
          value: FakeRecognizer([
        "Sup'COM — Année universitaire 2026-2027",
        'Chapitre 3 : La mobilité',
        'Lundi 2 décembre 2026',
        'Handover',
        'Cellule',
        "Roaming : utilisation du réseau d'un autre opérateur",
        'Page 1/4',
      ])),
    ]);
    await openOcr(tester);

    // Handover and Cellule are concepts of « Réseaux cellulaires »: that course is chosen.
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Réseaux cellulaires')).selected, isTrue);
    expect(find.text('2 notions de « Réseaux cellulaires » reconnues dans ce document : cours choisi pour toi.'),
        findsOneWidget);
    // School, dates and page numbers are gone; the chapter title waits aside.
    expect(find.textContaining('Sup'), findsNothing);
    expect(find.textContaining('Page'), findsNothing);
    expect(find.text('Concepts repérés · 3'), findsOneWidget);
    expect(find.text('Peut-être aussi · 1'), findsOneWidget);
    expect(find.byTooltip('Garder « Mobilité »'), findsOneWidget);
    expect(find.text('Modeler 3 planètes'), findsOneWidget);

    await tester.tap(find.text('Modeler 3 planètes'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final roaming = await DriftConceptRepository(db).findByName('Roaming');
      expect(roaming!.definition, "utilisation du réseau d'un autre opérateur");
    });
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

  group('text read, but no concept spotted (A1)', () {
    for (final (name, page) in [
      ('a French textbook paragraph', frenchParagraph),
      ('an exercise sheet', exerciseSheet),
      ('an English paragraph', englishParagraph),
    ]) {
      testWidgets('$name: the review screen, honest, nothing chosen for you', (tester) async {
        await pumpApp(tester, overrides: [
          Provider<TextRecognitionService>.value(value: FakeRecognizer(page)),
        ]);
        await openOcr(tester);

        expect(find.textContaining('Aucun texte reconnu'), findsNothing);
        expect(find.text('Texte lu, mais aucun concept repéré. Choisis toi-même ce qui compte.'), findsOneWidget);
        expect(find.text('Texte lu · ${page.length}'), findsOneWidget);
        expect(find.text('Choisis des concepts'), findsOneWidget); // nothing selected
      });
    }

    testWidgets('suggestions (known concepts, acronyms) and read lines can be kept or shortened', (tester) async {
      final db = await pumpApp(tester, seed: seedDemo, reduceMotion: true, overrides: [
        Provider<TextRecognitionService>.value(value: FakeRecognizer(frenchParagraph)),
      ]);
      await openOcr(tester);

      expect(find.text('Suggestions · 5'), findsOneWidget); // Table de routage, Routage, OSPF, IP, RIP
      await tester.tap(find.byTooltip('Garder « RIP »'));
      await tester.pumpAndSettle();
      // A read line is shortened into a name with the usual dialog.
      await tester.scrollUntilVisible(find.text(frenchParagraph[3]), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text(frenchParagraph[3]));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Nombre de sauts');
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Modeler 2 planètes'));
      await tester.pumpAndSettle();
      expect(find.text('1 créé'), findsOneWidget);
      expect(find.textContaining('1 déjà présent'), findsOneWidget);
      await tester.runAsync(() async {
        expect(await DriftConceptRepository(db).findByName('Nombre de sauts'), isNotNull);
      });
    });

    testWidgets('a board with short terms is unchanged: concepts kept, no fallback', (tester) async {
      await pumpApp(tester, overrides: [
        Provider<TextRecognitionService>.value(value: FakeRecognizer(boardWithShortTerms)),
      ]);
      await openOcr(tester);
      expect(find.text('Concepts repérés · 3'), findsOneWidget);
      expect(find.textContaining('aucun concept repéré'), findsNothing);
      expect(find.text('Modeler 3 planètes'), findsOneWidget);
    });
  });

  testWidgets('a recognition error is said plainly', (tester) async {
    await pumpApp(tester, overrides: [
      Provider<TextRecognitionService>.value(value: FakeRecognizer(const [], fails: true)),
    ]);
    await openOcr(tester);
    expect(find.text('La lecture de l\'image a échoué.'), findsOneWidget);
  });

  group('when the reading fails or finds nothing (A6)', () {
    testWidgets('« Réessayer » reads the same image again; the code is shown', (tester) async {
      final ocr = FlakyRecognizer(failures: 1, lines: ['OSPF']);
      await pumpApp(tester, overrides: [Provider<TextRecognitionService>.value(value: ocr)]);
      await openOcr(tester);
      expect(find.text('La lecture de l\'image a échoué.'), findsOneWidget);
      expect(find.text('Code : OCR-LECTURE'), findsOneWidget);
      expect(find.text('Reprendre une photo'), findsOneWidget);
      expect(find.text('Écrire les concepts'), findsOneWidget);

      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('Concepts repérés · 1'), findsOneWidget);
      expect(ocr.calls, [photo, photo]);
    });

    testWidgets('a reading that never ends says so, with its own code', (tester) async {
      await pumpApp(tester, overrides: [
        Provider<TextRecognitionService>.value(
            value: FlakyRecognizer(failures: 1, error: const RecognitionTimeout(Duration(seconds: 30)))),
      ]);
      await openOcr(tester);
      expect(find.text('La lecture a pris trop de temps.'), findsOneWidget);
      expect(find.text('Code : OCR-DELAI'), findsOneWidget);
    });

    testWidgets('no text: « Écrire les concepts » keeps the photo as their source', (tester) async {
      final db = await pumpApp(tester, overrides: [
        Provider<TextRecognitionService>.value(value: FakeRecognizer(['', '—', '42'])),
      ]);
      await openOcr(tester);
      expect(find.text('Code : OCR-VIDE'), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing); // the same image would give the same nothing

      await tester.tap(find.text('Écrire les concepts'));
      await tester.pumpAndSettle();
      expect(find.text('Écris toi-même les concepts de cette image : elle sera gardée comme source.'), findsOneWidget);
      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'EIGRP');
      await tester.tap(find.text('Ajouter').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modeler 1 planète'));
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        final concept = await DriftConceptRepository(db).findByName('EIGRP');
        final evidence = await DriftSourceRepository(db).getEvidence(concept!.id);
        expect(evidence.single.source.localPath, photo);
      });
    });

    testWidgets('an unsure reading (often handwriting) is said plainly', (tester) async {
      await pumpApp(tester, overrides: [
        Provider<TextRecognitionService>.value(value: ScoredFake(['OSPF', 'RIP'], confidence: 0.3)),
      ]);
      await openOcr(tester);
      expect(find.textContaining('Lecture peu sûre (écriture à la main ?)'), findsOneWidget);
    });

    testWidgets('a sure reading says nothing about it', (tester) async {
      await pumpApp(tester, overrides: [
        Provider<TextRecognitionService>.value(value: ScoredFake(['OSPF', 'RIP'], confidence: 0.85)),
      ]);
      await openOcr(tester);
      expect(find.textContaining('Lecture peu sûre'), findsNothing);
    });
  });

  testWidgets('« Écrire » in the + sheet opens the concept form', (tester) async {
    await pumpApp(tester, reduceMotion: true);
    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écrire'));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau concept'), findsOneWidget);
  });

  testWidgets('the + sheet closes with its « Fermer » button', (tester) async {
    await pumpApp(tester, reduceMotion: true);
    await tester.tap(find.bySemanticsLabel('Capturer un concept'));
    await tester.pumpAndSettle();
    expect(find.text('Photographier'), findsOneWidget);
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Photographier'), findsNothing);
  });

  group('PDF import', () {
    test('a PDF is recognised by its name, whatever the case', () {
      expect(isPdfPath('/x/Cours 3.PDF'), isTrue);
      expect(isPdfPath('/x/tableau.jpg'), isFalse);
    });

    test('says honestly when only the first pages were read', () {
      CaptureInput pdf(int pages, int total) => CaptureInput(
            imagePaths: [for (var i = 1; i <= pages; i++) '/tmp/page_$i.png'],
            sourcePath: '/app/cours.pdf',
            sourceType: SourceType.pdf,
            pageCount: total,
          );
      expect(pdf(5, 12).partialReadNote, 'Seules les 5 premières pages sur 12 ont été lues.');
      expect(pdf(3, 3).partialReadNote, isNull);
      expect(CaptureInput.photo('/p.jpg').partialReadNote, isNull);
    });

    testWidgets('every page is read; the concepts keep the PDF as their source', (tester) async {
      final db = await pumpApp(tester, reduceMotion: true, overrides: [
        Provider<TextRecognitionService>.value(value: PagedRecognizer({
          '/tmp/page_1.png': ['OSPF'],
          '/tmp/page_2.png': ['RIP'],
        })),
      ]);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(
        Routes.captureOcr,
        extra: const CaptureInput(
          imagePaths: ['/tmp/page_1.png', '/tmp/page_2.png'],
          sourcePath: '/app/cours.pdf',
          sourceType: SourceType.pdf,
          pageCount: 12,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Seules les 2 premières pages sur 12 ont été lues.'), findsOneWidget);
      expect(find.text('Modeler 2 planètes'), findsOneWidget); // one concept per page
      await tester.tap(find.text('Modeler 2 planètes'));
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        final rip = await DriftConceptRepository(db).findByName('RIP');
        final source = (await DriftSourceRepository(db).getEvidence(rip!.id)).single.source;
        expect(source.type, SourceType.pdf);
        expect(source.localPath, '/app/cours.pdf');
      });
    });

    testWidgets('when the screen closes, the rendered pages are deleted; a photo is kept', (tester) async {
      final pdfs = RecordingPdfRenderer();
      await pumpApp(tester, reduceMotion: true, overrides: [
        Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF'])),
        Provider<PdfPageRenderer>.value(value: pdfs),
      ]);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

      router.push(Routes.captureOcr, extra: CaptureInput.photo(photo));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(pdfs.discarded, isEmpty); // the photo is the concept's source

      const pages = ['/tmp/pdf_pages_1/page_1.png', '/tmp/pdf_pages_1/page_2.png'];
      router.push(Routes.captureOcr,
          extra: const CaptureInput(imagePaths: pages, sourcePath: '/app/cours.pdf', sourceType: SourceType.pdf));
      await tester.pumpAndSettle();
      expect(pdfs.discarded, isEmpty); // still needed while the screen is open
      router.pop();
      await tester.pumpAndSettle();
      expect(pdfs.discarded, [pages]);
    });
  });
}

/// Records which page images were discarded.
class RecordingPdfRenderer implements PdfPageRenderer {
  final discarded = <List<String>>[];

  @override
  Future<({List<String> imagePaths, int pageCount})> renderPages(String pdfPath, {int maxPages = maxPdfPages}) async =>
      (imagePaths: ['/tmp/pdf_pages_1/page_1.png', '/tmp/pdf_pages_1/page_2.png'], pageCount: 2);

  @override
  Future<void> discardPages(List<String> imagePaths) async => discarded.add(imagePaths);
}

/// Different lines for each page image.
class PagedRecognizer implements TextRecognitionService {
  PagedRecognizer(this.pages);

  final Map<String, List<String>> pages;

  @override
  Future<List<String>> recognizeLines(String imagePath) async => pages[imagePath] ?? const [];
}

/// Fails [failures] times, then reads [lines]; records each image it was asked to read.
class FlakyRecognizer implements TextRecognitionService {
  FlakyRecognizer({required this.failures, this.lines = const [], this.error});

  int failures;
  final List<String> lines;
  final Object? error;
  final calls = <String>[];

  @override
  Future<List<String>> recognizeLines(String imagePath) async {
    calls.add(imagePath);
    if (failures > 0) {
      failures--;
      throw error ?? StateError('ML Kit error');
    }
    return lines;
  }
}

/// A recognizer that also says how sure it is, like the app's.
class ScoredFake implements ScoredTextRecognition {
  ScoredFake(this.lines, {required this.confidence});

  final List<String> lines;
  final double confidence;

  @override
  Future<TextReading> read(String imagePath, {ReadingPriority priority = ReadingPriority.student}) async =>
      TextReading(lines, meanConfidence: confidence);

  @override
  Future<List<String>> recognizeLines(String imagePath) async => lines;
}
