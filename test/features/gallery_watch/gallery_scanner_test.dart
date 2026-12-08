import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/domain/grade.dart';
import 'package:constellate/core/settings/gallery_watch_settings.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/capture/domain/capture_importer.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/gallery_watch/data/drift_gallery_repository.dart';
import 'package:constellate/features/gallery_watch/domain/course_vocabulary.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_item.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_scanner.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_source.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_watch_service.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/library/domain/concept_editor.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_gallery_source.dart';
import '../../helpers/pump_app.dart' show seedDemo;
import '../../helpers/test_database.dart';

/// ML Kit without a phone: the lines of each gallery file, by asset id.
class FakeOcr implements TextRecognitionService {
  FakeOcr(this.textById);

  final Map<String, List<String>> textById;
  final read = <String>[];

  /// Runs while a photo is being read (to cancel a scan mid-way).
  void Function(String assetId)? onRead;

  @override
  Future<List<String>> recognizeLines(String imagePath) async {
    final id = imagePath.split('/').last.replaceAll('.jpg', '');
    read.add(id);
    onRead?.call(id);
    final lines = textById[id];
    if (lines == null) throw StateError('unreadable');
    return lines;
  }
}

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

/// A board photo of « Réseaux IP »: « Table de routage » exists in the course,
/// « BGP » and « Route statique » are new, « Handover » exists in another course.
const board = [
  'Table de routage : liste des routes connues',
  'BGP : protocole entre systèmes autonomes',
  'Route statique : route écrite à la main',
  'Handover : passage d\'une antenne à une autre',
];
const chat = ['slt ça va ?', 'tkt on se voit ce soir', 'ok à demain'];

void main() {
  final switchOn = DateTime(2026, 12, 8, 9);
  final now = DateTime(2026, 12, 8, 12);
  late AppDatabase db;
  late FakeGallerySource gallery;
  late FakeOcr ocr;
  late RecordingPhotoStore photos;
  late DriftGalleryRepository repository;
  late GalleryScanner scanner;
  late List<String> deletedFiles;
  var settings = GalleryWatchSettings(enabled: true, watchFrom: switchOn);

  setUp(() async {
    db = newTestDatabase();
    await seedDemo(db, now: switchOn);
    gallery = FakeGallerySource(state: GalleryAccess.granted);
    ocr = FakeOcr({});
    photos = RecordingPhotoStore();
    deletedFiles = [];
    settings = GalleryWatchSettings(enabled: true, watchFrom: switchOn);
    final concepts = DriftConceptRepository(db);
    final courses = DriftCourseRepository(db, now: () => now);
    repository = DriftGalleryRepository(db, concepts: concepts);
    scanner = GalleryScanner(
      source: gallery,
      recognizer: ocr,
      repository: repository,
      photos: photos,
      importer: CaptureImporter(
        editor: ConceptEditor(concepts, courses, now: () => now),
        courses: courses,
        sources: DriftSourceRepository(db, now: () => now),
      ),
      vocabulary: () => loadCourseVocabulary(courses, concepts),
      now: () => now,
      deleteFile: (path) async => deletedFiles.add(path),
    );
  });
  tearDown(() => db.close());

  Future<ScanReport> scan({bool Function()? cancelled}) => scanner.scan(
        settings: settings,
        access: GalleryAccess.granted,
        readFrom: switchOn,
        isCancelled: cancelled ?? () => false,
      );

  Future<String> courseId(String name) async =>
      (await DriftCourseRepository(db).getCourses()).firstWhere((c) => c.name == name).id;
  Future<Set<String>> conceptsIn(String course) async {
    final id = await courseId(course);
    final names = {for (final c in await DriftConceptRepository(db).getAll()) c.id: c.name};
    return {
      for (final l in await DriftCourseRepository(db).getLinks())
        if (l.courseId == id) names[l.conceptId]!,
    };
  }

  Future<int> sourceCount() async => (await db.select(db.sources).get()).length;

  test('a board photo is added to its course, and remembered', () async {
    gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
    ocr.textById['b1'] = board;
    final sourcesBefore = await sourceCount();

    final report = await scan();

    expect(report.added, 1);
    expect(photos.kept, ['/gallery/b1.jpg']); // copied only once judged course material
    expect(await conceptsIn('Réseaux IP'), containsAll(['BGP', 'Route statique', 'Table de routage', 'Handover']));
    expect(await sourceCount(), sourcesBefore + 1);
    final item = (await repository.getItem('b1'))!;
    expect(item.verdict, GalleryVerdict.autoAdded);
    expect(item.courseId, await courseId('Réseaux IP'));
    expect(item.createdConceptIds, hasLength(2)); // BGP, Route statique
    expect(item.linkedConceptIds, hasLength(1)); // Handover, new in this course
    expect(item.pending, isNull);
  });

  test('a second scan reads nothing again', () async {
    gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
    ocr.textById['b1'] = board;
    await scan();
    final sourcesAfterFirst = await sourceCount();

    final again = await scan();

    expect(again.read, 0);
    expect(ocr.read, ['b1']);
    expect(await sourceCount(), sourcesAfterFirst);
  });

  test('photos taken before the switch-on are not read', () async {
    gallery.assets.add(cameraPhoto('old', DateTime(2026, 12, 7)));
    ocr.textById['old'] = board;
    expect((await scan()).read, 0);
    expect(ocr.read, isEmpty);
  });

  test('at most 15 photos per scan, oldest first; the rest waits for the next scan', () async {
    for (var i = 0; i < 20; i++) {
      final id = 'c$i';
      gallery.assets.add(cameraPhoto(id, DateTime(2026, 12, 8, 10, i)));
      ocr.textById[id] = chat;
    }
    final first = await scan();
    expect(first.read, maxPhotosPerScan);
    expect(first.morePhotosWaiting, isTrue);
    expect(ocr.read.first, 'c0');

    final second = await scan();
    expect(second.read, 5);
    expect(second.morePhotosWaiting, isFalse);
  });

  test('cancelled while a photo is read: nothing of it is saved, it is read next time', () async {
    gallery.assets
      ..add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)))
      ..add(cameraPhoto('b2', DateTime(2026, 12, 8, 11)));
    ocr.textById['b1'] = board;
    ocr.textById['b2'] = ['OSPF : protocole à état de liens', 'Zone : groupe de routeurs OSPF', 'RIP'];
    var cancelled = false;
    ocr.onRead = (id) => cancelled = id == 'b2'; // the app goes to the background now
    final sourcesBefore = await sourceCount();

    final report = await scan(cancelled: () => cancelled);

    expect(report.cancelled, isTrue);
    expect(report.added, 1);
    expect(await repository.getItem('b2'), isNull);
    expect(await sourceCount(), sourcesBefore + 1); // only b1's
    expect(photos.kept, ['/gallery/b1.jpg']);
    expect(await repository.seenIds(), {'b1'});
  });

  test('an ignored photo leaves no source, no copy and no text', () async {
    gallery.assets.add(screenshot('chat', DateTime(2026, 12, 8, 10)));
    ocr.textById['chat'] = chat;
    final sourcesBefore = await sourceCount();

    final report = await scan();

    expect(report.ignored, 1);
    expect(photos.kept, isEmpty);
    expect(await sourceCount(), sourcesBefore);
    final row = await (db.select(db.galleryItems)..where((g) => g.assetId.equals('chat'))).getSingle();
    expect(row.verdict, 'ignored');
    expect(row.pendingJson, isNull);
    expect(row.sourceId, isNull);
    for (final text in [row.reason, row.createdConceptIds ?? '', row.linkedConceptIds ?? '']) {
      expect(text, isNot(contains('tkt')));
    }
  });

  test('an unreadable file is remembered as unreadable', () async {
    gallery.assets.add(cameraPhoto('broken', DateTime(2026, 12, 8, 10)));
    expect((await scan()).unreadable, 1);
    expect((await repository.getItem('broken'))!.verdict, GalleryVerdict.unreadable);
  });

  test('mode « Me demander »: a sure photo waits in « À vérifier », checked', () async {
    settings = settings.copyWith(mode: GalleryWatchMode.ask);
    gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
    ocr.textById['b1'] = board;

    final report = await scan();

    expect(report.pending, 1);
    expect(photos.kept, isEmpty);
    final pending = (await repository.getItem('b1'))!.pending!;
    expect(pending.checked, isTrue);
    expect(pending.courseId, await courseId('Réseaux IP'));
    expect(pending.concepts.map((c) => c.name), containsAll(['BGP', 'Route statique']));

    // « Modeler »: imported into the course the student kept.
    expect(await scanner.importPending('b1', courseId: pending.courseId), isTrue);
    expect(await conceptsIn('Réseaux IP'), contains('BGP'));
    final item = (await repository.getItem('b1'))!;
    expect(item.verdict, GalleryVerdict.imported);
    expect(item.pending, isNull);
  });

  group('« Retirer »', () {
    setUp(() async {
      gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
      ocr.textById['b1'] = board;
      await scan();
    });

    Future<String?> conceptId(String name) async => (await DriftConceptRepository(db).findByName(name))?.id;

    test('created concepts go; existing ones stay; links it made are undone', () async {
      final sourcesBefore = await sourceCount();
      final keptCopy = await repository.undoImport('b1');

      expect(keptCopy, '/app/photos/1.jpg');
      expect(await conceptId('BGP'), isNull);
      expect(await conceptId('Route statique'), isNull);
      expect(await conceptId('Table de routage'), isNotNull);
      expect(await conceptsIn('Réseaux IP'), contains('Table de routage')); // it was in the course before
      expect(await conceptsIn('Réseaux IP'), isNot(contains('Handover'))); // linked by the import: unlinked
      expect(await conceptsIn('Réseaux cellulaires'), contains('Handover'));
      expect(await sourceCount(), sourcesBefore - 1);
      expect((await repository.getItem('b1'))!.verdict, GalleryVerdict.dismissed);
    });

    test('a created concept that was reviewed stays', () async {
      final reviews = DriftReviewRepository(db);
      final bgp = (await reviews.getReviewInfos()).firstWhere((i) => i.concept.name == 'BGP');
      await reviews.recordGrade(reviewItemId: bgp.reviewItemId, grade: Grade.good, at: now);

      await repository.undoImport('b1');

      expect(await conceptId('BGP'), isNotNull);
      expect(await conceptId('Route statique'), isNull);
    });
  });

  group('GalleryWatchService', () {
    late GalleryWatchService service;

    setUp(() {
      service = GalleryWatchService(
        source: gallery,
        repository: repository,
        scanner: scanner,
        settings: () => settings,
        saveSettings: (value) async => settings = value,
        now: () => now,
      );
    });
    tearDown(() => service.dispose());

    test('off, or no access: nothing is read', () async {
      gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
      ocr.textById['b1'] = board;
      settings = settings.copyWith(enabled: false);
      expect(await service.scan(), isNull);
      settings = settings.copyWith(enabled: true);
      gallery.state = GalleryAccess.denied;
      expect(await service.scan(), isNull);
      expect(ocr.read, isEmpty);
    });

    test('the banner counts add up until seen; the plugin cache is cleared after each scan', () async {
      gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
      ocr.textById['b1'] = board;
      await service.scan();
      expect(service.status.newlyAdded, 1);
      expect(service.status.hasNews, isTrue);
      expect(gallery.clearCacheCalls, 1);

      service.markNewsSeen();
      expect(service.status.hasNews, isFalse);
    });

    test('a scan asked during a scan runs right after it', () async {
      gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
      ocr.textById['b1'] = board;
      ocr.onRead = (id) {
        if (id == 'b1') {
          // A new photo arrives while the first one is read.
          gallery.assets.add(cameraPhoto('b2', DateTime(2026, 12, 8, 11)));
          ocr.textById['b2'] = chat;
          service.scan();
        }
      };
      await service.scan();
      expect(ocr.read, ['b1', 'b2']);
    });

    test('« Analyser aussi les 7 derniers jours » reads last week\'s photos', () async {
      gallery.assets.add(cameraPhoto('week', DateTime(2026, 12, 3)));
      gallery.assets.add(cameraPhoto('month', DateTime(2026, 11, 20)));
      ocr.textById['week'] = chat;
      ocr.textById['month'] = chat;
      await service.scan(lastWeek: true);
      expect(ocr.read, ['week']);
    });

    test('« selected photos only »: the chosen photos are read whatever their date', () async {
      gallery.state = GalleryAccess.limited;
      gallery.assets.add(cameraPhoto('chosen', DateTime(2026, 6, 1)));
      ocr.textById['chosen'] = chat;
      await service.scan();
      expect(ocr.read, ['chosen']);
    });

    test('« Oublier les photos ignorées » forgets them and starts watching from now', () async {
      gallery.assets.add(cameraPhoto('c1', DateTime(2026, 12, 8, 10)));
      ocr.textById['c1'] = chat;
      await service.scan();
      expect(await service.forgetIgnored(), 1);
      expect(await repository.seenIds(), isEmpty);
      expect(settings.watchFrom, now);
      await service.scan();
      expect(ocr.read, ['c1']); // not read again
    });

    test('« Retirer » deletes the app\'s copy of the photo', () async {
      gallery.assets.add(cameraPhoto('b1', DateTime(2026, 12, 8, 10)));
      ocr.textById['b1'] = board;
      await service.scan();
      await service.undo('b1');
      expect(deletedFiles, ['/app/photos/1.jpg']);
    });

    test('« Lire quand même » rescues an ignored photo into « À vérifier »', () async {
      gallery.assets.add(cameraPhoto('p1', DateTime(2026, 12, 8, 10)));
      // Two chat words: personal for the rules, but it does name a notion.
      ocr.textById['p1'] = ['Masque de sous-réseau', 'slt', 'tkt'];
      await service.scan();
      expect((await repository.getItem('p1'))!.verdict, GalleryVerdict.ignored);

      expect(await service.readAgain('p1'), isTrue);
      final item = (await repository.getItem('p1'))!;
      expect(item.verdict, GalleryVerdict.pending);
      expect(item.pending!.concepts.map((c) => c.name), contains('Masque de sous-réseau'));
      expect(item.pending!.checked, isFalse);
    });
  });
}
