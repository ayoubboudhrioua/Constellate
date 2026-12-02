import 'dart:convert';

import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:constellate/features/settings/data/drift_data_control_repository.dart';
import 'package:constellate/features/settings/domain/data_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

class FakeExporter implements DataExporter {
  String? fileName;
  String? json;

  @override
  Future<void> shareJson({required String fileName, required String json}) async {
    this.fileName = fileName;
    this.json = json;
  }
}

class FakePhotoStore implements PhotoStore {
  bool deleted = false;

  @override
  Future<void> deleteAll() async => deleted = true;

  @override
  Future<String> keep(String pickedPath) async => pickedPath;
}

void main() {
  group('export document', () {
    test('file name carries the date', () {
      expect(exportFileName(DateTime(2026, 12, 2, 10)), 'constellate-export-2026-12-02.json');
    });

    test('a readable header, then every table', () {
      final json = buildExportJson(
        {'courses': [], 'concepts': []},
        exportedAt: DateTime(2026, 12, 2, 10),
        appVersion: '1.0.0',
        schemaVersion: 1,
      );
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(decoded['app'], 'Constellate');
      expect(decoded['schemaVersion'], 1);
      expect(decoded['exportedAt'], '2026-12-02T10:00:00.000');
      expect((decoded['data'] as Map).keys, ['courses', 'concepts']);
      expect(json, contains('\n  "app"')); // indented, readable
    });
  });

  group('DriftDataControlRepository', () {
    test('exports every table and deletes everything except the settings', () async {
      final db = newTestDatabase();
      await seedDemo(db);
      await db.into(db.appSettingsEntries).insert(
            AppSettingsEntriesCompanion.insert(key: 'onboardingDone', value: 'true'),
          );
      final repo = DriftDataControlRepository(db);

      final export = await repo.exportAll();
      expect(export.keys, [
        'courses', 'concepts', 'course_concepts', 'sources', 'evidence_links',
        'concept_edges', 'review_items', 'review_events', 'schedule_state',
      ]);
      expect(export['concepts'] as List, hasLength(12));
      expect(jsonEncode(export), contains('Réseaux IP')); // JSON-ready

      await repo.deleteAll();
      final after = await repo.exportAll();
      expect(after.values.every((rows) => (rows as List).isEmpty), isTrue);
      expect(await db.select(db.appSettingsEntries).get(), hasLength(1));
      await db.close();
    });
  });

  testWidgets('« Exporter mes données » shares a JSON file with everything', (tester) async {
    final exporter = FakeExporter();
    await pumpApp(tester, location: Routes.settings, seed: seedDemo, overrides: [
      Provider<DataExporter>.value(value: exporter),
    ]);

    await scrollTo(tester, find.text('Exporter mes données (JSON)'));
    await tester.tap(find.text('Exporter mes données (JSON)'));
    await tester.pumpAndSettle();

    expect(exporter.fileName, 'constellate-export-2026-12-02.json');
    final data = (jsonDecode(exporter.json!) as Map<String, dynamic>)['data'] as Map;
    expect(data['concepts'] as List, hasLength(12));
    expect(data['review_events'] as List, isNotEmpty);
  });

  testWidgets('« Supprimer toutes mes données » wipes everything and restarts the onboarding',
      (tester) async {
    final photos = FakePhotoStore();
    final settings = await AppSettings.load(
      InMemorySettingsStore({'onboardingDone': 'true', 'reduceMotion': 'true'}),
    );
    final db = await pumpApp(tester, location: Routes.settings, seed: seedDemo, settings: settings,
        overrides: [Provider<PhotoStore>.value(value: photos)]);

    await scrollTo(tester, find.text('Supprimer toutes mes données'));
    await tester.tap(find.text('Supprimer toutes mes données'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cette action est définitive.'), findsOneWidget);
    await tester.tap(find.text('Tout supprimer'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(settings.onboardingDone, isFalse);
    expect(photos.deleted, isTrue);
    final left = await tester.runAsync(() => db.select(db.concepts).get());
    expect(left, isEmpty);
  });

  testWidgets('cancelling the deletion keeps everything', (tester) async {
    final db = await pumpApp(tester, location: Routes.settings, seed: seedDemo);
    await scrollTo(tester, find.text('Supprimer toutes mes données'));
    await tester.tap(find.text('Supprimer toutes mes données'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    final left = await tester.runAsync(() => db.select(db.concepts).get());
    expect(left, hasLength(12));
  });
}
