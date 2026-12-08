import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/core/settings/gallery_watch_settings.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_source.dart';
import 'package:constellate/features/gallery_watch/presentation/gallery_watch_host.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_gallery_source.dart';
import '../../helpers/pump_app.dart';

/// The banner on Galaxie and Liste after a scan that found course photos, and
/// when the app looks at the gallery.
void main() {
  // Mode « Me demander »: a course photo waits for a check (nothing is copied).
  Future<AppSettings> watching({bool enabled = true}) => AppSettings.load(InMemorySettingsStore({
        'onboardingDone': 'true',
        'reduceMotion': 'true',
        'galleryWatch': GalleryWatchSettings(
          enabled: enabled,
          mode: GalleryWatchMode.ask,
          watchFrom: testNow.subtract(const Duration(hours: 1)),
        ).encode(),
      }));

  final ocr = FakeGalleryOcr({
    'board': ['Table de routage : liste des routes connues', 'OSPF : protocole à état de liens', 'Métrique : coût'],
    'selfie': ['Hi'],
  });
  final boardFound = find.text('1 photo à vérifier');

  group('bannerText', () {
    test('says what was added and what waits, in French plurals', () {
      expect(bannerText(2, 1), '2 photos de cours ajoutées · 1 à vérifier');
      expect(bannerText(1, 0), '1 photo de cours ajoutée');
      expect(bannerText(0, 3), '3 photos à vérifier');
    });
  });

  testWidgets('a course photo found at start: banner on Liste, tap opens the inbox', (tester) async {
    final gallery = FakeGallerySource(
      state: GalleryAccess.granted,
      assets: [cameraPhoto('board', testNow.subtract(const Duration(minutes: 10)))],
    );
    await pumpApp(tester,
        location: Routes.today, seed: seedDemo, settings: await watching(), gallery: gallery, recognizer: ocr);

    expect(boardFound, findsOneWidget);
    expect(find.bySemanticsLabel('1 photo à vérifier. Ouvrir les photos repérées.'), findsOneWidget);

    await tester.tap(boardFound);
    await tester.pumpAndSettle();
    expect(find.textContaining('Table de routage'), findsOneWidget); // the photo waits in « À vérifier »
    expect(find.text('Ajoutées automatiquement'), findsNothing);
  });

  testWidgets('only personal photos: no banner', (tester) async {
    final gallery = FakeGallerySource(
      state: GalleryAccess.granted,
      assets: [cameraPhoto('selfie', testNow.subtract(const Duration(minutes: 10)))],
    );
    await pumpApp(tester,
        location: Routes.today, seed: seedDemo, settings: await watching(), gallery: gallery, recognizer: ocr);

    expect(find.byType(GalleryBanner), findsNothing);
  });

  testWidgets('feature off: the gallery is never read, even with access', (tester) async {
    final gallery = FakeGallerySource(
      state: GalleryAccess.granted,
      assets: [cameraPhoto('board', testNow.subtract(const Duration(minutes: 10)))],
    );
    await pumpApp(tester,
        location: Routes.today,
        seed: seedDemo,
        settings: await watching(enabled: false),
        gallery: gallery,
        recognizer: ocr);

    expect(find.byType(GalleryBanner), findsNothing);
    expect(gallery.clearCacheCalls, 0); // no scan ran
  });

  testWidgets('« Fermer » hides the banner', (tester) async {
    final gallery = FakeGallerySource(
      state: GalleryAccess.granted,
      assets: [cameraPhoto('board', testNow.subtract(const Duration(minutes: 10)))],
    );
    await pumpApp(tester,
        location: Routes.today, seed: seedDemo, settings: await watching(), gallery: gallery, recognizer: ocr);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryBanner), findsNothing);
  });

  testWidgets('not on Bibliothèque: the banner stays on Galaxie and Liste', (tester) async {
    final gallery = FakeGallerySource(
      state: GalleryAccess.granted,
      assets: [cameraPhoto('board', testNow.subtract(const Duration(minutes: 10)))],
    );
    await pumpApp(tester,
        location: Routes.library, seed: seedDemo, settings: await watching(), gallery: gallery, recognizer: ocr);

    expect(find.byType(GalleryBanner), findsNothing);
  });

  testWidgets('a photo taken while the app is open is read 2 s after the change', (tester) async {
    final gallery = FakeGallerySource(state: GalleryAccess.granted);
    await pumpApp(tester,
        location: Routes.today, seed: seedDemo, settings: await watching(), gallery: gallery, recognizer: ocr);
    expect(find.byType(GalleryBanner), findsNothing);

    gallery.assets.add(cameraPhoto('board', testNow.subtract(const Duration(minutes: 1))));
    gallery.emitChange();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(GalleryBanner), findsNothing); // still waiting for the burst to end

    await tester.pump(galleryChangeDebounce);
    await tester.pumpAndSettle();
    expect(boardFound, findsOneWidget);
  });
}
