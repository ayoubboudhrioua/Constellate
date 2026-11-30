# mini_sky
- **Proves:** a course can be drawn as a star with 6–8 planets on dashed orbits, relation lines between them, and tap a planet to see its name in a bottom sheet.
- **Domain:** orbit layout (where each planet sits) and the tap hit-test are pure Dart in `domain/`, tested in `test/snippets/mini_sky/`. Reuses `ClayPlanet` from clay_planet. In-memory demo data (« Réseaux IP »).
- **Run:** `flutter run -d chrome`, then « Mini ciel ».
- **In the MVP:** the Ciel (Sky) tab, with pinch/pan and real data.
