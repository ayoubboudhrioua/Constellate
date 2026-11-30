# clay_planet
- **Proves:** a concept id always gives the same unique clay planet: `PlanetParams` (pure Dart, `domain/`) seeded from SHA-256 of the id, drawn by a `ClayPlanet` CustomPainter; demo = grid of 12 planets.
- **Tests:** `test/snippets/clay_planet/`: same id gives same params, params stay in range. Never use `hashCode` for visuals.
- **Run:** `flutter run -d chrome`, then « Planètes en argile » · `flutter test test/snippets/clay_planet`.
- **In the MVP:** every concept's planet on the Sky, Library and concept detail screens.
