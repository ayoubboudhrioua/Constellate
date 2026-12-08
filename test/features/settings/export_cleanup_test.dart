import 'dart:io';

import 'package:constellate/features/settings/data/share_plus_data_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

/// The JSON export holds all the study data: its copies don't stay in the cache.
void main() {
  late Directory temp;

  setUp(() async => temp = await Directory.systemTemp.createTemp('constellate_export_test_'));
  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  List<String> namesIn(Directory folder) =>
      folder.listSync().map((e) => e.path.split(RegExp(r'[/\\]')).last).toList()..sort();

  test('earlier exports go, in the cache and in share_plus\'s copy folder; other files stay', () async {
    await File('${temp.path}/constellate-export-2026-12-01.json').writeAsString('{}');
    await File('${temp.path}/constellate-export-2026-12-07.json').writeAsString('{}');
    await File('${temp.path}/other.json').writeAsString('{}');
    final shared = await Directory('${temp.path}/share_plus').create();
    await File('${shared.path}/constellate-export-2026-12-07.json').writeAsString('{}');
    await File('${shared.path}/photo.jpg').writeAsBytes([1]);

    await SharePlusDataExporter.deleteOldExports(temp);

    expect(namesIn(temp), ['other.json', 'share_plus']);
    expect(namesIn(shared), ['photo.jpg']);
  });

  test('nothing to delete, or no share_plus folder: nothing breaks', () async {
    await SharePlusDataExporter.deleteOldExports(temp);
    await SharePlusDataExporter.deleteOldExports(Directory('${temp.path}/missing'));
  });
}
