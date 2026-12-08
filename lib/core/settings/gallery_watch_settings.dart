import 'dart:convert';

/// What « Photos de cours automatiques » does with a photo that is surely course material.
enum GalleryWatchMode {
  /// « Automatique » : added to its course right away (it can be removed from the inbox).
  automatic,

  /// « Me demander à chaque fois » : waits in « À vérifier », pre-checked.
  ask,
}

/// Réglages → « Photos de cours automatiques », as the student set it.
///
/// Pure value (no Flutter): saved as JSON text by AppSettings, read by the
/// gallery watcher. Off by default.
class GalleryWatchSettings {
  const GalleryWatchSettings({
    this.enabled = false,
    this.mode = GalleryWatchMode.automatic,
    this.watchFrom,
    this.albums = const {},
  });

  final bool enabled;
  final GalleryWatchMode mode;

  /// Only photos taken after this instant are read (set when the switch is
  /// turned on): no silent back-scan of the whole gallery.
  final DateTime? watchFrom;

  /// The student's album switches, by album key (« whatsapp » → true). An album
  /// not in this map keeps its default (see `galleryAlbums`).
  final Map<String, bool> albums;

  GalleryWatchSettings copyWith({
    bool? enabled,
    GalleryWatchMode? mode,
    DateTime? watchFrom,
    Map<String, bool>? albums,
  }) =>
      GalleryWatchSettings(
        enabled: enabled ?? this.enabled,
        mode: mode ?? this.mode,
        watchFrom: watchFrom ?? this.watchFrom,
        albums: albums ?? this.albums,
      );

  /// Saved as `{"enabled":true,"mode":"automatic","watchFrom":"2026-12-08T10:00:00.000","albums":{"whatsapp":false}}`.
  String encode() => jsonEncode({
        'enabled': enabled,
        'mode': mode.name,
        if (watchFrom != null) 'watchFrom': watchFrom!.toIso8601String(),
        'albums': albums,
      });

  /// The default settings when [text] is missing or damaged.
  static GalleryWatchSettings decode(String? text) {
    if (text == null) return const GalleryWatchSettings();
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      final albums = json['albums'];
      return GalleryWatchSettings(
        enabled: json['enabled'] == true,
        mode: json['mode'] == GalleryWatchMode.ask.name ? GalleryWatchMode.ask : GalleryWatchMode.automatic,
        watchFrom: DateTime.tryParse(json['watchFrom'] as String? ?? ''),
        albums: {
          if (albums is Map)
            for (final entry in albums.entries)
              if (entry.key is String && entry.value is bool) entry.key as String: entry.value as bool,
        },
      );
    } on Object {
      return const GalleryWatchSettings();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is GalleryWatchSettings &&
      other.enabled == enabled &&
      other.mode == mode &&
      other.watchFrom == watchFrom &&
      other.albums.length == albums.length &&
      albums.entries.every((e) => other.albums[e.key] == e.value);

  @override
  int get hashCode => Object.hash(enabled, mode, watchFrom, Object.hashAllUnordered(albums.entries.map((e) => '${e.key}=${e.value}')));
}
