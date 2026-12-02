/// The 4 review statuses of a concept (design brief, « Status »).
// TODO(mvp): merge with clay_planet's PlanetStatus into one ConceptStatus.
enum ReviewStatus {
  /// « À revoir »: due today.
  due,

  /// « Fragile »: at least 2 again/hard in the last 5 reviews.
  fragile,

  /// « Stable »: box 4 or 5.
  stable,

  /// « Nouveau »: never reviewed.
  fresh,
}
