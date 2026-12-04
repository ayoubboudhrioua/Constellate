import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/database/app_database.dart';
import 'core/domain/clock.dart';
import 'features/capture/data/app_photo_store.dart';
import 'features/capture/data/drift_source_repository.dart';
import 'features/capture/data/mlkit_text_recognition_service.dart';
import 'features/capture/data/pdfrx_page_renderer.dart';
import 'features/capture/domain/pdf_pages.dart';
import 'features/capture/domain/source_repository.dart';
import 'features/capture/domain/text_recognition.dart';
import 'features/concept_detail/data/drift_relation_repository.dart';
import 'features/concept_detail/domain/relation_repository.dart';
import 'features/library/data/drift_concept_repository.dart';
import 'features/library/data/drift_course_repository.dart';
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
/// Tests call this with an in-memory database and a fake clock.
List<SingleChildWidget> buildProviders(
  AppDatabase db, {
  Clock now = DateTime.now,
  ReminderNotifier? reminders,
}) =>
    [
      Provider<AppDatabase>.value(value: db),
      Provider<Clock>.value(value: now),
      Provider<ConceptRepository>.value(value: DriftConceptRepository(db)),
      Provider<CourseRepository>.value(value: DriftCourseRepository(db, now: now)),
      Provider<RelationRepository>.value(value: DriftRelationRepository(db, now: now)),
      Provider<SourceRepository>.value(value: DriftSourceRepository(db, now: now)),
      Provider<ReviewRepository>.value(value: DriftReviewRepository(db)),
      Provider<DataControlRepository>.value(value: DriftDataControlRepository(db)),
      Provider<TextRecognitionService>.value(value: MlKitTextRecognitionService()),
      Provider<PhotoStore>.value(value: AppPhotoStore()),
      Provider<PdfPageRenderer>.value(value: const PdfrxPageRenderer()),
      Provider<DataExporter>.value(value: SharePlusDataExporter()),
      Provider<HeadingSource>.value(value: const SensorHeadingSource()),
      // The only network use, on demand (« Chercher sur Wikipédia »).
      Provider<Encyclopedia>.value(value: WikipediaClient()),
      Provider<ReminderNotifier>.value(value: reminders ?? LocalReminderNotifier()),
    ];
