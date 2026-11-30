/// The review status drawn ON TOP of a planet. It never changes the planet itself
/// (color, size, dimples, ring stay the same), only adds a halo / ring / badge.
// TODO(mvp): merge with design_kit's ReviewStatus into one ConceptStatus.
enum PlanetStatus {
  none,

  /// « À revoir »: amber halo.
  due,

  /// « Fragile »: dashed coral ring.
  fragile,

  /// « Stable »: thin cyan ring.
  stable,

  /// « Nouveau »: small ochre sparkle badge.
  fresh,
}
