/// What kind of file a picked or shared image is, to name the app's copy.
/// Pure Dart, unit-tested.
library;

/// The extension to give the app's copy of [path] (with its dot, lowercase).
///
/// Taken from the **file name** only: a folder may contain dots too
/// (`/data/user/0/tn.supcom.constellate/cache/file_picker/123/IMG_2041` has no
/// extension, its folder has). With no extension, the first bytes of the file
/// ([firstBytes]) tell the type; failing that, `.jpg`.
String keptExtension(String path, List<int> firstBytes) {
  final name = path.split(RegExp(r'[/\\]')).last;
  final dot = name.lastIndexOf('.');
  if (dot > 0 && dot < name.length - 1) {
    final extension = name.substring(dot).toLowerCase();
    if (RegExp(r'^\.[a-z0-9]{1,5}$').hasMatch(extension)) return extension;
  }
  return sniffExtension(firstBytes) ?? '.jpg';
}

/// The type the first bytes of a file announce: PDF, JPEG, PNG, WebP, HEIC.
String? sniffExtension(List<int> bytes) {
  bool startsWith(List<int> prefix, [int at = 0]) {
    if (bytes.length < at + prefix.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[at + i] != prefix[i]) return false;
    }
    return true;
  }

  if (startsWith('%PDF-'.codeUnits)) return '.pdf';
  if (startsWith([0xFF, 0xD8, 0xFF])) return '.jpg';
  if (startsWith([0x89, 0x50, 0x4E, 0x47])) return '.png';
  if (startsWith('RIFF'.codeUnits) && startsWith('WEBP'.codeUnits, 8)) return '.webp';
  if (startsWith('ftyp'.codeUnits, 4) && bytes.length >= 12) {
    final brand = String.fromCharCodes(bytes.sublist(8, 12));
    if (const {'heic', 'heix', 'hevc', 'heim', 'heis', 'mif1', 'msf1'}.contains(brand)) return '.heic';
  }
  return null;
}
