import 'package:constellate/core/database/app_database.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

// Migration tests. drift_schemas/constellate/ holds the schema of every released
// version (v1, v2, v3). `dart run drift_dev make-migrations` refreshes it and,
// from version 2 on, generates one upgrade test per version step.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('a fresh install creates exactly the saved v1 schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    // Opens the database (runs onCreate) and compares every table, index and
    // trigger with drift_schemas/constellate/drift_schema_v1.json.
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });

  test('1 → 2: the upgrade gives exactly the saved v2 schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 2);
    await db.close();
  });

  // The test phone has data in version 1: every row must survive the upgrade.
  test('1 → 2: a database with data keeps every row, and gallery_items starts empty', () async {
    const day = '2026-12-01T10:00:00.000';
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        batch.insert(old.courses, v1.CoursesData(id: 'c1', name: 'Réseaux IP', colorIndex: 0, createdAt: day, archived: 0));
        batch.insertAll(old.concepts, [
          v1.ConceptsData(id: 'k1', name: 'OSPF', normalizedName: 'ospf', definition: 'état de liens', createdAt: day),
          v1.ConceptsData(id: 'k2', name: 'RIP', normalizedName: 'rip', definition: '', createdAt: day),
        ]);
        batch.insert(old.courseConcepts, v1.CourseConceptsData(courseId: 'c1', conceptId: 'k1', importance: 0.5));
        batch.insert(old.sources, v1.SourcesData(id: 's1', type: 'photo', localPath: '/p.jpg', rawText: 'OSPF', createdAt: day));
        batch.insert(old.evidenceLinks, v1.EvidenceLinksData(id: 'e1', conceptId: 'k1', sourceId: 's1', excerpt: 'OSPF'));
        batch.insert(old.conceptEdges,
            v1.ConceptEdgesData(id: 'r1', fromConceptId: 'k2', toConceptId: 'k1', type: 'contrastsWith', createdAt: day));
        batch.insert(old.reviewItems, v1.ReviewItemsData(id: 'i1', conceptId: 'k1', prompt: 'OSPF', answer: 'état de liens'));
        batch.insert(old.reviewEvents, v1.ReviewEventsData(id: 'v1', reviewItemId: 'i1', grade: 'good', reviewedAt: day));
        batch.insert(old.scheduleState, v1.ScheduleStateData(
            reviewItemId: 'i1', box: 2, dueAt: day, lastReviewedAt: day, lapses: 0, algoVersion: 'leitner-v1', flagged: 0));
        batch.insert(old.appSettings, v1.AppSettingsData(key: 'onboardingDone', value: 'true'));
      },
      validateItems: (db) async {
        expect((await db.select(db.courses).get()).single.name, 'Réseaux IP');
        expect((await db.select(db.concepts).get()).map((c) => c.name), unorderedEquals(['OSPF', 'RIP']));
        expect(await db.select(db.courseConcepts).get(), hasLength(1));
        expect((await db.select(db.sources).get()).single.rawText, 'OSPF');
        expect(await db.select(db.evidenceLinks).get(), hasLength(1));
        expect(await db.select(db.conceptEdges).get(), hasLength(1));
        expect(await db.select(db.reviewItems).get(), hasLength(1));
        expect((await db.select(db.reviewEvents).get()).single.grade, 'good');
        expect((await db.select(db.scheduleState).get()).single.box, 2);
        expect((await db.select(db.appSettings).get()).single.value, 'true');
        expect(await db.select(db.galleryItems).get(), isEmpty);
      },
    );
  });

  test('2 → 3: the upgrade gives exactly the saved v3 schema', () async {
    final connection = await verifier.startAt(2);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 3);
    await db.close();
  });

  test('1 → 3 in one go (a phone that skipped version 2)', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 3);
    await db.close();
  });

  // The test phone is at version 2 with real data: « Mode examen » must not lose a row.
  test('2 → 3: a database with data keeps every row, and no course has an exam', () async {
    const day = '2026-12-01T10:00:00.000';
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        batch.insertAll(old.courses, [
          v2.CoursesData(id: 'c1', name: 'Réseaux IP', colorIndex: 0, createdAt: day, archived: 0),
          v2.CoursesData(id: 'c2', name: 'Réseaux cellulaires', colorIndex: 1, createdAt: day, archived: 1),
        ]);
        batch.insertAll(old.concepts, [
          v2.ConceptsData(id: 'k1', name: 'OSPF', normalizedName: 'ospf', definition: 'état de liens', createdAt: day),
          v2.ConceptsData(id: 'k2', name: 'RIP', normalizedName: 'rip', definition: '', createdAt: day),
        ]);
        batch.insert(old.courseConcepts, v2.CourseConceptsData(courseId: 'c1', conceptId: 'k1', importance: 0.5));
        batch.insert(old.sources, v2.SourcesData(id: 's1', type: 'photo', localPath: '/p.jpg', rawText: 'OSPF', createdAt: day));
        batch.insert(old.evidenceLinks, v2.EvidenceLinksData(id: 'e1', conceptId: 'k1', sourceId: 's1', excerpt: 'OSPF'));
        batch.insert(old.conceptEdges,
            v2.ConceptEdgesData(id: 'r1', fromConceptId: 'k2', toConceptId: 'k1', type: 'contrastsWith', createdAt: day));
        batch.insert(old.reviewItems, v2.ReviewItemsData(id: 'i1', conceptId: 'k1', prompt: 'OSPF', answer: 'état de liens'));
        batch.insert(old.reviewEvents, v2.ReviewEventsData(id: 'v1', reviewItemId: 'i1', grade: 'good', reviewedAt: day));
        batch.insert(old.scheduleState, v2.ScheduleStateData(
            reviewItemId: 'i1', box: 2, dueAt: day, lastReviewedAt: day, lapses: 0, algoVersion: 'leitner-v1', flagged: 0));
        batch.insert(old.appSettings, v2.AppSettingsData(key: 'onboardingDone', value: 'true'));
        batch.insert(old.galleryItems, v2.GalleryItemsData(
            assetId: 'g1', seenAt: day, verdict: 'ignored', isScreenshot: 0, reason: 'Peu de texte : photo personnelle ?'));
      },
      validateItems: (db) async {
        final courses = await db.select(db.courses).get();
        expect(courses.map((c) => c.name), unorderedEquals(['Réseaux IP', 'Réseaux cellulaires']));
        expect(courses.where((c) => c.archived == 1).single.id, 'c2');
        expect(courses.map((c) => c.examDate), everyElement(isNull));
        expect((await db.select(db.concepts).get()).map((c) => c.name), unorderedEquals(['OSPF', 'RIP']));
        expect(await db.select(db.courseConcepts).get(), hasLength(1));
        expect((await db.select(db.sources).get()).single.rawText, 'OSPF');
        expect(await db.select(db.evidenceLinks).get(), hasLength(1));
        expect(await db.select(db.conceptEdges).get(), hasLength(1));
        expect(await db.select(db.reviewItems).get(), hasLength(1));
        expect((await db.select(db.reviewEvents).get()).single.grade, 'good');
        expect((await db.select(db.scheduleState).get()).single.box, 2);
        expect((await db.select(db.appSettings).get()).single.value, 'true');
        expect((await db.select(db.galleryItems).get()).single.verdict, 'ignored');
      },
    );
  });
}
