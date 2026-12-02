/// The review status of a concept, shown as a status chip (icon + label) and as a
/// layer drawn ON TOP of its planet. The status never changes the planet itself.
///
/// Merged from the snippets' `PlanetStatus` (clay_planet) and `ReviewStatus` (design_kit).
enum ConceptStatus {
  /// Reviewed before, not due, not fragile, not yet stable: « À jour ». No layer on the planet.
  none,

  /// « À revoir »: due now. Amber halo.
  due,

  /// « Fragile »: at least 2 again/hard in the last 5 reviews. Dashed coral ring.
  fragile,

  /// « Stable »: box 4 or 5. Thin cyan ring.
  stable,

  /// « Nouveau »: never reviewed. Small ochre sparkle.
  fresh,
}
