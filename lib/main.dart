import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/database/drift_settings_store.dart';
import 'core/settings/app_settings.dart';
import 'core/router/routes.dart';
import 'core/theme/theme.dart';
import 'features/capture/data/app_photo_store.dart';
import 'features/capture/data/image_picker_camera.dart';
import 'features/capture/data/method_channel_share_inbox.dart';
import 'features/capture/data/mlkit_text_recognition_service.dart';
import 'features/capture/data/pdfrx_page_renderer.dart';
import 'features/capture/domain/camera.dart';
import 'features/capture/domain/ocr_diagnostics.dart';
import 'features/capture/domain/shared_files.dart';
import 'features/gallery_watch/data/photo_manager_gallery_source.dart';
import 'features/home_widget/data/android_home_widget_publisher.dart';
import 'features/home_widget/domain/widget_snapshot.dart';
import 'features/library/data/drift_course_repository.dart';
import 'features/reminders/data/local_reminder_notifier.dart';
import 'features/reminders/domain/reminder_scheduler.dart';
import 'features/review/data/drift_review_repository.dart';
import 'features/settings/data/share_plus_data_exporter.dart';
import 'providers.dart';

/// Starts the app: prepares French dates, opens the database on the phone,
/// loads the settings, starts the reminders and the home-screen widget, then
/// shows ConstellateApp.
/// Everything is local: no network.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'fr_FR';
  await initializeDateFormatting('fr_FR');
  registerFontLicenses();
  // Each OCR step is logged (no text, no path) so a failure on a phone can be told apart: adb logcat.
  ocrLogSink = debugPrint;

  unawaited(_deleteTemporaryCopies());
  final db = AppDatabase();
  final settings = await AppSettings.load(DriftSettingsStore(db));

  // A tapped reminder opens the review (routeRequests is read by ConstellateApp).
  final routeRequests = ValueNotifier<String?>(null);
  final reminders = LocalReminderNotifier(onOpen: (_) => routeRequests.value = Routes.review);
  final openedFromReminder = await reminders.launchedFromReminder().catchError((_) => false);

  // Keeps the planned reminders in step with the reviews and Réglages → Rappels.
  final scheduler = ReminderScheduler(
    infos: DriftReviewRepository(db).watchReviewInfos(),
    settings: settings.reminder,
    notifier: reminders,
    now: DateTime.now,
  );
  settings.addListener(() => scheduler.updateSettings(settings.reminder));

  // The home-screen widget « À revoir en priorité »: kept up to date, and a tap opens the review.
  HomeWidgetSync(
    infos: DriftReviewRepository(db).watchReviewInfos(),
    courses: DriftCourseRepository(db).watchCourses(),
    publisher: const AndroidHomeWidgetPublisher(),
    now: DateTime.now,
  );
  final openedFromWidget = await AndroidHomeWidgetPublisher.launchedFromWidget().catchError((_) => false);
  AndroidHomeWidgetPublisher.taps.listen((_) => routeRequests.value = Routes.review, onError: (_) {});

  // « Partager vers Constellate »: files shared from another app open the import
  // (after the onboarding if it is not done; ConstellateApp waits for it).
  final shareInbox = MethodChannelShareInbox();
  unawaited(SharedFilesWatcher(inbox: shareInbox, open: () => routeRequests.value = Routes.captureShared).start());

  // Android may stop the app while the camera app is open: the photo taken then comes back here.
  final camera = ImagePickerCamera();
  final recoveredPhotos = RecoveredPhotos();
  unawaited(LostPhotoRecovery(
    camera: camera,
    photos: AppPhotoStore(),
    inbox: recoveredPhotos,
    open: () => routeRequests.value = Routes.captureRecovered,
  ).start());

  runApp(ConstellateApp(
    settings: settings,
    providers: buildProviders(
      db,
      reminders: reminders,
      shareInbox: shareInbox,
      camera: camera,
      recoveredPhotos: recoveredPhotos,
    ),
    initialLocation: openedFromReminder || openedFromWidget ? Routes.review : Routes.galaxy,
    routeRequests: routeRequests,
  ));
}

/// Temporary copies left by the previous run go: a JSON export (all the study
/// data), the page images of a PDF reading that was cut short, and the copies
/// the gallery plugin makes to read a photo on Android 10.
Future<void> _deleteTemporaryCopies() async {
  try {
    final temporaryFolder = await getTemporaryDirectory();
    await SharePlusDataExporter.deleteOldExports(temporaryFolder);
    await PdfrxPageRenderer.deleteLeftovers(temporaryFolder);
    await deleteReadingLeftovers(temporaryFolder);
    await const PhotoManagerGallerySource().clearCache();
  } catch (_) {
    // Best effort: whatever is missed is tried again at the next start.
  }
}
