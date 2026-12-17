import 'dart:io';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/database/app_database.dart';
import 'core/domain/clock.dart';
import 'core/settings/app_settings.dart';
import 'features/capture/data/app_photo_store.dart';
import 'features/capture/data/drift_source_repository.dart';
import 'features/capture/data/image_picker_camera.dart';
import 'features/capture/data/method_channel_share_inbox.dart';
import 'features/capture/data/mlkit_text_recognition_service.dart';
import 'features/capture/data/pdfrx_page_renderer.dart';
import 'features/capture/domain/camera.dart';
import 'features/capture/domain/capture_importer.dart';
import 'features/capture/domain/pdf_pages.dart';
import 'features/capture/domain/recognition_queue.dart';
import 'features/capture/domain/shared_files.dart';
import 'features/capture/domain/source_repository.dart';
import 'features/capture/domain/text_recognition.dart';
import 'features/concept_detail/data/drift_relation_repository.dart';
import 'features/concept_detail/domain/relation_repository.dart';
import 'features/gallery_watch/data/drift_gallery_repository.dart';
import 'features/gallery_watch/data/photo_manager_gallery_source.dart';
import 'features/gallery_watch/domain/course_vocabulary.dart';
import 'features/gallery_watch/domain/gallery_scanner.dart';
import 'features/gallery_watch/domain/gallery_source.dart';
import 'features/gallery_watch/domain/gallery_watch_service.dart';
import 'features/library/data/drift_concept_repository.dart';
import 'features/library/data/drift_course_repository.dart';
import 'features/library/domain/concept_editor.dart';
import 'features/library/domain/concept_repository.dart';
import 'features/library/domain/course_repository.dart';
import 'features/reminders/data/local_reminder_notifier.dart';
import 'features/reminders/domain/reminder_notifier.dart';
import 'features/review/data/drift_review_repository.dart';
import 'features/review/domain/review_repository.dart';
import 'features/settings/data/drift_data_control_repository.dart';
import 'features/sky/data/sensor_heading_source.dart';
import 'features/sky/domain/heading_source.dart';
import 'features/wikipedia/data/wikipedia_client.dart';
import 'features/wikipedia/domain/encyclopedia.dart';
import 'features/settings/data/share_plus_data_exporter.dart';
import 'features/settings/domain/data_control_repository.dart';
import 'features/settings/domain/data_export.dart';

/// Every app-wide object, built from one database. Screens get them with
/// `context.read<ConceptRepository>()` and only ever see the interfaces.
///
/// Tests call this with an in-memory database, a fake clock and a fake gallery.
/// It sits below `AppSettings` (see ConstellateApp), which the gallery watcher reads.
List<SingleChildWidget> buildProviders(
  AppDatabase db, {
  Clock now = DateTime.now,
  ReminderNotifier? reminders,
  GallerySource? gallery,
  TextRecognitionService? recognizer,
  ShareInbox? shareInbox,
  CameraCapture? camera,
  RecoveredPhotos? recoveredPhotos,
}) {
  final concepts = DriftConceptRepository(db);
  final courses = DriftCourseRepository(db, now: now);
  final sources = DriftSourceRepository(db, now: now);
  final ocr = recognizer ?? MlKitTextRecognitionService();
  final photos = AppPhotoStore();
  final exporter = SharePlusDataExporter(); // JSON, CSV and Markdown
  final gallerySource = gallery ?? const PhotoManagerGallerySource();
  return [
      Provider<AppDatabase>.value(value: db),
      Provider<Clock>.value(value: now),
      Provider<ConceptRepository>.value(value: concepts),
      Provider<CourseRepository>.value(value: courses),
      Provider<RelationRepository>.value(value: DriftRelationRepository(db, now: now)),
      Provider<SourceRepository>.value(value: sources),
      Provider<ReviewRepository>.value(value: DriftReviewRepository(db)),
      Provider<DataControlRepository>.value(value: DriftDataControlRepository(db)),
      Provider<TextRecognitionService>.value(value: ocr),
      Provider<PhotoStore>.value(value: photos),
      Provider<PdfPageRenderer>.value(value: const PdfrxPageRenderer()),
      // « Partager vers Constellate »: the files another app shared (Android side: SharedFilesReceiver.kt).
      Provider<ShareInbox>(create: (_) => shareInbox ?? MethodChannelShareInbox()),
      // « Photographier »: the phone's camera app; a photo lost while the app was stopped comes back at start.
      Provider<CameraCapture>.value(value: camera ?? ImagePickerCamera()),
      Provider<RecoveredPhotos>.value(value: recoveredPhotos ?? RecoveredPhotos()),
      Provider<DataExporter>.value(value: exporter),
      Provider<TextFileExporter>.value(value: exporter),
      Provider<HeadingSource>.value(value: const SensorHeadingSource()),
      // The only network use, on demand (« Chercher sur Wikipédia »).
      Provider<Encyclopedia>.value(value: WikipediaClient()),
      Provider<ReminderNotifier>.value(value: reminders ?? LocalReminderNotifier()),
      // « Photos de cours automatiques » (off by default; nothing is read until switched on).
      Provider<GallerySource>.value(value: gallerySource),
      Provider<GalleryWatchService>(
        create: (context) {
          final settings = context.read<AppSettings>();
          final repository = DriftGalleryRepository(db, concepts: concepts);
          return GalleryWatchService(
            source: gallerySource,
            repository: repository,
            scanner: GalleryScanner(
              source: gallerySource,
              // Its readings wait for the student's (one recognizer for the whole app).
              recognizer: ocr is RecognitionQueue ? ocr.background : ocr,
              repository: repository,
              photos: photos,
              importer: CaptureImporter(
                editor: ConceptEditor(concepts, courses, now: now),
                courses: courses,
                sources: sources,
              ),
              vocabulary: () => loadCourseVocabulary(courses, concepts),
              now: now,
              deleteFile: _deleteIfThere,
            ),
            settings: () => settings.galleryWatch,
            saveSettings: settings.setGalleryWatch,
            now: now,
          );
        },
        dispose: (_, service) => service.dispose(),
      ),
    ];
}

/// Deletes the app's copy of a photo (« Retirer », or an import that failed).
Future<void> _deleteIfThere(String path) async {
  try {
    await File(path).delete();
  } on FileSystemException {
    // Already gone.
  }
}
