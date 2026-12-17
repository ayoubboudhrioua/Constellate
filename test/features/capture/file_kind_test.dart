import 'package:constellate/features/capture/domain/file_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10, 0x4A, 0x46, 0x49, 0x46, 0, 1];
  const pdf = [0x25, 0x50, 0x44, 0x46, 0x2D, 0x31, 0x2E, 0x34];
  const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  final webp = [...'RIFF'.codeUnits, 0x24, 0, 0, 0, ...'WEBP'.codeUnits];
  final heic = [0, 0, 0, 0x18, ...'ftyp'.codeUnits, ...'heic'.codeUnits, 0, 0, 0, 0];

  test('the extension comes from the file name, not from a dotted folder', () {
    // The bug of the phone: the package name has dots, the picked file has no extension.
    expect(keptExtension('/data/user/0/tn.supcom.constellate/cache/file_picker/123/IMG_2041', jpeg), '.jpg');
    expect(keptExtension('/data/user/0/tn.supcom.constellate/cache/file_picker/123/cours', pdf), '.pdf');
    expect(keptExtension('/data/user/0/tn.supcom.constellate/cache/IMG_2041.HEIC', heic), '.heic');
    expect(keptExtension(r'C:\Users\me\Tableau.PNG', png), '.png');
  });

  test('with no extension, the first bytes tell the type; unknown → .jpg', () {
    expect(keptExtension('/x/a', png), '.png');
    expect(keptExtension('/x/a', webp), '.webp');
    expect(keptExtension('/x/a', heic), '.heic');
    expect(keptExtension('/x/a', const [1, 2, 3]), '.jpg');
    expect(keptExtension('/x/a.', jpeg), '.jpg'); // a name ending with a dot
    expect(keptExtension('/x/.hidden', png), '.png'); // a dot file has no extension
  });

  test('sniffing: each format by its first bytes', () {
    expect(sniffExtension(jpeg), '.jpg');
    expect(sniffExtension(pdf), '.pdf');
    expect(sniffExtension(png), '.png');
    expect(sniffExtension(webp), '.webp');
    expect(sniffExtension(heic), '.heic');
    expect(sniffExtension(const []), isNull);
  });
}
