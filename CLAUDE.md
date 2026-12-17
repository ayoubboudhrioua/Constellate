# Constellate — project guide for Claude Code

Constellate is a Flutter mobile app (Android first, iOS later) built by a 4-person student team at Sup'COM
(Ayoub Boudhrioua, Mohamed Amine El Ghezal, Abdelaziz Addali, Rana Touati) for a mobile development course.
It turns a student's course material into a personal knowledge universe:
**a course is a star, a concept is a planet, a typed relation between concepts is gravity.**
Neglected concepts look dry and faded; a 2-minute active-recall session brings them back into orbit.

Visual + UX rules live in @docs/design-brief.md. Read it before building or changing any screen.

## Current phase: MVP (snippet phase finished 1 Dec 2026)

We are building the real app: one complete learning loop that works **offline on an Android phone**:
**create a course → add a concept (typed, or from a photo) → see it as a planet in the Galaxie → review it →
Liste shows what is due next and why.** Deliverables: a signed release APK, the source on Git, the technical
architecture document and the final report (in `docs/`). Progress and decisions: `docs/progress.md`.

The snippet code was moved (with `git mv`) into `lib/core/` and `lib/features/`; reuse and extend it, don't rewrite it.

### MVP scope (priority order)
1. Navigation shell (`go_router` + `StatefulShellRoute`), routes as in the design brief
2. Drift database (`schemaVersion = 1`), a repository interface per aggregate + Drift implementations
3. Demo seed « Réseaux IP » + « Réseaux cellulaires » with past review events
4. Bibliothèque · 5. Planète (fiche concept) · 6. Galaxie + Cours · 7. Révision · 8. Liste · Aujourd'hui
9. Onboarding + Réglages (Plan / Galaxie themes) · 10. Capture (typed, or photo → ML Kit Latin OCR)
11. Data control (JSON export, delete all data; CSV and Markdown since item 16)
12. Added 2 Dec 2026 to match the mockups (the Objectif 4 deck, not kept in the repo): daily reminders (local notifications),
    Mode Ciel (compass), home-screen widget « À revoir en priorité », PDF import (pages rendered, then OCR)
13. Added 4 Dec 2026 after the phone test: a rule-based concept spotter for the OCR (no titles, dates,
    headers…), « Import intelligent » (several files sorted: course material vs personal photo, filed in
    the course their words point to), and Wikipédia on the Planète page — on demand only, the one
    network use (`dart:io`, no extra package); the concept's name and its course's name are the only things sent
    (since 17 Dec 2026: the article is chosen by rules in `wikipedia/domain/article_ranking.dart`, or the
    student is asked « Lequel correspond ? »).
14. Added 8 Dec 2026: « Photos de cours automatiques » (`photo_manager`). Opt-in, off by default, the permission
    asked only when switched on (images only; Android 14 « photos choisies » works). While the app is open, new
    photos are pre-filtered (album, size, date), read by ML Kit on the phone, then filed by rules
    (`gallery_watch/domain/auto_import_policy.dart`): added on their own, « À vérifier », or ignored. A personal
    photo is never copied and its text never kept: only its gallery id and the verdict. Undo with « Retirer ».
15. Added 9 Dec 2026 (post-MVP round): card formats « Définition », « Texte à trous », « Comparaison »,
    « Relation » (`review/domain/card_format.dart`). Still one review item per concept; the format is
    `past answers % formats that apply`; the scheduler never sees it.
16. Added 9 Dec 2026: CSV and Markdown exports next to the JSON backup (`settings/domain/study_export.dart`):
    CSV with « ; », UTF-8 BOM, RFC 4180 quoting, formula cells prefixed « ' »; Markdown by course. No ids, no paths.
17. Added 9 Dec 2026: « Partager vers Constellate » (no package): `SEND` / `SEND_MULTIPLE` intent-filters (images,
    PDF), `SharedFilesReceiver.kt` checks and copies each file (resolver type + first bytes, 20 files, 50 MB),
    channel `tn.supcom.constellate/share`, `/capture/shared` → OCR or Import intelligent; copies deleted after.
    `routeRequests` waits for the onboarding; the onboarding screen no longer navigates (the redirect does).
18. Added 9 Dec 2026: « Mode examen » (schema 3, nullable `courses.examDate`): « Préparer un examen » on the course
    page, a Liste chip « Examen X · J-n » from 14 days before, « Révision d'examen » = every concept of the course
    (`review/domain/exam_queue.dart`: new → fragile → lowest box, ≤ 20). Grades count as usual; past the day it
    all disappears by itself (`core/domain/exam.dart`). Scheduler and priority formula unchanged.

### Out of scope (do NOT build)
Accounts, backend, sync, AI (the « smart » features are explainable rules, not models), memory percentages /
forgetting curves, iOS build, Arabic OCR, a custom camera screen (needs the `camera` package, not approved),
reading the gallery while the app is closed (needs `workmanager`, not approved), reading photos from before
the switch-on beyond « Analyser aussi les 7 derniers jours ».
Leave a `// TODO(post-mvp):` comment where one would plug in, nothing more.

## Tech stack (fixed — do not swap without asking)
- Flutter stable, Dart, null safety. UI strings in **French**; code, identifiers and comments in **English**.
- State: `provider` + MVVM (`ChangeNotifier` ViewModels). No Riverpod/Bloc/GetX.
- Packages: `provider`, `uuid`, `crypto`, `google_fonts` (fonts bundled in `assets/fonts/`, runtime fetching off),
  `intl`, `go_router`, `drift` + `drift_flutter`, `google_mlkit_text_recognition`, `image_picker`, `path_provider`,
  `share_plus`, `flutter_local_notifications`, `timezone`, `home_widget`, `sensors_plus`, `file_picker`, `pdfrx`,
  `photo_manager` (gallery watch only);
  dev: `drift_dev`, `build_runner`, `integration_test`, `flutter_launcher_icons`.
  Ask before adding any other package.
- IDs: UUID v4 strings (`uuid` package).
- Planet identity seed: SHA-256 of the concept id (`crypto` package). Never use `hashCode` for visuals.
- Add packages with `flutter pub add <name>` so the latest compatible version resolves. Don't hand-pin versions.

## Folder layout (MVP)
```
lib/
  main.dart                 # bootstrap: open the database, load settings, runApp
  app.dart                  # ConstellateApp: providers + MaterialApp.router
  core/
    theme/                  # tokens.dart, palette.dart (Plan / Galaxie), theme.dart
    ui/                     # shared UI kit: AppBackground, AppScaffold, ClayButton, SurfaceCard, StatusChip,
                            # CourseStar, planet/ (ClayPlanet painter + widget)
    domain/                 # shared pure-Dart entities: Concept, Course, EdgeType, ConceptStatus, PlanetParams
    router/                 # go_router config + the shell with the bottom bar
    settings/               # AppSettings (onboarding done, reduce motion, reminders, gallery watch)
    database/               # Drift tables, AppDatabase, migrations
  features/<feature>/       # library, concept_detail, sky (Galaxie + Cours), review, today (Liste), onboarding,
                            # settings, capture, gallery_watch (« Photos de cours automatiques »)
    domain/                 # pure Dart logic + repository interfaces (no Flutter imports)
    data/                   # Drift implementations of the repositories
    presentation/           # screens, widgets, ChangeNotifier view models
test/core/... test/features/<feature>/...   # mirrors lib/
integration_test/           # the full learning loop
```
- `core/` never imports `features/`, except `core/router/`, which puts the feature screens together.
  A feature may import `core/` and another feature's `domain/`, never another feature's screens or
  ViewModels. One shared sheet is the exception: `showConceptForm` (`library/presentation/concept_form_sheet.dart`)
  is opened from the Library, the Fiche concept, Today and Capture.
- Domain logic (scheduler, priority score, planet params, orbit layout) is pure Dart and unit-tested.
- Inject a clock (`DateTime Function() now`) into anything time-dependent so tests can simulate days.

## Data model (Drift, `lib/core/database/`)
Core rule: **a concept is not a resource.** One concept can belong to several courses and come from several
sources; never create duplicate concepts for the same idea — offer to merge/link instead.

| table | key fields |
|---|---|
| courses | id, name, colorIndex, createdAt, archived, examDate? (schema 3) |
| concepts | id, name (unique, normalized lowercase/trimmed for comparison), definition, createdAt |
| course_concepts | courseId, conceptId, importance (0–1) — PK (courseId, conceptId) |
| sources | id, type (manual/photo), localPath?, rawText?, createdAt |
| evidence_links | id, conceptId, sourceId, excerpt |
| concept_edges | id, fromConceptId, toConceptId, type, createdAt |
| review_items | id, conceptId, prompt, answer |
| review_events | id, reviewItemId, grade (again/hard/good/easy = « Oublié / Hésitant / Bien / Facile »), reviewedAt — **append-only, never update/delete** |
| schedule_state | reviewItemId (PK), box (1–5), dueAt, lastReviewedAt, lapses, algoVersion |
| gallery_items | assetId (PK, the gallery's id), seenAt, verdict, reason, isScreenshot, courseId?, sourceId?, pendingJson?, created/linked concept ids — the watcher's memory; not exported, cleared by « Tout supprimer » |

Edge types (enum): `prerequisiteOf`, `partOf`, `illustrates`, `contrastsWith`, `similarTo`.
`similarTo` must never be shown or treated as a prerequisite. Use foreign keys; cascade only course_concepts and
evidence_links on concept delete. Started at `schemaVersion = 1`; now **3** (`gallery_items` in 2, 8 Dec 2026; `courses.examDate` in 3,
9 Dec 2026). Each
new version: `dart run drift_dev make-migrations`, a `stepByStep` step in `onUpgrade`, and its migration test
(`test/drift/constellate/`).

## Scheduler (deterministic, algoVersion = "leitner-v1")
- Boxes and intervals: box1 = 0 d (same day), box2 = 1 d, box3 = 3 d, box4 = 7 d, box5 = 14 d.
- Again → box 1, lapses++ · Hard → same box, due in max(1 d, interval/2) · Good → box+1 · Easy → box+2 (max 5).
- New concepts start in box 1, due now.
- Priority for ordering Today: `P = 0.40*U + 0.25*I + 0.20*F + 0.10*C + 0.05*D`
  (U urgency from overdue days, I course importance, F fragility from recent again/hard, C prerequisite out-degree,
  D explicit "review this" flag — each normalized 0–1).
- Every due item gets a French reason string, e.g. « À revoir aujourd'hui : 2 rappels difficiles récemment ».
- Wording is honest: "risque estimé", "priorité", never "tu as oublié".

## Commands
- `flutter pub get`
- `dart run build_runner build` after changing Drift tables
- `flutter run` (Android phone or emulator) · `flutter test` · `flutter test integration_test -d <device>`
- `flutter analyze` and `flutter test` must pass before you say a task is done.
- Release: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols`.
  Release = our own key (`android/key.properties`, outside git, see `docs/security.md`), never the debug key.

## Working rules
- Work in small, reviewable steps. Before a big change, use plan mode and show the plan first.
- One feature per local git branch (`feat/<name>`), small conventional commits (`feat:`, `fix:`, `chore:`,
  `test:`, `docs:`, `refactor:`), merged into local `main` with `git merge --no-ff`. Never commit directly to
  `main`, never rewrite history, never push (Ayoub pushes). Never commit secrets, keystores or `.env` files.
- This is a graded student project and the team must be able to explain every file at the defense:
  after each step, write a short plain-language summary of what you built, why, and which files changed,
  and point out one thing the teammate should read closely. Prefer clear, idiomatic code over clever code.
- Don't rewrite files unrelated to the current task. Don't reformat the whole project.
- Keep features small and focused on the learning loop. Widget tests for each screen's main states
  (loading, empty, data, error); unit tests for every domain rule.
- Accessibility: tap targets ≥ 48 dp, `Semantics` labels on planets and icon buttons, status never conveyed by
  color alone (always icon + text), respect `MediaQuery.disableAnimations`.
