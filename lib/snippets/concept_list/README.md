# concept_list
- **Proves:** the MVVM pattern: a `ChangeNotifier` ViewModel (via `provider`) over an in-memory repository, to add / edit / delete concepts.
- **Rule:** duplicate-name guard: names are compared trimmed + lowercase; a duplicate shows « Ce concept existe déjà » with « Ouvrir » to open the existing one. Tested in `test/snippets/concept_list/`.
- **Run:** `flutter run -d chrome`, then « Liste des concepts ».
- **In the MVP:** the in-memory repository is swapped for a Drift one behind the same interface; the Bibliothèque screen.
