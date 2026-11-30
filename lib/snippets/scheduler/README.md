# scheduler
- **Proves:** the Leitner scheduler (`leitner-v1`), the priority score and the French reason strings work, as pure Dart in `domain/` with an injected clock.
- **Tests:** `test/snippets/scheduler/`: every grade, box limits 1–5, lapses, priority, reason strings. Demo: tap grade buttons, see box + due date.
- **Run:** `flutter test test/snippets/scheduler` · `flutter run -d chrome`, then « Planificateur ».
- **In the MVP:** moves unchanged into the review feature and orders the Aujourd'hui list.
