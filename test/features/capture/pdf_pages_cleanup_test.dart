import 'dart:io';

import 'package:constellate/features/capture/data/pdfrx_page_renderer.dart';
import 'package:flutter_test/flutter_test.dart';

/// The page images of a PDF are temporary: real files, in a temporary folder.
void main() {
  late Directory temp;

  setUp(() async => temp = await Directory.systemTemp.createTemp('constellate_pages_test_'));
  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  /// A folder like the renderer makes, with [count] page images.
  Future<List<String>> renderedPages(String folderName, int count) async {
    final folder = await Directory('${temp.path}/$folderName').create();
    return [
      for (var i = 1; i <= count; i++) (await File('${folder.path}/page_$i.png').writeAsBytes([1, 2, 3])).path,
    ];
  }

  const renderer = PdfrxPageRenderer();

  test('after the reading, the pages and their folder are deleted', () async {
    final pages = await renderedPages('pdf_pages_1', 3);
    await renderer.discardPages(pages);
    expect(Directory('${temp.path}/pdf_pages_1').existsSync(), isFalse);
  });

  test('a file outside a pdf_pages_ folder is never deleted (a kept photo, a PDF)', () async {
    final photo = await File('${temp.path}/board.jpg').writeAsBytes([1]);
    await renderer.discardPages([photo.path]);
    expect(photo.existsSync(), isTrue);
  });

  test('pages already gone: nothing breaks', () async {
    await renderer.discardPages(['${temp.path}/pdf_pages_9/page_1.png']);
  });

  test('at start, every leftover pages folder goes, and nothing else', () async {
    await renderedPages('pdf_pages_1', 2);
    await renderedPages('pdf_pages_2', 1);
    final other = await Directory('${temp.path}/share_plus').create();
    final file = await File('${temp.path}/notes.txt').writeAsString('x');

    await PdfrxPageRenderer.deleteLeftovers(temp);

    final left = temp.listSync().map((e) => e.path.split(RegExp(r'[/\\]')).last).toSet();
    expect(left, {'share_plus', 'notes.txt'});
    expect(other.existsSync() && file.existsSync(), isTrue);
  });

  test('at start, a missing temporary folder is fine', () async {
    await PdfrxPageRenderer.deleteLeftovers(Directory('${temp.path}/missing'));
  });
}
