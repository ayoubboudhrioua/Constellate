import 'package:constellate/core/database/drift_settings_store.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

void main() {
  test('settings survive a restart (saved in app_settings)', () async {
    final db = newTestDatabase();
    final store = DriftSettingsStore(db);

    final first = await AppSettings.load(store);
    expect(first.onboardingDone, isFalse);
    await first.setOnboardingDone(true);
    await first.setReduceMotion(true);
    await first.setReduceMotion(false); // overwrite, not a second row

    final reloaded = await AppSettings.load(store);
    expect(reloaded.onboardingDone, isTrue);
    expect(reloaded.reduceMotion, isFalse);
    expect(await db.select(db.appSettingsEntries).get(), hasLength(2));
    await db.close();
  });
}
