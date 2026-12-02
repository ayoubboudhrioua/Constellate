import 'dart:io';

import 'package:constellate/core/app_info.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/library/data/drift_concept_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('the version shown matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion+$appBuildNumber'));
  });

  testWidgets('« Réduire les animations » is saved and applied at once', (tester) async {
    final settings = await AppSettings.load(InMemorySettingsStore({'onboardingDone': 'true'}));
    await pumpApp(tester, location: Routes.settings, settings: settings);

    await tester.tap(find.text('Réduire les animations'));
    await tester.pumpAndSettle();
    expect(settings.reduceMotion, isTrue);
    final media = MediaQuery.of(tester.element(find.text('Réduire les animations')));
    expect(media.disableAnimations, isTrue);
  });

  testWidgets('reset demo data: everything is replaced by the two demo courses', (tester) async {
    final db = await pumpApp(tester, location: Routes.settings, seed: seedDemo);
    // Add something of our own first: it must disappear.
    await tester.runAsync(() async {
      await DriftConceptRepository(db).merge(
        keepId: 'b360b75a-f803-46ee-9d60-b7762f123ceb',
        removeId: 'f9de728a-b412-4af5-9341-cb8c5bae94b5',
      );
    });

    await scrollTo(tester, find.text('Réinitialiser les données de démo'));
    await tester.tap(find.text('Réinitialiser les données de démo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réinitialiser'));
    await tester.pumpAndSettle();

    expect(find.text('Données de démo rechargées.'), findsOneWidget);
    final names = await tester.runAsync(() async => DriftConceptRepository(db).getAll());
    expect(names, hasLength(12)); // RIP is back
  });

  testWidgets('about: version, team and licences', (tester) async {
    await pumpApp(tester, location: Routes.settings);
    await scrollTo(tester, find.text('À propos de Constellate'));
    expect(find.text('Version $appVersion ($appBuildNumber)'), findsOneWidget);

    await tester.tap(find.text('À propos de Constellate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sup\'COM'), findsOneWidget);
    expect(find.text('Afficher les licences'), findsOneWidget); // French Material text
  });
}
