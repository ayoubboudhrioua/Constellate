import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/capture/domain/camera.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/capture/presentation/ocr_screen.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';
import 'ocr_screen_test.dart' show FakeRecognizer;

/// The camera of a phone that stopped the app while the photo was taken.
class LostPhotoCamera implements CameraCapture {
  LostPhotoCamera(this.lost);

  String? lost;
  int asked = 0;

  @override
  Future<String?> retrieveLostPhoto() async {
    asked++;
    final path = lost;
    lost = null; // Android gives it back once
    return path;
  }

  @override
  Future<String?> takePhoto() async => null;
}

/// Records what it keeps; the kept path is inside the app's folder.
class RecordingPhotoStore implements PhotoStore {
  final kept = <String>[];

  @override
  Future<String> keep(String pickedPath) async {
    kept.add(pickedPath);
    return '/app/photos/recovered.jpg';
  }

  @override
  Future<void> deleteAll() async {}
}

/// Starts the app, then does what main() does at start.
Future<(RecoveredPhotos, RecordingPhotoStore)> pumpWithLostPhoto(
  WidgetTester tester,
  LostPhotoCamera camera, {
  AppSettings? settings,
}) async {
  final routeRequests = ValueNotifier<String?>(null);
  final inbox = RecoveredPhotos();
  final photos = RecordingPhotoStore();
  await pumpApp(tester, reduceMotion: true, settings: settings, routeRequests: routeRequests, overrides: [
    Provider<CameraCapture>.value(value: camera),
    Provider<RecoveredPhotos>.value(value: inbox),
    Provider<PhotoStore>.value(value: photos),
    Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF', 'Métrique'])),
  ]);
  await LostPhotoRecovery(
    camera: camera,
    photos: photos,
    inbox: inbox,
    open: () => routeRequests.value = Routes.captureRecovered,
  ).start();
  await tester.pumpAndSettle();
  return (inbox, photos);
}

void main() {
  testWidgets('a photo lost while the app was stopped is kept and read at the next start', (tester) async {
    final camera = LostPhotoCamera('/cache/image_picker_123.jpg');
    final (inbox, photos) = await pumpWithLostPhoto(tester, camera);

    expect(photos.kept, ['/cache/image_picker_123.jpg']);
    expect(find.byType(OcrScreen), findsOneWidget);
    expect(find.text('Concepts repérés · 2'), findsOneWidget);
    expect(inbox.hasPhoto, isFalse); // taken once
  });

  testWidgets('onboarding not done: it comes first, then the photo is read', (tester) async {
    final camera = LostPhotoCamera('/cache/image_picker_123.jpg');
    final settings = await AppSettings.load(InMemorySettingsStore({'reduceMotion': 'true'}));
    await pumpWithLostPhoto(tester, camera, settings: settings);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explorer un cours démo'));
    await tester.pumpAndSettle();
    expect(find.byType(OcrScreen), findsOneWidget);
  });

  testWidgets('nothing was lost: nothing opens', (tester) async {
    final camera = LostPhotoCamera(null);
    final (_, photos) = await pumpWithLostPhoto(tester, camera);
    expect(camera.asked, 1);
    expect(photos.kept, isEmpty);
    expect(find.byType(OcrScreen), findsNothing);
    expect(find.bySemanticsLabel('Rechercher un concept'), findsOneWidget); // still on the Galaxie
  });

  test('a lost photo that cannot be kept is dropped quietly', () async {
    var opened = false;
    final recovered = await LostPhotoRecovery(
      camera: LostPhotoCamera('/gone.jpg'),
      photos: FailingPhotoStore(),
      inbox: RecoveredPhotos(),
      open: () => opened = true,
    ).start();
    expect(recovered, isFalse);
    expect(opened, isFalse);
  });
}

class FailingPhotoStore implements PhotoStore {
  @override
  Future<String> keep(String pickedPath) async => throw const ImageUnreadable('gone');

  @override
  Future<void> deleteAll() async {}
}
