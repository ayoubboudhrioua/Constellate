import 'dart:convert';
import 'dart:io';

import 'package:constellate/core/domain/source.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/concept_detail/data/drift_relation_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:constellate/features/settings/data/share_plus_data_exporter.dart';
import 'package:constellate/features/settings/domain/data_export.dart';
import 'package:constellate/features/settings/domain/study_export.dart';
import 'package:constellate/features/settings/presentation/study_export_collector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

class FakeTextExporter implements TextFileExporter {
  String? fileName;
  String? text;
  String? mimeType;

  @override
  Future<void> shareText({required String fileName, required String text, required String mimeType}) async {
    this.fileName = fileName;
    this.text = text;
    this.mimeType = mimeType;
  }
}

ExportConcept concept(
  String name, {
  String definition = 'Une définition.',
  List<String> courseIds = const ['ip'],
  List<String> courseNames = const ['Réseaux IP'],
  List<String> relations = const [],
  List<ExportSource> sources = const [],
}) =>
    ExportConcept(
      name: name,
      definition: definition,
      courseIds: courseIds,
      courseNames: courseNames,
      status: 'À revoir',
      box: 2,
      nextReview: DateTime(2026, 12, 3, 9),
      relations: relations,
      sources: sources,
    );

/// The CSV rows without the BOM, split on CRLF (fields may hold a bare « \n »).
List<String> rows(String csv) => csv.substring(1).split('\r\n')..removeLast();

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  group('CSV fields (RFC 4180, « ; »)', () {
    test('plain text stays as it is', () => expect(csvField('Métrique'), 'Métrique'));
    test('a « ; » inside is quoted', () => expect(csvField('sauts ; délai'), '"sauts ; délai"'));
    test('quotes are doubled', () => expect(csvField('le « plus court » "chemin"'), '"le « plus court » ""chemin"""'));
    test('a line break is kept inside quotes', () => expect(csvField('ligne 1\nligne 2'), '"ligne 1\nligne 2"'));
    test('a comma needs no quotes with « ; »', () => expect(csvField('sauts, délai'), 'sauts, délai'));
    test('a formula is shown as text, not run', () {
      expect(csvField('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
      expect(csvField('+33 6'), '\'+33 6');
      expect(csvField('-1'), '\'-1');
      expect(csvField('@cmd'), '\'@cmd');
    });
  });

  group('concepts CSV', () {
    test('BOM, French header, one row per concept, CRLF', () {
      final csv = buildConceptsCsv([
        concept('Métrique', definition: 'Coût d\'une route (sauts ; bande passante ; délai).', sources: [
          ExportSource(SourceType.photo, DateTime(2026, 12, 3)),
          ExportSource(SourceType.pdf, DateTime(2026, 12, 4)),
        ]),
      ]);
      expect(csv.startsWith(utf8Bom), isTrue);
      expect(utf8.encode(csv).take(3), [0xEF, 0xBB, 0xBF]); // what Excel looks for
      expect(rows(csv), [
        'nom;définition;cours;statut;boîte;prochaine révision;nombre de sources',
        'Métrique;"Coût d\'une route (sauts ; bande passante ; délai).";Réseaux IP;À revoir;2;2026-12-03;2',
      ]);
    });

    test('several courses in one field; a definition on two lines stays in its row', () {
      final csv = buildConceptsCsv([
        concept('Handover',
            definition: 'Transfert d\'une communication.\nQuand l\'abonné se déplace.',
            courseNames: ['Réseaux cellulaires', 'Réseaux IP']),
      ]);
      expect(rows(csv)[1],
          'Handover;"Transfert d\'une communication.\nQuand l\'abonné se déplace.";Réseaux cellulaires, Réseaux IP;À revoir;2;2026-12-03;0');
    });

    test('file name', () => expect(csvFileName(DateTime(2026, 12, 2, 10)), 'constellate-concepts-2026-12-02.csv'));
  });

  group('Markdown', () {
    final courses = [const ExportCourse('ip', 'Réseaux IP'), const ExportCourse('cell', 'Réseaux cellulaires')];

    test('grouped by course, concepts by name, relations and sources in words', () {
      final md = buildStudyMarkdown(courses: courses, exportedAt: DateTime(2026, 12, 2), concepts: [
        concept('RIP', relations: ['S\'oppose à OSPF'], sources: [ExportSource(SourceType.photo, DateTime(2026, 12, 3))]),
        concept('OSPF', relations: ['Nécessite Table de routage', 'S\'oppose à RIP']),
      ]);
      expect(md, contains('# Constellate · mes cours'));
      expect(md, contains('Exporté le 2 décembre 2026.'));
      expect(md.indexOf('## Réseaux IP'), lessThan(md.indexOf('### OSPF')));
      expect(md.indexOf('### OSPF'), lessThan(md.indexOf('### RIP')));
      expect(md, contains('- Relations : Nécessite Table de routage ; S\'oppose à RIP'));
      expect(md, contains('- Sources : Photo du 3 déc.'));
      expect(md, contains('- Statut : À revoir (boîte 2, prochaine révision le 3 déc. 2026)'));
    });

    test('an empty course says so; concepts without a course go to « Sans cours »', () {
      final md = buildStudyMarkdown(courses: courses, exportedAt: DateTime(2026, 12, 2), concepts: [
        concept('Routage'),
        concept('Orpheline', courseIds: [], courseNames: []),
      ]);
      final cellular = md.substring(md.indexOf('## Réseaux cellulaires'));
      expect(cellular, contains('_Aucun concept dans ce cours pour l\'instant._'));
      expect(md, contains('## Sans cours'));
      expect(md.indexOf('## Sans cours'), lessThan(md.indexOf('### Orpheline')));
    });

    test('two courses with the same name each get their own concepts', () {
      final md = buildStudyMarkdown(
        courses: [const ExportCourse('a', 'Maths'), const ExportCourse('b', 'Maths', archived: true)],
        exportedAt: DateTime(2026, 12, 2),
        concepts: [concept('Dérivée', courseIds: ['a'], courseNames: ['Maths'])],
      );
      expect('### Dérivée'.allMatches(md), hasLength(1));
      expect(md, contains('## Maths (archivé)'));
    });

    test('the student\'s text cannot turn into headings, lists or links', () {
      final md = buildStudyMarkdown(courses: courses, exportedAt: DateTime(2026, 12, 2), concepts: [
        concept('C# *génériques*', definition: '# pas un titre\n- pas une liste\n[lien](http://x)'),
      ]);
      expect(md, contains('### C# \\*génériques\\*'));
      expect(md, contains('\\# pas un titre  \n\\- pas une liste  \n\\[lien\\](http://x)'));
    });

    test('kinds of source', () {
      final day = DateTime(2026, 12, 3);
      expect(describeSource(ExportSource(SourceType.photo, day)), 'Photo du 3 déc.');
      expect(describeSource(ExportSource(SourceType.pdf, day)), 'PDF du 3 déc.');
      expect(describeSource(ExportSource(SourceType.manual, day)), 'Notes tapées du 3 déc.');
    });

    test('file name', () => expect(markdownFileName(DateTime(2026, 12, 2, 10)), 'constellate-2026-12-02.md'));
  });

  test('the demo, collected: every concept, its status, relations and sources, no path', () async {
    final db = newTestDatabase();
    addTearDown(db.close);
    await seedDemo(db);
    final data = await collectStudyExport(
      reviews: DriftReviewRepository(db),
      courses: DriftCourseRepository(db, now: () => testNow),
      relations: DriftRelationRepository(db, now: () => testNow),
      sources: DriftSourceRepository(db, now: () => testNow),
      now: testNow,
    );
    expect(data.concepts, hasLength(12));
    expect(data.courses.map((c) => c.name), ['Réseaux IP', 'Réseaux cellulaires']);
    final ospf = data.concepts.firstWhere((c) => c.name == 'OSPF');
    expect(ospf.status, 'Nouveau');
    expect(ospf.courseNames, ['Réseaux IP']);
    expect(ospf.relations, ['Contient Métrique', 'Nécessite Table de routage', 'S\'oppose à RIP']);
    expect(ospf.sources, hasLength(1)); // the demo's typed notes
    expect(data.concepts.firstWhere((c) => c.name == 'Table de routage').status, 'Fragile');

    final md = buildStudyMarkdown(courses: data.courses, concepts: data.concepts, exportedAt: testNow);
    expect(md, contains('- Sources : Notes tapées du 2 déc.'));
    expect(md, isNot(contains('/'))); // no file path anywhere
  });

  test('the cache cleanup also removes earlier CSV and Markdown exports', () async {
    final temp = await Directory.systemTemp.createTemp('constellate_text_export_');
    addTearDown(() => temp.delete(recursive: true));
    for (final name in ['constellate-concepts-2026-12-01.csv', 'constellate-2026-12-01.md', 'notes.md', 'constellate-notes.md']) {
      await File('${temp.path}/$name').writeAsString('x');
    }
    await SharePlusDataExporter.deleteOldExports(temp);
    expect(temp.listSync().map((e) => e.path.split(RegExp(r'[/\\]')).last).toList()..sort(),
        ['constellate-notes.md', 'notes.md']);
  });

  testWidgets('Réglages: « Exporter mes concepts (CSV) » shares the table', (tester) async {
    final exporter = FakeTextExporter();
    await pumpApp(tester, location: Routes.settings, seed: seedDemo, overrides: [
      Provider<TextFileExporter>.value(value: exporter),
    ]);

    await scrollTo(tester, find.text('Exporter mes concepts (CSV)'));
    await tester.tap(find.text('Exporter mes concepts (CSV)'));
    await tester.pumpAndSettle();

    expect(exporter.fileName, 'constellate-concepts-2026-12-02.csv');
    expect(exporter.mimeType, 'text/csv');
    expect(exporter.text!.startsWith(utf8Bom), isTrue);
    expect(rows(exporter.text!), hasLength(13)); // header + 12 demo concepts
  });

  testWidgets('Réglages: « Exporter en fiches (Markdown) » shares the courses as text', (tester) async {
    final exporter = FakeTextExporter();
    await pumpApp(tester, location: Routes.settings, seed: seedDemo, overrides: [
      Provider<TextFileExporter>.value(value: exporter),
    ]);

    await scrollTo(tester, find.text('Exporter en fiches (Markdown)'));
    await tester.tap(find.text('Exporter en fiches (Markdown)'));
    await tester.pumpAndSettle();

    expect(exporter.fileName, 'constellate-2026-12-02.md');
    expect(exporter.mimeType, 'text/markdown');
    expect(exporter.text, contains('## Réseaux cellulaires'));
    expect(exporter.text, contains('### Handover'));
  });
}
