import 'package:constellate/core/database/app_database.dart';
import 'package:constellate/features/settings/data/drift_data_control_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

/// The gallery watcher's memory (`gallery_items`) is bookkeeping: not exported,
/// but erased by « Supprimer toutes mes données » (and so by the demo reset).
void main() {
  late AppDatabase db;
  setUp(() => db = newTestDatabase());
  tearDown(() => db.close());

  test('not in the export; gone after « Supprimer toutes mes données »', () async {
    await db.into(db.galleryItems).insert(GalleryItemsCompanion.insert(
          assetId: '42',
          seenAt: DateTime(2026, 12, 8),
          verdict: 'ignored',
        ));
    final repo = DriftDataControlRepository(db);

    expect((await repo.exportAll()).keys, isNot(contains('gallery_items')));
    await repo.deleteAll();
    expect(await db.select(db.galleryItems).get(), isEmpty);
  });
}
