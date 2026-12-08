import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:constellate/app.dart';
import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/core/settings/gallery_watch_settings.dart';
import 'package:constellate/features/capture/data/drift_source_repository.dart';
import 'package:constellate/features/concept_detail/data/drift_relation_repository.dart';
import 'package:constellate/features/gallery_watch/data/photo_manager_gallery_source.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_asset.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_source.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:constellate/features/library/data/drift_course_repository.dart';
import 'package:constellate/features/onboarding/domain/demo_seeder.dart';
import 'package:constellate/features/review/data/drift_review_repository.dart';
import 'package:constellate/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:photo_manager/photo_manager.dart';

// « Photos de cours automatiques » on a real Android build: a board photo is
// drawn here, saved into the gallery (DCIM/Camera), then found by the start
// scan, read by ML Kit, and added to « Réseaux IP »; « Retirer » undoes it.
//
//   flutter test integration_test/gallery_watch_test.dart -d <device>
//
// No permission dialog: Android lets an app see the photos it saved itself,
// so the real source is only told to report « granted » (the dialog is the
// manual checklist's job, section P). The test photo stays in the emulator's
// gallery; remove it with: adb shell rm /sdcard/DCIM/Camera/constellate_board_*.png

/// The real gallery, with the permission answer skipped (see above).
class SavedByThisApp implements GallerySource {
  const SavedByThisApp();

  static const _real = PhotoManagerGallerySource();

  @override
  Future<GalleryAccess> access() async => GalleryAccess.granted;

  @override
  Future<GalleryAccess> requestAccess() async => GalleryAccess.granted;

  @override
  Future<List<GalleryAsset>> listSince(DateTime? since, {required int offset, required int limit}) =>
      _real.listSince(since, offset: offset, limit: limit);

  @override
  Future<String?> filePath(String assetId) => _real.filePath(assetId);

  @override
  Future<Uint8List?> thumbnail(String assetId) => _real.thumbnail(assetId);

  @override
  Stream<void> changes() => const Stream.empty();

  @override
  Future<void> chooseMorePhotos() async {}

  @override
  Future<void> openSystemSettings() async {}

  @override
  Future<void> clearCache() => _real.clearCache();
}

/// A whiteboard: black text on white, 1200 × 1600 (the short side passes the 600 px rule).
Future<Uint8List> drawBoard(List<String> lines) async {
  const width = 1200.0;
  const height = 1600.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawRect(const Rect.fromLTWH(0, 0, width, height), Paint()..color = Colors.white);
  var top = 160.0;
  for (final line in lines) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 56))
      ..pushStyle(ui.TextStyle(color: Colors.black))
      ..addText(line);
    final paragraph = builder.build()..layout(const ui.ParagraphConstraints(width: width - 160));
    canvas.drawParagraph(paragraph, Offset(80, top));
    top += paragraph.height + 80;
  }
  final image = await recorder.endRecording().toImage(width.toInt(), height.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

/// Pumps frames until [finder] shows up: the scan runs on real I/O (ML Kit, files).
Future<void> pumpUntilFound(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Not found within $timeout: $finder');
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await tester.pump();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a board photo in the gallery becomes planets, and « Retirer » undoes it', (tester) async {
    Intl.defaultLocale = 'fr_FR';
    await initializeDateFormatting('fr_FR');
    final switchedOn = DateTime.now().subtract(const Duration(minutes: 5));

    // 1. The student photographs the board (taken after switching the feature on).
    final board = await drawBoard([
      'Table de routage : liste des routes connues',
      'OSPF : protocole à état de liens',
      'BGP : protocole entre systèmes autonomes',
    ]);
    final saved = await PhotoManager.editor.saveImage(
      board,
      filename: 'constellate_board_${DateTime.now().millisecondsSinceEpoch}.png',
      relativePath: 'DCIM/Camera',
    );
    expect(saved.id, isNotEmpty);

    // 2. The app opens with « Réseaux IP » and the feature on, in automatic mode.
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    DateTime now() => DateTime.now();
    final concepts = DriftConceptRepository(db);
    final courses = DriftCourseRepository(db, now: now);
    await DemoSeeder(
      concepts: concepts,
      courses: courses,
      relations: DriftRelationRepository(db, now: now),
      reviews: DriftReviewRepository(db),
      sources: DriftSourceRepository(db, now: now),
      now: now,
    ).seed();
    final settings = await AppSettings.load(InMemorySettingsStore({
      'onboardingDone': 'true',
      'reduceMotion': 'true',
      'galleryWatch': GalleryWatchSettings(enabled: true, watchFrom: switchedOn).encode(),
    }));
    await tester.pumpWidget(ConstellateApp(
      settings: settings,
      providers: buildProviders(db, gallery: const SavedByThisApp()),
      initialLocation: Routes.today,
    ));

    // 3. The start scan finds it, reads it on the phone, and files it.
    await pumpUntilFound(tester, find.text('1 photo de cours ajoutée'));
    final row = await (db.select(db.galleryItems)..where((t) => t.assetId.equals(saved.id))).getSingle();
    expect(row.verdict, 'autoAdded');
    expect(row.sourceId, isNotNull);

    final reseauxIp = (await courses.getCourses()).firstWhere((c) => c.name == 'Réseaux IP');
    final bgp = (await concepts.getAll()).where((c) => c.name == 'BGP').single; // a new planet
    final links = await courses.getLinks();
    expect(links.any((l) => l.courseId == reseauxIp.id && l.conceptId == bgp.id), isTrue);

    // 4. The banner opens the inbox; « Retirer » takes the new planet away again.
    await tester.tap(find.text('1 photo de cours ajoutée'));
    await tester.pumpAndSettle();
    expect(find.text('Ajoutées automatiquement'), findsOneWidget);
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer').last);
    await pumpUntilFound(tester, find.textContaining('Aucune photo repérée'));

    expect((await concepts.getAll()).where((c) => c.name == 'BGP'), isEmpty);
    expect((await concepts.getAll()).where((c) => c.name == 'Table de routage'), hasLength(1)); // it was there before
    final after = await (db.select(db.galleryItems)..where((t) => t.assetId.equals(saved.id))).getSingle();
    expect(after.verdict, 'dismissed');

    await tester.pumpWidget(const SizedBox());
  });
}
