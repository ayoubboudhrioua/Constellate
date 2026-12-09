import 'package:intl/intl.dart';

import '../../../core/domain/source.dart';

/// CSV and Markdown exports: a readable view of the student's concepts, for a
/// spreadsheet or a notes app. The JSON export stays the full backup; these
/// two carry no ids, no file path, no setting and no gallery bookkeeping.

/// The CSV separator. French Excel (and LibreOffice in French) splits a CSV on
/// « ; » because « , » is the decimal comma there: with « , » the whole row
/// would land in one column.
const String csvSeparator = ';';

/// The byte-order mark: without it, Excel reads UTF-8 as Windows-1252 and
/// « Métrique » becomes « MÃ©trique ».
const String utf8Bom = '﻿';

/// One concept, already in words (the collector turns statuses and relations
/// into French; this file only lays them out).
class ExportConcept {
  const ExportConcept({
    required this.name,
    required this.definition,
    required this.courseNames,
    this.courseIds = const [],
    required this.status,
    required this.box,
    required this.nextReview,
    this.relations = const [],
    this.sources = const [],
  });

  final String name;
  final String definition;
  final List<String> courseNames;

  /// The same courses, to place the concept under them in the Markdown (two
  /// courses may share a name).
  final List<String> courseIds;

  /// « Nouveau », « Fragile », « À revoir », « Stable » or « À jour ».
  final String status;
  final int box;
  final DateTime nextReview;

  /// « Nécessite Table de routage », « S'oppose à RIP »…
  final List<String> relations;

  /// One entry per source (never a path).
  final List<ExportSource> sources;
}

/// Where a concept came from: the kind of source and its date.
class ExportSource {
  const ExportSource(this.type, this.createdAt);

  final SourceType type;
  final DateTime createdAt;
}

/// A course and whether it is archived (its concepts come from [ExportConcept.courseNames]).
class ExportCourse {
  const ExportCourse(this.id, this.name, {this.archived = false});

  final String id;
  final String name;
  final bool archived;
}

String _two(int n) => n.toString().padLeft(2, '0');
String _isoDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// « constellate-concepts-2026-12-02.csv »
String csvFileName(DateTime now) => 'constellate-concepts-${_isoDate(now)}.csv';

/// « constellate-2026-12-02.md »
String markdownFileName(DateTime now) => 'constellate-${_isoDate(now)}.md';

/// One CSV field, RFC 4180: quoted when it holds the separator, a quote or a
/// line break; quotes doubled. A field that starts like a formula (= + - @,
/// tab, CR) gets a leading « ' » so a spreadsheet shows it as text instead of
/// running it (OCR text can come from any photo or shared file).
String csvField(String value) {
  var text = value;
  if (text.isNotEmpty && '=+-@\t\r'.contains(text[0])) text = "'$text";
  final needsQuotes = text.contains(csvSeparator) || text.contains('"') || text.contains('\n') || text.contains('\r');
  return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
}

/// The CSV columns, in French.
const List<String> csvHeader = [
  'nom',
  'définition',
  'cours',
  'statut',
  'boîte',
  'prochaine révision',
  'nombre de sources',
];

/// One row per concept, header first. UTF-8 with BOM, « ; », CRLF line ends
/// (RFC 4180). Dates as `2026-12-03` (unambiguous, sorts well).
String buildConceptsCsv(List<ExportConcept> concepts) {
  final lines = [
    csvHeader.map(csvField).join(csvSeparator),
    for (final c in concepts)
      [
        c.name,
        c.definition,
        c.courseNames.join(', '),
        c.status,
        '${c.box}',
        _isoDate(c.nextReview),
        '${c.sources.length}',
      ].map(csvField).join(csvSeparator),
  ];
  return '$utf8Bom${lines.join('\r\n')}\r\n';
}

/// « Photo du 3 déc. », « PDF du 3 déc. », « Notes tapées du 3 déc. ».
String describeSource(ExportSource source) {
  final day = DateFormat('d MMM', 'fr_FR').format(source.createdAt);
  return switch (source.type) {
    SourceType.photo => 'Photo du $day',
    SourceType.pdf => 'PDF du $day',
    SourceType.manual => 'Notes tapées du $day',
  };
}

/// Keeps a text from turning into Markdown it does not mean: emphasis, links
/// and HTML are escaped, and a line that would start a heading, list or quote
/// is escaped at its start. Line breaks are kept (as hard breaks).
String markdownText(String text) {
  final escaped = text.replaceAllMapped(RegExp(r'[\\`*_\[\]<>|]'), (m) => '\\${m[0]}');
  return escaped
      .split(RegExp(r'\r?\n'))
      .map((line) => line.replaceFirstMapped(RegExp(r'^(\s*)([#>+-]|\d+\.)'), (m) => '${m[1]}\\${m[2]}'))
      .join('  \n');
}

/// The whole export as Markdown: one `##` section per course (in [courses]
/// order), its concepts by name, then « Sans cours » if some concepts have none.
String buildStudyMarkdown({
  required List<ExportCourse> courses,
  required List<ExportConcept> concepts,
  required DateTime exportedAt,
}) {
  final out = StringBuffer()
    ..writeln('# Constellate · mes cours')
    ..writeln()
    ..writeln('Exporté le ${DateFormat('d MMMM y', 'fr_FR').format(exportedAt)}.');
  final sorted = [...concepts]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  void section(String title, List<ExportConcept> inIt) {
    out
      ..writeln()
      ..writeln('## ${markdownText(title)}');
    if (inIt.isEmpty) {
      out
        ..writeln()
        ..writeln('_Aucun concept dans ce cours pour l\'instant._');
    }
    for (final c in inIt) {
      out
        ..writeln()
        ..writeln('### ${markdownText(c.name.replaceAll(RegExp(r'\s+'), ' '))}')
        ..writeln()
        ..writeln(c.definition.trim().isEmpty ? '_Pas encore de définition._' : markdownText(c.definition.trim()))
        ..writeln()
        ..writeln('- Statut : ${c.status} (boîte ${c.box}, '
            'prochaine révision le ${DateFormat('d MMM y', 'fr_FR').format(c.nextReview)})');
      if (c.relations.isNotEmpty) out.writeln('- Relations : ${c.relations.map(markdownText).join(' ; ')}');
      if (c.sources.isNotEmpty) out.writeln('- Sources : ${c.sources.map(describeSource).join(' ; ')}');
    }
  }

  for (final course in courses) {
    section(course.archived ? '${course.name} (archivé)' : course.name,
        [for (final c in sorted) if (c.courseIds.contains(course.id)) c]);
  }
  final orphans = [for (final c in sorted) if (c.courseIds.isEmpty) c];
  if (orphans.isNotEmpty) section('Sans cours', orphans);
  return out.toString();
}
