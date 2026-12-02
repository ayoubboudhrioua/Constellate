/// Typed relation between two concepts (same enum as the MVP `concept_edges.type`).
enum EdgeType {
  prerequisiteOf,
  partOf,
  illustrates,
  contrastsWith,
  similarTo;

  /// Directional types get an arrowhead (A → B means something different from B → A).
  /// `similarTo` and `contrastsWith` go both ways. `similarTo` is never a prerequisite.
  bool get isDirectional =>
      this == prerequisiteOf || this == partOf || this == illustrates;
}
