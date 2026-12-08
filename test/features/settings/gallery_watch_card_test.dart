import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/core/settings/gallery_watch_settings.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/gallery_watch/domain/gallery_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_gallery_source.dart';
import '../../helpers/pump_app.dart';

/// The app's photo folder without path_provider: « Tout supprimer » only records it.
class _NoPhotos implements PhotoStore {
  @override
  Future<void> deleteAll() async {}

  @override
  Future<String> keep(String pickedPath) async => pickedPath;
}

/// Réglages → « Photos de cours automatiques »: off by default, the permission
/// asked only when switched on, and the three answers Android can give.
void main() {
  final switchTitle = find.text('Ranger mes photos de cours');

  Future<AppSettings> settingsWith({GalleryWatchSettings? watch}) => AppSettings.load(InMemorySettingsStore({
        'onboardingDone': 'true',
        'reduceMotion': 'true', // « Tout supprimer » ends on the onboarding, which animates otherwise
        if (watch != null) 'galleryWatch': watch.encode(),
      }));

  Future<void> turnOn(WidgetTester tester) async {
    await scrollTo(tester, switchTitle);
    await tester.tap(switchTitle);
    await tester.pumpAndSettle();
  }

  testWidgets('off by default: nothing asked, nothing read, the promise is shown', (tester) async {
    final gallery = FakeGallerySource();
    final settings = await settingsWith();
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await scrollTo(tester, switchTitle);
    expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Ranger mes photos de cours')).value,
        isFalse);
    expect(find.textContaining('Les selfies, les memes et les conversations sont laissés de côté'), findsOneWidget);
    expect(find.text('Tout est lu sur ton téléphone. Les photos personnelles ne sont jamais copiées.'), findsOneWidget);
    expect(find.text('Analyser maintenant'), findsNothing);
    expect(gallery.permissionRequests, 0);
    expect(settings.galleryWatch.enabled, isFalse);
  });

  testWidgets('switched on and allowed: watches from now, the options appear', (tester) async {
    final gallery = FakeGallerySource(answer: GalleryAccess.granted);
    final settings = await settingsWith();
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await turnOn(tester);

    expect(gallery.permissionRequests, 1);
    expect(settings.galleryWatch.enabled, isTrue);
    expect(settings.galleryWatch.watchFrom, testNow); // no silent back-scan
    expect(find.text('Constellate regarde tes nouvelles photos quand tu l\'ouvres.'), findsOneWidget);
    expect(find.text('Accès aux photos autorisé.'), findsOneWidget);
    await scrollTo(tester, find.text('Oublier les photos ignorées'));
    expect(find.text('Analyser maintenant'), findsOneWidget);
    expect(find.text('Analyser aussi les 7 derniers jours'), findsOneWidget);
    expect(find.text('Voir les photos repérées'), findsOneWidget);
  });

  testWidgets('limited (Android 14): said plainly, with « Choisir d\'autres photos »', (tester) async {
    final gallery = FakeGallerySource(answer: GalleryAccess.limited);
    final settings = await settingsWith();
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await turnOn(tester);

    expect(settings.galleryWatch.enabled, isTrue);
    expect(find.text('Seulement les photos que tu as choisies.'), findsOneWidget);
    await tester.tap(find.text('Choisir d\'autres photos'));
    await tester.pumpAndSettle();
    expect(gallery.morePhotosChosen, 1);
  });

  testWidgets('refused: stays off, and says where to allow it', (tester) async {
    final gallery = FakeGallerySource(answer: GalleryAccess.denied);
    final settings = await settingsWith();
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await turnOn(tester);

    expect(settings.galleryWatch.enabled, isFalse);
    expect(find.text('Accès aux photos refusé : autorise-le dans les réglages du téléphone.'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Réglages')); // not the tab of the same name
    await tester.pumpAndSettle();
    expect(gallery.settingsOpened, 1);
  });

  testWidgets('refused later in Android settings: the card says so when opened', (tester) async {
    final gallery = FakeGallerySource(state: GalleryAccess.denied);
    final settings = await settingsWith(watch: GalleryWatchSettings(enabled: true, watchFrom: testNow));
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await scrollTo(tester, find.text('Accès aux photos refusé : rien n\'est lu.'));
    await tester.tap(find.text('Ouvrir les réglages du téléphone'));
    await tester.pumpAndSettle();
    expect(gallery.settingsOpened, 1);
    expect(gallery.permissionRequests, 0); // never asked again on its own
  });

  testWidgets('mode and albums are saved; messaging apps are off by default', (tester) async {
    final gallery = FakeGallerySource(state: GalleryAccess.granted);
    final settings = await settingsWith(watch: GalleryWatchSettings(enabled: true, watchFrom: testNow));
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await scrollTo(tester, find.text('Me demander à chaque fois'));
    await tester.tap(find.text('Me demander à chaque fois'));
    await tester.pumpAndSettle();
    expect(settings.galleryWatch.mode, GalleryWatchMode.ask);

    final whatsapp = find.widgetWithText(SwitchListTile, 'WhatsApp');
    await scrollTo(tester, whatsapp);
    expect(tester.widget<SwitchListTile>(whatsapp).value, isFalse);
    expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Appareil photo')).value, isTrue);
    await tester.tap(whatsapp);
    await tester.pumpAndSettle();
    expect(settings.galleryWatch.albums['whatsapp'], isTrue);
  });

  testWidgets('switched off: the feature stops', (tester) async {
    final gallery = FakeGallerySource(state: GalleryAccess.granted);
    final settings = await settingsWith(watch: GalleryWatchSettings(enabled: true, watchFrom: testNow));
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await turnOn(tester); // a tap on an « on » switch turns it off

    expect(settings.galleryWatch.enabled, isFalse);
    expect(find.text('Analyser maintenant'), findsNothing);
  });

  testWidgets('« Analyser maintenant » reads the new photos and tells what it found', (tester) async {
    final gallery = FakeGallerySource(state: GalleryAccess.granted);
    final settings = await settingsWith(
      watch: GalleryWatchSettings(enabled: true, mode: GalleryWatchMode.ask, watchFrom: testNow),
    );
    await pumpApp(
      tester,
      location: Routes.settings,
      settings: settings,
      gallery: gallery,
      seed: seedDemo,
      recognizer: FakeGalleryOcr({
        'board': ['Table de routage : liste des routes connues', 'OSPF : protocole à état de liens', 'Métrique : coût'],
      }),
    );
    // Taken after the app started (the start scan found nothing).
    gallery.assets.add(cameraPhoto('board', testNow.add(const Duration(minutes: 5))));

    await scrollTo(tester, find.text('Analyser maintenant'));
    await tester.tap(find.text('Analyser maintenant'));
    await tester.pumpAndSettle();

    expect(find.text('1 photo de cours repérée.'), findsOneWidget);
  });

  testWidgets('« Oublier les photos ignorées » restarts the watch from now', (tester) async {
    final gallery = FakeGallerySource(state: GalleryAccess.granted);
    final settings = await settingsWith(
      watch: GalleryWatchSettings(enabled: true, watchFrom: testNow.subtract(const Duration(days: 3))),
    );
    await pumpApp(tester, location: Routes.settings, settings: settings, gallery: gallery);

    await scrollTo(tester, find.text('Oublier les photos ignorées'));
    await tester.tap(find.text('Oublier les photos ignorées'));
    await tester.pumpAndSettle();

    expect(find.text('0 photo oubliée.'), findsOneWidget);
    expect(settings.galleryWatch.watchFrom, testNow);
  });

  testWidgets('« Tout supprimer » turns the watch off: nothing keeps reading the gallery', (tester) async {
    final settings = await settingsWith(
      watch: GalleryWatchSettings(enabled: true, mode: GalleryWatchMode.ask, watchFrom: testNow),
    );
    await pumpApp(tester,
        location: Routes.settings,
        seed: seedDemo,
        settings: settings,
        gallery: FakeGallerySource(state: GalleryAccess.granted),
        overrides: [Provider<PhotoStore>.value(value: _NoPhotos())]);

    await scrollTo(tester, find.text('Supprimer toutes mes données'));
    await tester.tap(find.text('Supprimer toutes mes données'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tout supprimer'));
    await tester.pumpAndSettle();

    expect(settings.galleryWatch, const GalleryWatchSettings());
  });

  testWidgets('demo reset: the watch starts again from now (old photos are not filed twice)', (tester) async {
    final settings = await settingsWith(
      watch: GalleryWatchSettings(enabled: true, watchFrom: testNow.subtract(const Duration(days: 3))),
    );
    await pumpApp(tester,
        location: Routes.settings,
        seed: seedDemo,
        settings: settings,
        gallery: FakeGallerySource(state: GalleryAccess.granted));

    await scrollTo(tester, find.text('Réinitialiser les données de démo'));
    await tester.tap(find.text('Réinitialiser les données de démo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réinitialiser'));
    await tester.pumpAndSettle();

    expect(settings.galleryWatch.enabled, isTrue);
    expect(settings.galleryWatch.watchFrom, testNow);
  });
}
