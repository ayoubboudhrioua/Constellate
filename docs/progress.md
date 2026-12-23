# Constellate — development log

How the app was built, in order, from 2 Dec 2026. Each phase starts with its plan; each finished feature adds
what was built, the files, the owner and the one thing the owner must read closely. Entries describe the app on
their date, so an early one can be out of date: the current state is in the `README.md`.
« The project guide » is the team's rules file for its AI coding assistant; it is no longer in the repo.

## Status at a glance

| Phase | Branch | State |
| --- | --- | --- |
| 0. Starting state | — | done (2 Dec 2026) |
| A. App skeleton | `feat/app-skeleton` | done, merged into `main` |
| B. Local data | `feat/database` | done, merged into `main` |
| C. Features 4 → 11 | `feat/library`, `feat/concept-detail`, `feat/sky`, `feat/review`, `feat/today`, `feat/onboarding-settings`, `feat/capture`, `feat/data-control` | done, merged into `main` |
| D. Quality | `feat/quality` | done, merged into `main`; the phone tests of 4 and 17 Dec led to D3 and I |
| D2. Mockup redesign | `feat/mockup-theme`, `feat/sky-mode`, `feat/reminders`, `feat/home-widget`, `feat/pdf-import`, `fix/mockup-details` | done, merged into `main` |
| D3. After the first phone test | `fix/system-nav-bar`, `feat/smarter-ocr`, `feat/smart-import`, `feat/wikipedia` | done, merged into `main` |
| E. Release & security (MobSF) | `feat/release-security`, `fix/release-build` | done, merged into `main`; release APKs signed with our key and checked on the emulator |
| G. Photos de cours automatiques | `feat/gallery-watch` | done, merged into `main` (checked on the emulator; phone checklist §P) |
| H1. Questions « Texte à trous », « Comparaison », « Relation » | `feat/question-variants` | done, merged into `main` |
| H2. Export CSV et Markdown | `feat/export-formats` | done, merged into `main` |
| H3. « Partager vers Constellate » | `feat/share-target` | done, merged into `main` |
| H4. « Mode examen » | `feat/exam-mode` | done, merged into `main` |
| I-A. OCR reliability | `fix/ocr-reliability` | done, merged into `main` (checked on the emulator; phone checklist §U) |
| I-B. Wikipédia relevance | `fix/wikipedia-relevance` | done, merged into `main` (checked on the emulator; phone checklist §V) |
| I-C. App icon « Orbit C » | `feat/app-icon` | done, merged into `main` (checked on the emulator; phone checklist §W) |
| F. Documents | — | README and docs updated for the final submission (23 Dec 2026) |

## 0. Starting state (2 Dec 2026)

- `main` at `8b98bc5` (2 commits: snippets + typo fix). `flutter analyze` clean, 92 tests green.
- Flutter 3.47.9 / Dart 3.13.7. Android SDK 36 (platform android-37, build-tools 36), Android Studio JBR,
  emulator `Medium_Phone_API_37.0`. `flutter doctor` still says *cmdline-tools missing* (licence file
  `android-sdk-license` is present); a debug APK build is used to prove the toolchain works.
- Ayoub approved the extra packages: `drift_dev`, `build_runner` (dev), `path_provider`, `share_plus`.

## Decisions (ambiguities resolved; project guide + design brief win)

1. **No formal plan mode**: plan mode needs an approval click; the prompt says to execute without waiting.
   Each phase plan is written here instead.
2. **Settings live in Drift** (`app_settings` key/value table), not `shared_preferences`.
3. **Folder rule**: `core/` never imports `features/`. Features may import `core/` and another feature's
   `domain/`, never another feature's `presentation/` (only the router composes screens).
4. **Shared entities** (`Concept`, `Course`, `EdgeType`, `ConceptStatus`, `PlanetParams`) live in
   `lib/core/domain/` because every feature uses them.
5. **The router is the composition root**: `core/router/` is the only part of `core/` allowed to import
   feature screens (rule written in the project guide).
6. **`flutter_localizations`** (part of the Flutter SDK, like `integration_test`) is used so Flutter's own
   texts (back tooltip, dialogs, copy/paste menu) are in French. No pub.dev package was added for it.
7. **`ConceptStatus.none`** (« À jour ») covers a concept reviewed before, not due, not fragile, not yet stable.
8. **Status precedence**: Nouveau > Fragile > À revoir > Stable > À jour. A fragile concept that is due shows
   « Fragile » (more useful than « À revoir »); its reason string still says it is due.
9. **Toolchain**: `flutter doctor` still reports *cmdline-tools missing*, but a debug APK built fine
   (first Gradle build ~23 min, it installed the NDK and CMake). Not blocking.
10. **Priority flag (D)** is stored as `schedule_state.flagged` (not in the project guide's table list): it is
    scheduling state, set by « Revoir en priorité », cleared by the next review.
11. **One review card per concept** (`review_items.concept_id` UNIQUE): prompt = name, answer = definition,
    kept in sync when the concept is edited.
12. **Append-only vs. delete**: a trigger refuses any UPDATE on `review_events`. Events are only deleted
    together with their concept (user deletes it, or « Supprimer toutes mes données »): the user stays in
    control of their data.
13. **Merge keeps the kept concept's review history**; the duplicate's history goes with it.
14. **Dates are stored as ISO-8601 text** (`store_date_time_values_as_text`): readable in exports.
15. **Screen tests run the whole app** (router + real repositories on in-memory SQLite, clock frozen at
    2 Dec 2026 10:00, phone-sized 412 × 915 view). Test databases close their streams synchronously
    (`closeStreamsSynchronously`) so no Drift timer outlives a test.
16. **Library course tap opens that course's Sky** (`/sky/:courseId`); archived courses have no sky.
17. **`InMemoryConceptRepository` removed**: no code used it any more once tests ran on in-memory SQLite.
18. **Shared concept form**: `showConceptForm` (library) is opened from the Library, the Fiche and Capture.
    Rather than an indirection layer, the project guide names it as the one presentation file other features may import.
19. **Relation picker shows 8 readings, not 5 types**: from the concept on screen a directional type has two
    readings (« Prérequis de… » / « Nécessite… »); the student picks the sentence, the app stores from/to.
20. **History letters follow the brief** (A / H / G / E); each dot also has a French tooltip and screen-reader
    label (« Bien, le 30 nov. »).
21. **Screen-reader nodes merge neighbouring texts** (Flutter's default): e.g. the Fiche header reads « Planète
    de « RIP », RIP, Statut : À revoir ». Tests match a part of the label.
22. **Course chips change the course in place** (no navigation, so no growing back stack); `/sky/:courseId`
    is the deep link used by the Library.
23. **Big courses**: orbits overflow outwards (the brief's "1–3 orbits" holds up to ~12 concepts per orbit on a
    phone); planets shrink to a 44 dp minimum; the canvas starts zoomed out to fit. Smoothness on a real phone
    is checked in Phase D (profile mode).
24. **Sky tests turn « Réduire les animations » on**: the idle drift is an endless animation; one test checks
    that the drift happens (and stays within 2 dp) when animations are allowed.
25. **A session holds at most 10 cards** (the brief's « ≈ 2 min »), chosen once at the start (a snapshot), in
    the same order as Today (`dueQueue`: priority, then oldest due date, then name).
26. **Grade buttons are a 2 × 2 grid**, not one row: four clay buttons in one row are too narrow on a 412 dp
    phone for « Difficile » at body size; 2 × 2 keeps each target large.
27. **French plurals**: singular for 0 and 1 (« 0 redescend »), plural from 2.
28. **Streak (« SÉRIE »)** counts calendar days with at least one review, back from today; it stays alive if
    the last review was yesterday (today is not over). « RÉVISÉS 7J » counts answers in the last 7 × 24 h.
29. **Greeting**: « Bonjour » from 05:00 to 17:59, « Bonsoir » otherwise.
30. **Process slip, fixed**: `feat/today` was merged while `flutter analyze` reported 2 unused imports in a
    test (a shell pipe hid the exit code). Fixed on `fix/today-test-imports`, merged `--no-ff`; every merge now
    goes through a check that fails on any analyzer issue or failing test.
31. **After onboarding**: « Créer mon cours » opens that course's (empty) sky, which says how to add a concept;
    « Explorer un cours démo » opens Today.
32. **Reset demo keeps the settings** (onboarding stays done, reduce motion unchanged); « Supprimer toutes mes
    données » (feature 11) also resets the onboarding.
33. **Release build note (Phase E)**: the ML Kit plugin's Kotlin code imports the Chinese / Devanagari /
    Japanese / Korean recognizer options, but only the Latin library is bundled; R8 will need `-dontwarn`
    rules for those classes.
34. **No camera permission is declared**: `image_picker` opens the phone's camera app through an intent, so
    the app never asks for the camera permission; the camera only opens when the student taps « Photo du
    tableau ». The gallery uses Android's photo picker (no storage permission either).
35. **OCR lines are cleaned before display** (`cleanLines`): spaces collapsed, lines without letters and
    duplicates dropped. ML Kit gives no per-line confidence on Android, so the screen always says the reading
    can be wrong and offers a pencil to correct each line.
    **Corrected 17 Dec 2026:** wrong. `google_mlkit_text_recognition` 1.0.3 sends `line.angle` and
    `line.confidence` on Android (`TextRecognizer.kt`). Since I-A they are used: the angle puts a turned page
    back in reading order, the average confidence shows « Lecture peu sûre » (see I-A).
36. **A recognized line that is already a concept is linked**, never duplicated; it still gets the photo as
    evidence. Typed concepts get no source (the Fiche says « Ajouté à la main le … »).
37. **Export goes through the share sheet only**: the JSON file is written to the app's temporary folder and
    the student chooses where it goes; nothing is sent automatically. Settings are not exported.
38. **« Supprimer toutes mes données »** deletes every row (children first), the kept photos, and sets the
    onboarding back to "not done", so the app looks like a fresh install. Settings rows stay (reduce motion).
39. **Text contrast is tested from the tokens**, not with Flutter's pixel-sampling `textContrastGuideline`:
    on the blueprint paper the sampler takes the grid line (1.21:1 against the paper) for the text colour and
    reports 1.4:1 for text that is really 14:1. `test/core/theme/contrast_test.dart` checks every text /
    background pair the screens use against WCAG AA (lowest: 5.36:1, dark text on terracotta).
40. **Integration test target**: the Android emulator (the project has no Windows desktop target, and Android
    is the product). The test uses an in-memory database and turns « Réduire les animations » on so
    `pumpAndSettle` can finish.

## Phase A — app skeleton (plan)

Goal: the real app shell replaces the snippet gallery; snippet code moves (with `git mv`) into
`lib/core/` and `lib/features/`; every existing test keeps passing.

- [x] Ignore signing files early: `key.properties`, `*.jks`, `*.keystore` in `.gitignore`
- [x] Project guide: "Current phase" → MVP; folder layout → core/features; branch rule → `feat/<name>`
- [x] `git mv` theme → `lib/core/theme/`
- [x] `git mv` design kit widgets → `lib/core/ui/`; planet painter + widget → `lib/core/ui/planet/`
- [x] `git mv` `planet_params.dart` → `lib/core/domain/`
- [x] Merge `PlanetStatus` + `ReviewStatus` → `lib/core/domain/concept_status.dart` (+ style extension in `core/ui`)
- [x] `git mv` scheduler domain → `lib/features/review/domain/`
- [x] `git mv` concept_list → `lib/features/library/` (domain + view model + form sheet)
- [x] `git mv` mini_sky domain + painter → `lib/features/sky/`, demo screen → `sky_screen.dart`
- [x] `git mv` tests to `test/core/...` and `test/features/...`; delete demo-only screens/tests
- [x] `go_router` shell: `StatefulShellRoute` with 4 branches + centre `+` (Capture sheet), all routes of the
      design brief with placeholder screens on `BlueprintBackground`
- [x] Delete the gallery (`main.dart` → `app.dart` + router), delete `gallery_test.dart`
- [x] Router test: tabs switch, `+` opens the sheet, `/review` has no bottom bar
- [x] `flutter analyze` clean, `flutter test` green → merge `--no-ff` into `main`

Files touched: `lib/**`, `test/**`, the project guide, `.gitignore`, `pubspec.yaml` (go_router).
Risks: import paths after moves (fixed by analyzer); `go_router` API changes (check the resolved version).

### Phase A — done (2 Dec 2026)

**What and why.** The snippet gallery is replaced by the real app frame. The snippet code moved with `git mv`
(history kept: `git log --follow` works) into `lib/core/` (theme, UI kit, shared entities) and
`lib/features/` (library, sky, review). The two status enums became one `ConceptStatus`. A go_router
`StatefulShellRoute` gives the bottom bar *Aujourd'hui · Ciel · [+] · Bibliothèque · Réglages*; the centre
`+` is a round `ClayButton` that opens the Capture sheet; `/concept/:id`, `/review`, `/capture/ocr` are
full-screen. The app redirects to `/onboarding` until `AppSettings.onboardingDone` is true.
Every screen now sits on `BlueprintScaffold` (grid background); the concept form uses `ClayButton`.

**Commits.** `55a8fd6` (project guide + this log), `59fc90b` (the `git mv` renames and deletions only: its
message also lists content changes, but those landed in the next commit), `e67e880` (content: status merge,
shell, router, settings, placeholders).

**Files.** `lib/app.dart`, `lib/main.dart`, `lib/core/router/{app_router,app_shell,routes}.dart`,
`lib/core/settings/app_settings.dart`, `lib/core/ui/{blueprint_scaffold,coming_soon,concept_status_style}.dart`,
`lib/core/domain/{concept_status,edge_type}.dart`, placeholder screens in `lib/features/*/presentation/`,
`test/core/router/app_router_test.dart` (5 tests). Tests: 92 green (87 moved + 5 new).

**Owner:** Ayoub (navigation shell). **Read closely:** the `redirect` function in
`lib/core/router/app_router.dart` — how the onboarding gate works and why `refreshListenable` re-runs it.

## Phase B — local data (plan)

- [x] `drift`, `drift_flutter`, `path_provider`; dev `drift_dev`, `build_runner`
- [x] `lib/core/database/`: tables (9 + `app_settings`), trigger, `AppDatabase` (schemaVersion 1, FKs on)
- [x] Migration tooling: `build.yaml`, `drift_schemas/constellate/drift_schema_v1.json`, schema test
- [x] Repository interfaces (domain) + Drift implementations (data) per aggregate; tests on in-memory SQLite
- [x] Demo seed « Réseaux IP » + « Réseaux cellulaires » with past review events
- [x] Fonts bundled in `assets/fonts/` (verified SHA-256), runtime fetching off, OFL licences registered
- [x] `main.dart` opens the database; `providers.dart` provides the repositories

Risks met: SQLite in host tests (works: `sqlite3` 3.x bundles SQLite through build hooks); trigger created
before its table (fixed by importing `tables.dart` in `triggers.drift`).

### Phase B — done (2 Dec 2026)

**What and why.** The app now stores everything in one local SQLite file through Drift, so it works
offline. The schema follows the project guide exactly and the database enforces the rules itself: unique
normalized concept names, foreign keys (cascade only for `course_concepts` and `evidence_links`), no
UPDATE on `review_events`, box 1–5, importance 0–1, no self-relation, no duplicate relation. Each aggregate
has an interface in a feature's `domain/` and a Drift implementation in its `data/`; screens only see the
interfaces (via Provider). `ConceptReviewInfo` gathers, for each concept, what Today / Sky / Fiche need,
and computes status, priority and reason from an injected `now`. Grades are saved in one transaction
(event + schedule). The demo seeder uses the same repositories and replays past reviews with the real
scheduler. Fonts are bundled, so the first launch needs no internet; widget tests can now use the real theme.

**Files.** `lib/core/database/{tables,app_database,triggers.drift,row_mappers,drift_settings_store}.dart`,
`lib/core/domain/{course,concept_relation,source,clock,grade}.dart`, `lib/features/*/domain/*_repository.dart`,
`lib/features/*/data/drift_*_repository.dart`, `lib/features/review/domain/concept_review_info.dart`,
`lib/features/onboarding/domain/{demo_data,demo_seeder}.dart`, `lib/providers.dart`, `lib/main.dart`,
`assets/fonts/*`, `build.yaml`, `drift_schemas/`, tests in `test/core/database/`, `test/drift/`,
`test/features/*/data/`, `test/features/onboarding/`. Tests: 128 green.

**Owner:** Ayoub (database + repositories). **Read closely:** `recordGrade` in
`lib/features/review/data/drift_review_repository.dart` — the transaction that appends the event and moves
the schedule — and `_deleteConcept` in `drift_concept_repository.dart` (why the order of deletes matters).

## Phase C — features 4 → 11 (plan)

One branch per feature, merged `--no-ff` into `main` when analyze + tests are green.
Screen tests run the whole app (`ConstellateApp` + router) on an in-memory database with a fixed clock
(`test/helpers/pump_app.dart`), so they test real navigation and real SQL.

- [x] 4 `feat/library` — Bibliothèque: Cours / Concepts segments, search; courses create / rename / archive /
      delete; concepts create (optionally in a course) / edit / delete / merge; link to several courses.
      `ConceptListViewModel` → `ConceptEditor` (domain, duplicate guard against the database) + `LibraryViewModel`.
- [x] 5 `feat/concept-detail` — Fiche concept: planet header + annotation lines, definition, courses, sources,
      relations by type (typed picker with one-sentence explanations), history dots, next due + reason,
      « Revoir en priorité », « Réviser ce concept ».
- [x] 6 `feat/sky` — one constellation per course from the database, course chips, list toggle, sheet with
      « Ouvrir » / « Réviser maintenant », orbit overflow for big courses (40 concepts).
- [x] 7 `feat/review` — full-screen session, reveal, 4 grades with next interval, one transaction per grade,
      end summary (box moves).
- [x] 8 `feat/today` — due list ordered by priority with reasons, hero card, stats strip, empty state.
- [x] 9 `feat/onboarding-settings` — 2-page onboarding (first course or demo), Réglages (reduce motion,
      reset demo, version, about + licences).
- [x] 10 `feat/capture` — « Écrire un concept », photo / gallery → ML Kit Latin OCR → lines → course →
      concepts + photo source + evidence; empty-recognition message.
- [x] 11 `feat/data-control` — JSON export via share sheet, « Supprimer toutes mes données ».

### 4. Bibliothèque — done (`feat/library`)

**What and why.** The library is the list view of everything (the accessible counterpart of the Sky).
Segments *Cours / Concepts*, one search field. Courses: create, rename, archive, delete (the concepts stay,
"a concept is not a resource"). Concepts: create (optionally straight into a course), edit, delete, add to
another course, merge into another concept. The duplicate guard now asks the database (`ConceptEditor`), and
a duplicate offers « Ouvrir » or « Ajouter à ce cours » instead of creating a second concept.
`LibraryViewModel` listens to 4 streams and rebuilds its rows; an error stays until « Réessayer » (bug found
by the error-state test: a later stream used to hide the error).

**Files.** `lib/features/library/domain/concept_editor.dart` (moved from the snippet view model),
`lib/features/library/presentation/{library_screen,library_view_model,concept_form_sheet}.dart`,
`lib/core/ui/{dialogs,course_star,pickers,status_message}.dart`, `test/helpers/pump_app.dart`,
`test/features/library/{concept_editor_test,library_screen_test}.dart`. Tests: 130 green.

**Owner:** Mohamed Amine El Ghezal. **Read closely:** `ConceptEditor.add` and `_check` in
`concept_editor.dart` (the "one idea = one concept" rule), then how `concept_form_sheet.dart` turns a
`DuplicateName` into the two choices « Ouvrir » / « Ajouter à ce cours ».

### 5. Fiche concept — done (`feat/concept-detail`)

**What and why.** The concept's page: big planet with annotation lines, then plate cards — definition,
courses (chips to unlink, « Ajouter à un cours »), sources (« D'où vient ce concept ? », with the photo
thumbnail when there is one), relations grouped by type, review (history dots, box, next due date, honest
reason, « Revoir en priorité »), and « Réviser ce concept ». Adding a relation is two steps: pick a reading
with its one-sentence explanation (so « Ressemble à » is never mistaken for a prerequisite), then the
other concept. `PlateCard` became a `Material` so tappable rows inside it show their ripple (found by the
tests' assertion).

**Files.** `lib/features/concept_detail/presentation/{concept_detail_screen,concept_detail_view_model,relation_picker}.dart`,
`lib/core/ui/{edge_type_style,grade_style}.dart`, `lib/core/ui/plate_card.dart`,
`test/features/concept_detail/concept_detail_screen_test.dart`. Tests: 136 green.

**Owner:** Mohamed Amine El Ghezal. **Read closely:** `relationGroups` and `addRelation` in
`concept_detail_view_model.dart` — how one stored edge (from, to, type) becomes « Nécessite → Table de
routage » on one page and « Prérequis de → OSPF » on the other.

### 6. Ciel — done (`feat/sky`)

**What and why.** The sky now shows real courses from the database: chips to switch course, the
constellation (orbits by box, relations with type labels and arrowheads), the plate caption, « Recentrer »,
and a list view with the same concepts and statuses (the accessible equivalent). Tapping a planet lifts it
and opens a sheet with « Ouvrir » (Fiche) and « Réviser maintenant » (review of that concept). For big
courses the pure layout pushes planets to outer orbits when an orbit is full, so 40 concepts never overlap;
each planet is cached in its own `RepaintBoundary` so panning doesn't repaint them.

**Files.** `lib/features/sky/domain/orbit_layout.dart` (overflow), `lib/features/sky/presentation/{sky_screen,sky_view_model,sky_canvas,sky_painter}.dart`
(`sky_canvas.dart` is the snippet screen moved with `git mv`), `lib/core/router/app_router.dart`,
`test/features/sky/{orbit_layout_test,sky_screen_test}.dart`. Tests: 147 green.

**Owner:** Ayoub. **Read closely:** step 3 of `layoutOrbits` (the overflow loop) and `_onSkyTap` in
`sky_canvas.dart` — how a finger position becomes a concept through the pure hit test.

### 7. Révision — done (`feat/review`)

**What and why.** A full-screen session without the bottom bar. The cards are the due concepts in priority
order (at most 10), or a single concept for « Réviser maintenant ». Front: the concept name on a clay slab;
« Afficher la réponse » flips it (a cross-fade when animations are reduced) to the definition and a source
excerpt. Four grade buttons show the wait each one would give (`<1 J`, `1 J`, `3 J`...). Each grade is
saved immediately through `ReviewRepository.recordGrade` (one transaction: event + schedule), so closing
the session loses nothing. The end screen lists what moved (« BOX 1 → 2 »).

**Files.** `lib/features/review/domain/review_queue.dart`, `lib/features/review/presentation/{review_session_screen,review_session_view_model}.dart`,
`test/features/review/domain/review_queue_test.dart`, `test/features/review/review_session_screen_test.dart`.
Tests: 158 green.

**Owner:** Abdelaziz Addali. **Read closely:** `grade()` in `review_session_view_model.dart` (the order:
save, remember the outcome, then move on) and `dueQueue` in `review_queue.dart` (the shared ordering).

### 8. Aujourd'hui — done (`feat/today`)

**What and why.** The home tab answers "what should I review, and why?". Greeting and date, a hero plate
card with the number of due concepts, a row of their planets and « Commencer la révision (≈ 2 min) », the
stats strip (« RÉVISÉS 7J · 19 », « SÉRIE · 7 J »), then each due concept in priority order with its status
chip, courses and honest reason. When nothing is due: a calm planet, the next due date and two ways to go
on. The order comes from the same `dueQueue` as the session, so the list and the session always agree.

**Files.** `lib/features/today/domain/review_stats.dart`, `lib/features/today/presentation/{today_screen,today_view_model}.dart`,
`test/features/today/{review_stats_test,today_screen_test}.dart`. Tests: 170 green.

**Owner:** Abdelaziz Addali. **Read closely:** `dueItems` in `today_view_model.dart` (priority → status →
reason for each concept) and `streakDays` in `review_stats.dart`.

### 9. Onboarding + Réglages — done (`feat/onboarding-settings`)

**What and why.** First launch shows two pages: the idea (a clay planet orbiting a star, still when motion is
reduced) and the start — create your first course, or « Explorer un cours démo ». No account. Réglages:
« Réduire les animations » (saved in `app_settings` and applied immediately through `MediaQuery`, on top of
the phone's own setting), « Réinitialiser les données de démo » (confirm, delete all, reseed), version and an
« À propos » dialog with the team and the font licences. `DataControlRepository` (export all / delete all)
is created here for the reset and reused by feature 11.

**Files.** `lib/features/onboarding/presentation/{onboarding_screen,onboarding_view_model}.dart`,
`lib/features/settings/presentation/settings_screen.dart`, `lib/features/settings/domain/data_control_repository.dart`,
`lib/features/settings/data/drift_data_control_repository.dart`, `lib/core/app_info.dart`, `lib/providers.dart`,
`test/features/onboarding/onboarding_screen_test.dart`, `test/features/settings/settings_screen_test.dart`,
`test/core/router/app_router_test.dart`. Tests: 177 green.

**Owner:** Rana Touati. **Read closely:** `_run` in `onboarding_view_model.dart` (busy / error / done, and why
the onboarding flag is set only after the course or demo exists) and `_ReduceMotion` in `lib/app.dart`.

### 10. Capture — done (`feat/capture`)

**What and why.** The centre « + » now works. « Écrire un concept » opens the concept form. « Photo du
tableau » / « Depuis la galerie » pick an image (camera app only when asked), keep a copy in the app's private
folder, and open the OCR screen: ML Kit (Latin, on-device, offline) reads the lines, the student taps the
ones that are concepts, corrects misread ones with the pencil, picks a course, and « Créer N concepts ». The
photo becomes one `photo` source and each line an evidence link; existing concepts are linked, not
duplicated. Clear messages when no text is found or the reading fails.

**Files.** `lib/features/capture/domain/{text_recognition,capture_importer}.dart`,
`lib/features/capture/data/{mlkit_text_recognition_service,app_photo_store}.dart`,
`lib/features/capture/presentation/{capture_flow,ocr_screen,ocr_view_model}.dart`, `lib/core/router/app_router.dart`,
`lib/providers.dart`, `test/features/capture/{capture_domain_test,ocr_screen_test}.dart`. Tests: 187 green.
OCR itself only runs on a phone: checked in the Phase D manual checklist.

**Owner:** Mohamed Amine El Ghezal. **Read closely:** `importLines` in `capture_importer.dart` (source,
then concept-or-link, then evidence, for each line) and `startCapture` in `capture_flow.dart`.

### 11. Data control — done (`feat/data-control`)

**What and why.** Réglages → « Exporter mes données (JSON) » builds one readable JSON file (header: app,
version, schema version, date; then every table) and opens the Android share sheet. « Supprimer toutes mes
données » (destructive confirmation, suggests exporting first) deletes every row and every kept photo, then
the router shows the onboarding again. Both rely on `DataControlRepository` (created for feature 9) and two
small interfaces (`DataExporter`, `PhotoStore`) so tests use fakes instead of the share sheet and the disk.
The temporary `ComingSoon` placeholder is gone: every screen is real.

**Files.** `lib/features/settings/domain/data_export.dart`, `lib/features/settings/data/share_plus_data_exporter.dart`,
`lib/features/settings/presentation/settings_screen.dart`, `lib/providers.dart`, `test/features/settings/data_control_test.dart`.
Tests: 193 green.

**Owner:** Rana Touati. **Read closely:** `_deleteAll` in `settings_screen.dart` (database, photos, then the
onboarding flag, and how the router reacts) and `deleteAll` in `drift_data_control_repository.dart` (why
children are deleted first).

## Phase D — quality (plan)

- [x] `integration_test`: the whole loop (create a course → add a concept → its planet in the Sky → review →
      Today) on a real device build (Windows desktop and/or the Android emulator), in-memory database
- [x] Accessibility tests with Flutter's guidelines on every main screen: Android tap targets (48 dp),
      labelled tap targets, text contrast
- [x] Performance: the Sky with 40 concepts (widget test already draws 40); frame timings while panning in the
      integration test; profile-mode check on the phone (manual checklist)
- [x] Cleanup: no `print`, no dead code (e.g. the snippet's in-memory `ReviewLog` is now unused), analyzer clean
- [x] Clean `flutter build apk --debug` with every plugin
- [ ] **STOP**: manual test checklist for a real phone (whole loop in airplane mode, camera flow) —
      `docs/manual-test-checklist.md`, waiting for Ayoub's results

### Phase D — results so far (2 Dec 2026)

- `flutter test`: 214 tests green; `flutter analyze`: no issues.
- `flutter test integration_test -d emulator-5554` (Android emulator, API 37): **2 / 2 green** — the full loop
  (onboarding → course → concept via « + » → planet in the Sky → review → Today, DB checked at the end) and the
  40-concept sky (pan, pinch zoom, all 40 planets present).
- Frame timings of that run: median 32.7 ms, p90 52.5 ms. This is a **debug** build on an **x86 emulator**
  with software rendering, so it says nothing about the phone; the real check is step E2 of the manual
  checklist in profile mode. Each planet is its own `RepaintBoundary`, so panning recomposites cached layers.
- Accessibility: tap targets and labels pass Flutter's guidelines on all 11 screen states; contrast passes
  WCAG AA for every token pair. Fixed: Sky chips 40 → 48 dp, nav labels 9 → 10 px, sky tap detector hidden
  from TalkBack.
- Clean debug APK with every native plugin (Drift/SQLite, ML Kit, image_picker, share_plus, path_provider).

**Owner:** Rana Touati (accessibility, design QA) and Ayoub (integration). **Read closely:**
`test/accessibility_test.dart` (what the guidelines check, and why contrast is tested from the tokens) and
`integration_test/full_loop_test.dart`.

## Phase D2 — match the mockups in `desired_screenshots/` (plan)

Requested by Ayoub on 2 Dec 2026 (while the Phase D phone checklist is pending). The 15 images, since removed from the repo, are the
« Objectif 4 · Design et navigation » deck; slide 4's « A + C · retenue » direction is the target.

**Ayoub's decisions (2 Dec):**
- Match the mockups' look, layouts and navigation; extra features approved: daily reminders, home-screen
  widget, Mode Ciel (compass), PDF import. Packages approved: `flutter_local_notifications`, `timezone`,
  `home_widget`, `sensors_plus`, `file_picker`, `pdfrx`.
- **Honest words, no memory percentages**: the mockup planet looks (shiny / cracking / dry) carry the honest
  states « Stable », « Fragile », « À revoir », « Nouveau », « À jour »; no « Mémoire 29 % », no forgetting
  curve in %, « Les plus oubliées » becomes « À revoir en priorité ».
- Tab bar: **Galaxie · Liste · [+] · Bibliothèque · Réglages** (« Lacunes » / Wikipedia stays out: TODO(post-mvp)).
- **4 grades** in the mockup pill style: Oublié · Hésitant · Bien · Facile (scheduler unchanged).
- **Planet = concept** (data model unchanged).
- Not possible without the `camera` package (not approved): the custom camera screen (flash, « Tableau
  détecté »); the phone's own camera app is used.

**Design system (from slide 5):** Bleu nuit #0B3E8E, Soleil #FFD46B, Ciel #73B8EE, Rose oubli #F7B6D2,
Glace #9CE0FF, Galaxie #05060F; Instrument Serif (titles, concept names, italic accents) + Nunito (text,
buttons); rounded corners, thick buttons with a drop shadow; two themes « Plan » (blue, default) and
« Galaxie » (dark), switched in Réglages.

- [x] `feat/mockup-theme`: fonts, palette, Plan / Galaxie themes (`ConstellatePalette` ThemeExtension +
      setting), backgrounds, buttons (Soleil / light / outline), pills, cards, glossy planets with state looks,
      sun star, tab bar; update `docs/design-brief.md` + the project guide
- [x] `feat/mockup-screens` (landed on `feat/mockup-theme`, see below): Galaxie home (all courses on one map, search, « À revoir en priorité »,
      « Aujourd'hui », long press = quick review), Liste · Aujourd'hui (hero + filters + rows), Cours · étoile,
      Planète, Révision (progress segments, 2:00 timer, flip card, pills, « Retour en orbite » per card),
      Onboarding (3 slides + « Passer ») + « Ton premier cours » (« Allumer l'étoile »), Capture (« Nouvelle
      planète » sheet, « Lecture en cours… », « Vérifie avant de modeler », « Une planète de plus »),
      Bibliothèque and Réglages restyled
- [x] `feat/reminders`: daily reminder (time chips, weekday chips), notification permission only when switched on
- [x] `feat/sky-mode`: Mode Ciel with the compass (`sensors_plus`)
- [x] `feat/home-widget`: Android widget « À revoir en priorité » → opens the review
- [x] `feat/pdf-import`: « Importer · Image ou PDF », PDF pages rendered on the phone, then OCR
- [x] Render every screen to PNG in tests and compare side by side with the mockups; fix differences
- [x] Rewrite `docs/manual-test-checklist.md` sections A–G for the new screens (Galaxie, Liste, Planète…) before the phone test

### D2.1 Theme + screens — done (`feat/mockup-theme`, 2 Dec 2026)

One branch instead of two: renaming the UI kit (BlueprintScaffold → AppScaffold, PlateCard → SurfaceCard,
`git mv` so history follows) touched every screen at once, so theme and screens could not be split cleanly.

**What was built, and why**
- **Design system** (`core/theme/`): the slide-5 palette in `tokens.dart`; `palette.dart` holds the two themes
  « Plan » and « Galaxie » as a `ThemeExtension` (`context.palette`), switched in Réglages and saved in
  `AppSettings.appearance`. Fonts are now Instrument Serif + Nunito, bundled (OFL licences registered).
- **UI kit** (`core/ui/`): `AppBackground` (grid or stars), `AppScaffold`, `ClayButton` (Soleil / light / outline /
  ghost, circle), `SurfaceCard`, pastel `StatusChip`, glossy `ClayPlanet` whose finish shows the state
  (dry = À revoir, cracks = Fragile, outline = Stable, sparkle = Nouveau), `CourseStar` (the sun).
- **Navigation**: floating tab bar Galaxie · Liste · [+] · Bibliothèque · Réglages; new routes `/galaxie`,
  `/liste`, `/course/:id`, `/review?courseId=`.
- **Screens**: Galaxie (all courses on one map, `layoutGalaxy`), Cours · étoile, Liste · Aujourd'hui (hero + filters),
  Planète (with the honest « Historique » timeline), Révision (timer, flip card, 4 pills, « Retour en orbite » after
  each card), Onboarding (3 slides + « Ton premier cours »), Capture (« Nouvelle planète » sheet, « Lecture en
  cours… », « Vérifie avant de modeler », « Une planète de plus »), Bibliothèque and Réglages restyled.
- **Bugs found while matching the mockups, and fixed**:
  - the galaxy painter never repainted once fonts loaded (`repaint: PaintingBinding.instance.systemFonts`);
  - the floating tab bar covered the bottom of every sheet, e.g. « Enregistrer » in the concept form
    (all sheets now open on the root navigator);
  - planets on the map had 40 dp screen-reader targets (now ≥ 48 dp, like the finger hit test);
  - the history timeline showed grades by colour only (each dot now has its letter O/H/B/F, and the screen reader
    hears « Bien, le 28 novembre · … »);
  - « 1 planètes » in the star's label.
- **Tests**: every screen test rewritten for the new texts and flow; `test/flutter_test_config.dart` loads the
  bundled fonts before any test (otherwise they arrived mid-frame in the first test of each file and Flutter's
  debug text checks failed); contrast test covers both themes. `flutter analyze` clean, 241 tests green.

**Files**: `lib/core/theme/*`, `lib/core/ui/*`, `lib/core/router/*`, `lib/app.dart`, every
`lib/features/*/presentation/` screen, `lib/features/sky/domain/galaxy_layout.dart`,
`lib/features/concept_detail/presentation/review_timeline.dart`, `assets/fonts/`, `docs/design-brief.md`,
the project guide, the matching tests.

**Owner:** Rana Touati (design system, UI kit, accessibility), with Ayoub (navigation). **Read closely:**
`lib/core/theme/palette.dart`: how one `ThemeExtension` gives every widget the colours of the current theme,
and why switching theme rebuilds the whole app (`ListenableBuilder` in `app.dart`).

### D2.2 Mode Ciel — done (`feat/sky-mode`, 2 Dec 2026)

**What was built, and why**
- **Compass math, pure Dart** (`sky/domain/compass.dart`): the phone's heading from gravity (accelerometer) and the
  magnetic field (magnetometer), built the same way as Android's `getRotationMatrix` (East = magnetic × gravity,
  North = gravity × East). Upright, it follows the back camera; flat, the top of the phone. Also: the short-way
  angle difference, the French name of the 8 directions, smoothing across north (359° → 1°), and a fixed bearing
  for each course (spread evenly from 30°), so a course is always at the same place in the sky.
- **`HeadingSource`** interface (domain) + `SensorHeadingSource` (`sensors_plus`, data). Tests use fakes;
  `pumpApp` gives a « no compass » fake by default.
- **`SkyModeController`**: heading = compass + what the finger turned. No reading after 2 s (emulator, phone
  without magnetometer) → « Pas de boussole sur ce téléphone : fais glisser le ciel avec le doigt. »
- **Mode Ciel screen** (`/mode-ciel`, always in the dark Galaxie look): each course is a constellation (yellow sun,
  planets as small stars, pink when due), an arrow « X par ici » toward the course of the most urgent concept
  (`GalaxyViewModel.mostUrgent`), « Viser le plus prioritaire » turns the view to it, then « Réviser X ».
- **Fixes on the way**: the compass buttons on Galaxie and Liste pushed `/mode-ciel` before it existed; courses
  created at the same instant (the demo) had no stable order (now `createdAt`, then name), so their place in the
  sky could swap.
- **Tests**: 13 unit tests (worked examples: upright facing north / east, flat facing west, tilted, free fall),
  6 screen tests, Mode Ciel in the accessibility checks. 261 tests green; full loop green on the emulator.

**Files**: `lib/features/sky/domain/{compass,heading_source}.dart`, `lib/features/sky/data/sensor_heading_source.dart`,
`lib/features/sky/presentation/{sky_mode_controller,sky_mode_screen}.dart`, `galaxy_view_model.dart`,
`lib/core/router/app_router.dart`, `lib/providers.dart`, `drift_course_repository.dart`, tests, `pubspec.yaml`.

**Owner:** Ayoub (sky / galaxy, as for « Ciel »). **Read closely:** `headingFromSensors` in `compass.dart` with its tests:
why two sensors are needed (the magnetometer alone doesn't know which way is down), and which phone axis is
followed when the phone is upright or flat.

### D2.3 Rappels — done (`feat/reminders`, 2 Dec 2026)

**What was built, and why**
- **Réglages → Rappels** (mockup slide 10): « Rappel quotidien » switch, 4 times (07:30 · 12:30 · 18:00 · 21:00),
  days L M M J V S D. Saved in `AppSettings.reminder` (`ReminderSettings`, text « on|18:00|1,2,3,4,5 »).
  The notification permission is asked **only** when the switch is turned on; refused → it stays off, with a message.
- **Honest plan, pure Dart** (`reminders/domain/reminder_plan.dart`): the reminders of the next 14 days, each at an
  exact local time. A day when nothing will be due gets **no** reminder; each one names the concept that will be the
  most urgent then (« Table de routage : 2 min ? »). The line under the switch previews the next one.
- **Why concrete instants, not a repeating alarm:** a repeating alarm at « 18:00 every day » needs the phone's time
  zone *name*, which needs `flutter_timezone` (not approved). Planned instants (local → UTC) need no name, the OS
  handles daylight saving, and they can carry the right concept each day.
- **`ReminderScheduler`** (pure Dart, started in `main.dart`): re-plans when the reviews or the settings change, tells
  Android only when the plan really changed, one update at a time, and never lets a plugin error break the app.
- **`LocalReminderNotifier`** (`flutter_local_notifications` + `timezone`): inexact alarms (no special permission;
  Android may delay a few minutes), Android receivers so reminders survive a reboot. A tapped reminder opens the
  review: `ConstellateApp.routeRequests` (also used by the home widget next).
- **Android build:** core library desugaring, `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED`, `compileSdk = 37` and
  AGP 9.1.1 (the plugin and androidx.core 1.19 require them; targetSdk / minSdk unchanged).
- **Tests:** 12 unit tests (plan, settings text, scheduler), 4 Réglages screen tests, a route-request test, and an
  integration test that plans real reminders on the emulator and reads them back from Android. 278 tests green,
  3/3 integration tests on the emulator.

**Files**: `lib/core/settings/{reminder_settings,app_settings}.dart`, `lib/features/reminders/**`,
`lib/features/settings/presentation/{reminders_card,settings_screen}.dart`, `lib/main.dart`, `lib/app.dart`,
`lib/providers.dart`, `android/app/build.gradle.kts`, `android/settings.gradle.kts`, `AndroidManifest.xml`, tests,
`integration_test/reminders_test.dart`, `docs/manual-test-checklist.md` (section I).

**Owner:** Rana Touati (Réglages). **Read closely:** `planReminders` in `reminder_plan.dart`: why it uses
`DateTime(y, m, d + day, h, min)` and not `+ Duration(days: day)` (daylight saving), and why a day can have no reminder.

### D2.4 Home-screen widget — done (`feat/home-widget`, 2 Dec 2026)

**What was built, and why**
- **« À revoir en priorité »** (mockup slide 10, « Widgets »): a 4 × 2 resizable Android widget: sun, the most urgent
  concept (serif italic), its course, « N planètes à revoir · environ X min », a yellow « Réviser · X min » button.
  A tap opens the review (`constellate://review` → `ConstellateApp.routeRequests`, as for reminders).
- **Pure Dart** (`home_widget/domain/widget_snapshot.dart`): `widgetSnapshot` picks the first concept of the same
  queue as the review session (so the widget and the session never disagree); `HomeWidgetSync` republishes only
  when the texts change. Honest limit: the widget shows the state of the last time the app ran (Android cannot run
  the scheduler without the app); the « Rien à revoir » case says so plainly.
- **Native side**: `PriorityWidgetProvider.kt` (a `HomeWidgetProvider` drawing `RemoteViews`), `priority_widget.xml`
  layout, drawables in the mockup colours, `priority_widget_info.xml`, `strings.xml`, the receiver in the manifest.
- **Tests**: 4 unit tests (snapshot texts, sync), an integration test that publishes through the real plugin on the
  emulator and asks Android to redraw the provider. 282 tests green, 4/4 integration tests.

**Files**: `lib/features/home_widget/**`, `lib/main.dart`, `android/app/src/main/kotlin/tn/supcom/constellate/
PriorityWidgetProvider.kt`, `android/app/src/main/res/{layout,xml,drawable,values}/…`, `AndroidManifest.xml`, tests,
`integration_test/home_widget_test.dart`, `docs/manual-test-checklist.md` (section J).

**Owner:** Abdelaziz Addali (as for « Aujourd'hui »: the widget is Today on the home screen). **Read closely:**
`PriorityWidgetProvider.kt`: Android widgets cannot run Flutter; they draw simple Android views from texts the app
saved, and the tap is a `PendingIntent` that opens `MainActivity` with a link.

### D2.5 Importer un PDF — done (`feat/pdf-import`, 2 Dec 2026)

**What was built, and why**
- « + » → **Importer · Image ou PDF** now opens the phone's file picker (`file_picker`, no permission needed).
  An image goes through the photo flow. A PDF is kept in the app (it is the concepts' source, `SourceType.pdf`),
  its **first 5 pages** are rendered as PNG on the phone (`pdfrx`, PDFium), then read by the same ML Kit OCR.
- Honest about limits: « Seules les 5 premières pages sur 12 ont été lues. »; a protected or damaged PDF gives a
  clear message; the Planète page shows a PDF icon for such a source (not a « broken image »).
- `PdfPageRenderer` interface (domain) + `PdfrxPageRenderer` (data), registered in `providers.dart`.
- **Tests:** unit + screen tests (page note, one concept per page, PDF kept as the source); an integration test
  that writes a 3-page PDF on the emulator, renders 2 pages with PDFium and reads « OSPF » / « RIP » with ML Kit.
  285 tests green, 5/5 integration tests.

**Files**: `lib/features/capture/domain/pdf_pages.dart`, `lib/features/capture/data/pdfrx_page_renderer.dart`,
`capture_flow.dart`, `ocr_screen.dart`, `concept_detail_screen.dart`, `lib/providers.dart`, tests,
`integration_test/pdf_import_test.dart`, `docs/manual-test-checklist.md` (section K).

**Owner:** Mohamed Amine El Ghezal (as for Capture). **Read closely:** `PdfrxPageRenderer.renderPages`: why the
page is rendered on a white background, why only the first pages, and where the temporary PNGs go.

### D2.6 Final comparison with the mockups — done (`fix/mockup-details`, 2 Dec 2026)

**What was done, and why**
- Every screen was rendered in both themes (Plan, Galaxie) from a throw-away widget test and put side by side
  with slides 4–11 of `desired_screenshots/`. Five differences were fixed:
  - **Révision:** the concept name in « Que sais-tu de … ? » was white on the white card (unreadable). It is now
    navy, like the rest of the question. A test checks the colour.
  - **Révision:** the card no longer fills the whole screen; as in slide 8, some sky stays between the card and
    the buttons (the answer side scrolls if the definition is long).
  - **« + » sheet:** the round « × » (« Fermer ») of slide 9 was missing. A test closes the sheet with it.
  - **Galaxie:** the name of a course's spotlight planet was drawn under the planet even when the planet sat
    above its star, so it covered the sun and the course name. It now goes on the side away from the star.
  - **Bibliothèque:** a small caption above the title, like the other screens, and « 8 concepts » in lowercase
    instead of the old « 8 CONCEPTS » monospace style.
- Kept on purpose (honest wording, out of scope): no memory percentages, « À revoir en priorité » instead of
  « Les plus oubliées », Bibliothèque instead of Lacunes, the reason line under each concept in the Liste.

**Files**: `review_session_screen.dart`, `capture_sheet.dart`, `galaxy_painter.dart`, `library_screen.dart`, and
their tests.

**Owner:** Rana Touati (design system). **Read closely:** `GalaxyPainter._paintNames`: how the label side is
chosen from the planet's position relative to its star.

## D3. After the first phone test (4 Dec 2026, Samsung Galaxy A26)

Ayoub's remarks: buttons hidden behind the phone's navigation bar; the OCR
proposes everything (titles, dates…); an idea: sort documents automatically and file them in the right
galaxy; Wikipédia was missing. Each became one branch.

### D3.1 Buttons above the navigation bar — done (`fix/system-nav-bar`)
- On phones with the ◁ ○ □ bar, « Nouveau … » (Bibliothèque) hid under the floating tab bar and the
  review buttons under the system bar. Bottom spacing now comes from `MediaQuery.paddingOf(context)`
  (inside a tab: exactly what the tab bar covers) instead of fixed numbers; `AppScaffold` lifts any FAB.
- Files: `app_scaffold.dart`, `library_screen.dart`, `review_session_screen.dart`, `settings_screen.dart`,
  `today_screen.dart`, `galaxy_screen.dart`; test `test/core/router/system_nav_bar_test.dart` (fakes a 48 dp bar).
- Owner: Rana Touati. **Read closely:** why `paddingOf` is 124 dp inside a tab on such a phone (68 bar +
  8 margin + 48 system bar), because the shell's `Scaffold(extendBody: true)` adds the tab bar to it.

### D3.2 Smarter OCR — done (`feat/smarter-ocr`)
- `concept_spotter.dart` (pure Dart, rules, unit-tested) leaves out titles, dates, times, page numbers,
  links, school / teacher lines, headers and footers repeated on several pages, questions, long sentences.
  « Terme : définition » and « Le X est … » keep the definition (even on two lines). Chapter titles and
  lowercase lines are « Peut-être aussi », not pre-selected.
- `course_suggestion.dart`: 2 points per course-name word found, 1 per known concept found; a tie means no
  guess. The OCR screen pre-selects that course and says why.
- Owner: Mohamed Amine El Ghezal. **Read closely:** `spotLine`, the order of the rules (noise → heading →
  « term : definition » → « X est … » → short name).

### D3.3 « Import intelligent » — done (`feat/smart-import`)
- « Importer » accepts several files. `document_sorter.dart` says « course material » (concepts found, enough
  text, or a known course) or « personal » (little text, chat words). The batch screen shows each verdict
  and course; personal photos start switched off and are **never copied** into the app; the picker's
  temporary copies are cleared afterwards.
- Not done on purpose: scanning the whole gallery by itself (needs a new package and access to every photo).
- Owner: Mohamed Amine El Ghezal. **Read closely:** `BatchImportViewModel.create`: only included files are
  copied (`PhotoStore.keep`), after the student's check.

### D3.4 Wikipédia — done (`feat/wikipedia`)
- `features/wikipedia/`: `Encyclopedia` interface (domain), `WikipediaClient` (data, `dart:io`, no new
  package): French then English, summary + « morelike » neighbours. Parsing is separate and tested on real
  answers. Busy (HTTP 429/503) → one retry after 1 s, then an honest « très sollicité » message.
- Planète page: card « Wikipédia », only on tap; « Utiliser comme définition » (asks before replacing);
  « Notions voisines » = the mockup's « Lacunes »: + adds to the concept's course, × hides.
- INTERNET permission added to the main manifest (the release APK had none). Project guide scope updated.
- Owner: Abdelaziz Addali. **Read closely:** `WikipediaClient._getJson`: which errors become « offline »,
  which become « busy », and why only the term is sent (User-Agent names the app, nothing personal).

## Phase E — release & security (plan, 8 Dec 2026, `feat/release-security`)

MobSF scanned the release APK on 6 Dec 2026 (`app-arm64-v8a-release.apk`: score 51/100, grade B, 2 high,
12 medium). The Objectif 6 deck presented a correction plan; this phase puts it in the code.

**Baseline before any change** (`main` at `cbf1a55`): `flutter analyze` → no issues; `flutter test` → 325 tests,
all green.

Plan, in order: 1. release signing with our own key · 2. minSdk 29 · 3. no backups (incl. device transfer) ·
4. widget receiver not exported · 5. logs, temporary files, SQL / storage / network checks · 6. native library
upgrades (no major jump) · 7. obfuscated split-per-ABI release build (needs Ayoub's keystore) · 8. `docs/security.md`.

### Phase E — done in code (8 Dec 2026, `feat/release-security`)

What and why: the MobSF correction plan from the Objectif 6 deck, now in the code. Every finding, its verdict
and the changed file are in **`docs/security.md`** (the document for the soutenance).
- **Signing** (high): release builds use our own key from `android/key.properties` (git-ignored; template
  `android/key.properties.example`). Without it, a release build stops at `preReleaseBuild` with « android/key.properties
  missing — see docs/security.md »; never the debug key. Debug, profile, `flutter test`, integration tests: no key needed.
- **minSdk 29** (high): Android 7–9 get no security patches.
- **No backups**: `allowBackup="false"` + `data_extraction_rules.xml` (cloud backup and device transfer exclude everything).
- **Widget receiver** not exported. Checked on the emulator: in the picker, shows the data, `home_widget_test` passes.
  Found on the way: a widget tap showed go_router's « Page Not Found » (warm and cold start), because Flutter ≥ 3.27
  pushes the intent's `constellate://review` to the router. `flutter_deeplinking_enabled = false` fixed it (and stops other
  apps from opening any route through the exported `MainActivity`).
- **Data hygiene**: the one log is debug-only; JSON exports and a PDF's rendered pages no longer stay in the cache (on
  every path, plus a sweep at start); the picker's copy is cleared after a single import too; `usesCleartextTraffic="false"`.
  Checked, nothing to change: SQL is constant or Drift-bound, storage is app-private, no clipboard, Wikipédia is `https`.
- **Native libraries**: `sqlite3` 3.5.2 → 3.9.3 (SQLite 3.54.0). `pdfrx` can't move (3.0.1+ needs Dart 3.14).
- **R8 rules** (`proguard-rules.pro`): ML Kit `-dontwarn` lines + Gson `TypeToken` for scheduled reminders.
- Results: `flutter analyze` no issues; 334 tests green (325 + 9 new: temp-folder cleanup, OCR / batch page deletion);
  all 5 integration tests green on the emulator (`Medium_Phone_API_37.0`).
- Step 7 (the signed release build) needed Ayoub's keystore: done on `fix/release-build`, see the next entry.
- Files: `android/app/build.gradle.kts`, `android/app/proguard-rules.pro`, `android/key.properties.example`,
  `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/data_extraction_rules.xml`,
  `lib/main.dart`, `lib/features/reminders/data/local_reminder_notifier.dart`,
  `lib/features/settings/data/share_plus_data_exporter.dart`, `lib/features/capture/{domain/pdf_pages.dart,
  data/pdfrx_page_renderer.dart, presentation/ocr_view_model.dart, presentation/ocr_screen.dart,
  presentation/batch_import_view_model.dart, presentation/capture_flow.dart}`, `pubspec.lock`; tests
  `test/features/capture/pdf_pages_cleanup_test.dart`, `test/features/settings/export_cleanup_test.dart`, and new cases
  in `ocr_screen_test.dart` / `batch_import_screen_test.dart`; docs `security.md`, this file, `manual-test-checklist.md` (O),
  the project guide (Commands).
- Owner: Ayoub Boudhrioua. **Read closely:** the `signingConfigs` block in `build.gradle.kts` and the
  `tasks.configureEach` hook under it: why the release config is only filled when `key.properties` exists, and why the
  check sits on `preReleaseBuild` (AGP's own check only failed after R8, with a less clear message).

### Phase E, step 7 — signed release build checked (8 Dec 2026, `fix/release-build`)

What and why: the last step of the MobSF plan, once Ayoub had made the keystore (outside the repo) and
`android/key.properties` (git-ignored; nobody else saw the passwords).
- `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols`: 3 APKs, no new R8 rule
  needed. `apksigner verify --print-certs`: our key (RSA 2048, v2 scheme), **not** `CN=Android Debug`. The subject is
  `CN=Unknown…` (keytool's name questions left empty): valid, but recreate the keystore before distributing if we want
  our name in it. `aapt2`: minSdk 29, targetSdk 36.
- Smoke test on the emulator (x86_64 APK, checklist §O): onboarding → demo → Liste (7 à revoir) → one card « Bien »
  (Boîte 1 → 2) → widget in the picker, placed, up to date → widget tap opens the review → Wikipédia summary with
  « Source : Wikipédia (…), CC BY-SA ». A second release APK updated the first in place (data and widget kept).
- **Bug found and fixed:** a widget tap opened the Galaxie when Android had killed the process but kept the task
  (`am start` result `START_TASK_TO_FRONT`): the activity is recreated with its old intent and the tap goes to
  `onNewIntent`, before Dart listens. `MainActivity.onNewIntent` now calls `setIntent(intent)`. Checked twice cold, once warm.
- Noticed, not changed (outside this task): Wikipédia for « RIP » gives the English « Rest in peace » (the French title
  search lands on a disambiguation page, then the English one matches the acronym), and its summary starts with « ), »;
  the release app's label is lowercase « constellate » and the icon is still Flutter's.
- Tip: after an integration-test run, a release build can fail on `GeneratedPluginRegistrant` (`integration_test`):
  `flutter clean` + `flutter pub get` (`docs/security.md` §2).
- Results: `flutter analyze` no issues; 334 tests green; all 5 integration tests green on the emulator.
- Files: `android/app/src/main/kotlin/tn/supcom/constellate/MainActivity.kt`; docs `security.md` (§2 « Checked on 8 Dec »),
  this file, `manual-test-checklist.md` (O6).
- Owner: Ayoub Boudhrioua. **Read closely:** `MainActivity.onNewIntent`: why Android hands the tap there and not to
  `getIntent()`, and why `setIntent` must come before `super.onNewIntent`.

## Phase G — « Photos de cours automatiques » (plan, 8 Dec 2026, `feat/gallery-watch`)

Ayoub asks for what D3.3 left out on purpose, and approves its one new package (`photo_manager`): Constellate
notices new photos in the gallery, decides by rules whether each one is course material, files it in the right
course, and stays away from personal photos. Off by default; the permission is asked only when switched on.

Baseline before the branch: `flutter analyze` no issues, 334 tests green, 5/5 integration tests on the emulator.

Plan, in order (one commit each):
1. `photo_manager` + manifest (images only: `READ_MEDIA_IMAGES`, `READ_MEDIA_VISUAL_USER_SELECTED`; the plugin
   already declares `READ_EXTERNAL_STORAGE` up to API 32).
2. Pure rules (`gallery_watch/domain/`): albums list, pre-filter (no pixel read), auto-import policy on top of the
   unchanged `sortDocument`, undo plan, settings value (`core/settings/gallery_watch_settings.dart`).
3. Drift: `gallery_items` table, `schemaVersion` 1 → 2, `make-migrations` and its generated test.
4. `ImportReport` gains the source id and the created / linked concept ids (old fields kept); repository; the
   scan service (one scan at a time, 15 photos at most, cancel between photos, idempotent).
5. `photo_manager` source (data): permission, oldest-first queries, file in place, thumbnails, change notify.
6. Screens: Réglages card, banner (Galaxie, Liste) and lifecycle hooks in the shell, inbox `/capture/gallery`.
7. Integration test on the emulator (a PNG drawn with `dart:ui`, saved to the gallery, scanned).
8. Docs (project guide scope + packages, this file, checklist P, `security.md`).

Where it lives, and why: the screens of Galaxie, Liste and Réglages may not import another feature's
`presentation/`, so the watcher is a pure-Dart service in `gallery_watch/domain/` (streams, no Flutter), the
Réglages card sits in `settings/presentation/`, and the banner + lifecycle hooks enter through the shell
(`core/router/`, the one place allowed to put features together).

### Phase G — done (8 Dec 2026, `feat/gallery-watch`)

What, in plain words: when « Photos de cours automatiques » is on, Constellate looks at the new photos of the
gallery each time it is opened (and 2 s after a new photo while it is open). Each photo goes through three
steps: a pre-filter that reads no pixel (album, size, date), ML Kit on the phone, then rules that decide
« add it », « ask », or « ignore ». A course photo becomes planets in the course its words point to; a banner
on Galaxie and Liste says so, and « Retirer » undoes it. A personal photo is never copied, its text never kept.

Thresholds chosen (each one is a named constant, with its reason in a comment):

| rule | value | file |
| --- | --- | --- |
| short side of the photo | ≥ 600 px (unknown size: read anyway) | `gallery_prefilter.dart` |
| photos per scan | 15 at most, oldest first | `gallery_scanner.dart` |
| « Analyser aussi les 7 derniers jours » | 7 days | `gallery_scanner.dart` |
| wait after a gallery change | 2 s | `gallery_watch_host.dart` |
| « almost no text » | < 25 letters (same as Import intelligent) | `document_sorter.dart` |
| course « clearly » recognized | score ≥ 2 (a word of its name, or 2 of its concepts) | `auto_import_policy.dart` |
| notions to add without asking | 2 (photo), 3 (screenshot) | `auto_import_policy.dart` |
| chat words that make a screenshot a conversation | 2 | `auto_import_policy.dart` |

Decisions:
- Albums read by default: Appareil photo and Captures d'écran. Off by default: WhatsApp, Telegram, Messenger,
  Instagram, Snapchat, Facebook, TikTok, X, Téléchargements, and « Autres albums » (any album not named).
- The switch-on date is the start (`watchFrom`): no silent back-scan. With Android 14 « photos choisies », the
  chosen photos are read whatever their date (the student picked them on purpose).
- « À vérifier » keeps the text read and the notions found (`pendingJson`) until the student decides; « Mettre
  de côté » clears them. Ignored photos keep only id, verdict and a fixed reason.
- « Retirer » deletes the planets the photo created, unless already reviewed or also from another source;
  it unlinks the ones it only linked. It does not undo a definition the photo filled into an existing concept.
- « Oublier les photos ignorées » also restarts the watch from now (otherwise they would be read again).
  « Tout supprimer » turns the feature off; « Réinitialiser les données de démo » restarts it from now.
- The JSON export leaves `gallery_items` out (bookkeeping; gallery ids mean nothing on another phone).
- Not while the app is closed (needs `workmanager`, not approved): `TODO(post-mvp)` in `gallery_watch_service.dart`;
  the card says « Constellate regarde tes nouvelles photos quand tu l'ouvres. »
- `photo_manager`'s README says video permission is also needed on Android 13+; its native code (3.12.0) asks
  only for images. Android 10 temporary copies (`pm_…`) are cleared after each scan and at app start.
- Folder rules: the watcher is a pure-Dart service (`gallery_watch/domain/`); the Réglages card is in
  `settings/presentation/` (it imports only `gallery_watch/domain/`); the banner and the lifecycle hooks enter
  through the shell (`AppShell.overlay`, set in `core/router/app_router.dart`).
- The Réglages card sits after « Confort », so the existing sections keep their place.

One existing test changed, on purpose: `test/core/database/app_database_test.dart` asserted `schemaVersion == 1`;
the spec asks for « schema current + 1 », so it now asserts 2. No other existing test was touched. Behaviour of
`sortDocument`, `spotConcepts` and `suggestCourse` is unchanged (`countLetters` / `countChatWords` were only
made public).

Results: `flutter analyze` no issues; **438 tests green** (334 before the branch); migration tests 1 → 2
(schema and data integrity) green; **6/6 integration tests** on the emulator (`Medium_Phone_API_37.0`), the new
one drawing a board PNG with `dart:ui`, saving it to `DCIM/Camera`, and checking that the start scan files it
in « Réseaux IP », then that « Retirer » removes the new planet. Not yet on a real phone: checklist §P.

Files: `pubspec.yaml`, `AndroidManifest.xml`; `lib/core/settings/gallery_watch_settings.dart`, `app_settings.dart`;
`lib/core/database/` (`tables.dart`, `app_database.dart`, generated `.g.dart` and `.steps.dart`),
`drift_schemas/`; `lib/features/gallery_watch/` (domain: `gallery_albums`, `gallery_asset`, `gallery_prefilter`,
`auto_import_policy`, `gallery_item`, `undo_plan`, `gallery_source`, `gallery_repository`, `course_vocabulary`,
`gallery_scanner`, `gallery_watch_service`; data: `drift_gallery_repository`, `photo_manager_gallery_source`;
presentation: `gallery_watch_host`, `gallery_inbox_screen`, `gallery_inbox_view_model`);
`lib/features/settings/presentation/gallery_watch_card.dart`, `settings_screen.dart`; `settings/data` + `domain`
(delete all, export); `capture/domain/capture_importer.dart` (`ImportReport` ids), `document_sorter.dart`;
`lib/core/router/` (route, shell overlay); `lib/providers.dart`, `lib/main.dart`; tests under
`test/features/gallery_watch/`, `test/features/settings/`, `test/drift/`, `test/helpers/`,
`integration_test/gallery_watch_test.dart`; docs: the project guide, `security.md` (§5), checklist §P, this file.

Owner: **Mohamed Amine El Ghezal**. **Read closely:** `lib/features/gallery_watch/domain/auto_import_policy.dart`
— the order of the rules (the first that applies wins: a chat screenshot is ignored *before* its course words
are counted, because `sortDocument` calls any text with a course word « course »), and why a screenshot needs
3 notions instead of 2 (chats, memes and posts are screenshots too; a real slide has several notions anyway).

## Phase H — post-MVP round (plan, 9 Dec 2026)

Ayoub's prompt: four features the dossier de conception put after the MVP (P1 « questions avancées », P2 « mode
examen ») or promised without the app having them yet (P0: CSV / Markdown export, « Partager vers »). In this
order: H1 question variants, H2 export formats, H3 share target, H4 exam mode. One branch each, no new package.

Baseline on `main` at `6827d48`: `flutter analyze` no issues, **438 tests green**, **6/6 integration tests** on
the emulator (`Medium_Phone_API_37.0`). Note: the first integration run could not connect to the app
(« Connection closed before full header was received »): the adb server on the PC was stuck with 7 stale port
forwards. `adb kill-server` + `adb start-server` fixed it; nothing in the app.

### H1. Question variants — plan (`feat/question-variants`, owner Abdelaziz Addali)

Goal: the review card asks in four ways instead of one, so a concept is not always met through the same
sentence. Still one review item and one schedule per concept (Decision 11); the grade goes to the same item, the
scheduler never knows the format. No schema change.

- `lib/features/review/domain/card_format.dart` (pure Dart): `CardFormat` (Définition, Texte à trous,
  Comparaison, Relation); which formats apply to a concept; the pick = `past answers % formats that apply`
  (a new concept starts with « Définition », then it rotates; stable for tests); the cloze rule.
- Rules: Texte à trous only if the definition has ≥ 6 words; hidden = the longest words that are not French stop
  words, never ≤ 3 letters, never a word of the concept's own name (the question shows it); 1 word hidden, 2 from
  12 words. Comparaison only with a `contrastsWith` or `similarTo` partner (either direction; « contraste » first,
  then by name). Relation only if another concept is `prerequisiteOf` this one (« De quoi X a-t-il besoin ? »
  needs the concepts *before* X; being a prerequisite of something else does not count). `similarTo` is shown as
  « proche de », never as a prerequisite.
- `ReviewSessionViewModel`: reads the relations (`RelationRepository`, another feature's domain: allowed) and
  each card's past answers (`watchHistory`), builds the card's question once at the start.
- `review_session_screen.dart`: a small format label on the card; question navy on the white card (D2.6);
  the screen reader reads the label and the question.
- Risk: existing session tests read « Que sais-tu de Table de routage ? ». With the rotation rule the demo's
  Table de routage (4 answers, 2 formats) gets « Définition »: no existing test changes.
- Tests: the format table (short definition → no cloze, no relation → no comparison, rotation), the cloze
  rule on the demo definitions, a session screen test per format.

### H1. Question variants — done (`feat/question-variants`, 9 Dec 2026)

What, in plain words: a review card no longer always asks « Que sais-tu de X ? ». Depending on what the app knows
about the concept, it can hide the key words of the definition (« Texte à trous »), ask what tells it apart from
a contrasting or close concept (« Comparaison »), or ask what it needs first (« Relation »). Each answer moves the
concept to the next format, so the student meets the idea from several sides. The grade and the schedule are the
same as before: the scheduler never knows which format was shown.

- `card_format.dart` (pure Dart): `applicableFormats` (fixed order Définition, Texte à trous, Comparaison,
  Relation, kept only when they apply), `questionFor` (`past answers % formats that apply`), `clozeWords` /
  `clozeParts` (the rule below), `comparisonPartners`, `prerequisitesOf`, `deBefore` (« d'OSPF », « de RIP »).
- Cloze rule: ≥ 6 words; hide the longest words that are not stop words (French « mots vides » ≥ 4 letters,
  plus generic verbs of definitions: « indique », « désigne », « permet »…), never ≤ 3 letters, never a word of
  the concept's name; 1 hole, 2 from 12 words; every occurrence of a hidden word is hidden. On the back the
  hidden words come back bold and underlined (not colour alone). TalkBack hears « blanc » for each hole.
- `ReviewRepository.countAnswers` (new, one `COUNT` query): the first version used `watchHistory(...).first`,
  which never completed under the widget tests' fake clock (the session stayed on its spinner).
- Screen: a « Question · [icon] Format » / « Réponse · [icon] Format » pill on the card; navy text on the
  white card; « Définition » cards are drawn exactly as before.
- Decisions: a concept that is only a prerequisite *of* others gets no « Relation » card (the question asks what
  X needs). If several concepts contrast with X, the card uses the first (« contraste » before « proche de »,
  then by name). Wording as the prompt asked: « De quoi X a-t-il besoin ? » (even for a feminine name).
- No existing test changed: with the rotation, the demo's Table de routage (4 answers, 2 formats) and OSPF
  (0 answers) still get « Définition », which the existing session tests read.
- Results: `flutter analyze` no issues; **463 tests green** (25 new: 19 rules, 6 screen); full-loop integration
  test green on the emulator.
- Files: `lib/features/review/domain/card_format.dart`, `review_repository.dart`, `data/drift_review_repository.dart`,
  `presentation/review_session_view_model.dart`, `presentation/review_session_screen.dart`; tests
  `test/features/review/domain/card_format_test.dart`, `test/features/review/card_format_session_test.dart`;
  the project guide (item 15), `docs/design-brief.md` (Révision), checklist §Q.
- Owner: **Abdelaziz Addali**. **Read closely:** `questionFor` and `clozeWords` in `card_format.dart`: why the
  format comes from the number of past answers (deterministic, rotates, a new concept starts with the plain
  card), and each condition of the cloze rule with the demo example « l'______ ou le ______ saut ».

### H2. Export CSV and Markdown — plan (`feat/export-formats`, owner Rana Touati)

Goal: the dossier promised JSON, CSV and Markdown exports; the app only had JSON (the full backup). CSV is for a
spreadsheet (one row per concept), Markdown for a notes app (courses as sections). Both read like the app: words,
not ids. No schema change, no package.

- `settings/domain/study_export.dart` (pure Dart): `buildConceptsCsv`, `buildStudyMarkdown`, `csvField`,
  `markdownText`, `describeSource`, file names. Rows are plain words (`ExportConcept`).
- `settings/presentation/study_export_collector.dart`: reads the repositories and words each concept with the
  app's own labels (status of the Liste, relation phrases of the Fiche). In `presentation/` because those labels
  live in `core/ui/` (`concept_status_style.dart` imports Flutter).
- `TextFileExporter` (new interface) implemented by the same `SharePlusDataExporter`: same temp file, same share
  sheet, same cleanup (now also `constellate-concepts-*.csv` and `constellate-<date>.md`).
- Réglages → Données: two rows next to the JSON one. The prompt says « Exporter » lets the student choose JSON,
  CSV or Markdown: three rows are that choice, and the existing JSON test (it taps « Exporter mes données
  (JSON) » and expects the share at once) stays unchanged — a chooser sheet in front would have broken it.
- Risks: Excel and accents (BOM), Excel and « , » (separator), a definition holding « ; », quotes or line breaks,
  a cell starting like a formula, Markdown characters in the student's text, two courses with the same name.

### H2. Export CSV and Markdown — done (`feat/export-formats`, 9 Dec 2026)

What, in plain words: Réglages → Données now offers « Exporter mes concepts (CSV) » (a table for Excel or
LibreOffice) and « Exporter en fiches (Markdown) » (the courses as text) next to the JSON backup. Both go through
the share sheet like the JSON, and their temporary files are cleaned the same way.

- CSV `constellate-concepts-<date>.csv`: columns nom ; définition ; cours ; statut ; boîte ; prochaine révision ;
  nombre de sources. **« ; » as separator**: French Excel uses « , » as the decimal comma, so it splits CSV files
  on « ; » (with « , » every row lands in one column). **UTF-8 with BOM** (`EF BB BF`), otherwise Excel reads the
  file as Windows-1252 (« MÃ©trique »). RFC 4180: a field holding « ; », « " » or a line break is quoted, quotes
  doubled, CRLF line ends. Dates as `2026-12-03` (unambiguous, sorts well). A concept in two courses: one row,
  courses joined with « , ».
- **Formula cells**: a field starting with `=`, `+`, `-`, `@`, tab or CR gets a leading `'`, so a spreadsheet shows
  it instead of running it (OWASP « CSV injection »). OCR text can come from any photo or shared file.
- Markdown `constellate-<date>.md`: `# Constellate · mes cours`, the export date, then one `## Cours` per course
  (archived: « (archivé) »), its concepts by name as `###`, the definition, « Statut : … (boîte n, prochaine
  révision le …) », « Relations : Nécessite Table de routage ; S'oppose à RIP », « Sources : Photo du 3 déc. ;
  PDF du 4 déc. ; Notes tapées du 2 déc. ». An empty course says so; concepts without a course go to « Sans
  cours ». The student's text is escaped (no accidental heading, list, link or HTML). No path, no id.
- Courses are matched by id, not name (two courses can share a name).
- Not exported, as before: settings and `gallery_items`.
- Results: `flutter analyze` no issues; **482 tests green** (19 new: CSV fields and rows, Markdown layout and
  escaping, the demo collected, the cleanup of the new names, the two Réglages rows). No existing test changed.
  No integration test touches the export (the share sheet is Android's own screen): checklist §R.
- Files: `lib/features/settings/domain/{study_export,data_export}.dart`, `data/share_plus_data_exporter.dart`,
  `presentation/{study_export_collector,settings_screen}.dart`, `lib/providers.dart`;
  `test/features/settings/study_export_test.dart`; the project guide (item 16), `security.md` (row 11, formula cells),
  checklist §R.
- Owner: **Rana Touati**. **Read closely:** `csvField` and `buildConceptsCsv` in `study_export.dart`: why « ; »
  and the BOM (open the file in French Excel with and without them), when a field is quoted, and why a cell
  starting with « = » gets a « ' ».

### H3. « Partager vers Constellate » — plan (`feat/share-target`, owner Mohamed Amine El Ghezal)

Goal: from Files, the Gallery or WhatsApp, « Partager » → Constellate opens the same import as the « + » button:
one file → the OCR screen (a PDF's pages rendered first), several → « Import intelligent ». No package: an Android
intent-filter and a small Kotlin handler, a `MethodChannel` to Dart.

- Android: `SEND` and `SEND_MULTIPLE` intent-filters on `MainActivity` (`image/*`, `application/pdf` only).
  `SharedFilesReceiver.kt`: on `onCreate` / `onNewIntent` (the activity is `singleTop`), copies each `content://`
  stream on a worker thread into `cacheDir/shared/<batch>/` under **our own** file names (never the sender's).
  Untrusted input: the MIME type is the one the `ContentResolver` reports (not the intent's), only JPEG, PNG,
  WebP, HEIC/HEIF and PDF; a PDF must start with `%PDF-`; at most 20 files; 50 MB each, checked from the size
  column **and** while copying; `file://` and our own provider refused. Refusals are counted by reason.
  Channel `tn.supcom.constellate/share`: `pending`, `take` (waits for the copy) and, native → Dart, `arrived`.
- Dart: `capture/domain/shared_files.dart` (pure): `SharedBatch`, `ShareRefusal` and its French sentence,
  `ShareInbox` interface, `SharedFilesWatcher` (asks at start, listens for `arrived`, requests the route).
  `capture/data/method_channel_share_inbox.dart`. `capture/presentation/shared_import_screen.dart` at
  `/capture/shared`: takes the batch, then the same steps as `startCapture` (keep → OCR, or Import intelligent);
  the shared copies are deleted afterwards (like `forgetPickedCopies`).
- Opening: `main.dart` sets `routeRequests` (as the reminders and the widget do). `ConstellateApp` now keeps a
  request while onboarding is not done and delivers it once the router has left `/onboarding`; it also reads a
  request set before the app was built.
- Risk: onboarding ends with the router's redirect to Galaxie **and** a `go(Galaxie)` from the onboarding screen
  after the settings write; that second `go` would close an import opened in between. Both go to Galaxie, so the
  screen's own `go` is removed (the redirect does it) — say so in the commit.
- Risks too: a huge or endless stream (cap while copying), a lying sender (resolver MIME + PDF magic), a shared
  `file://` path pointing into our own data (refused), copies left behind (deleted after import, and at the next
  cold start).
- Tests (fake channel / fake inbox): 1 image → OCR, several → Import intelligent, PDF → pages rendered then OCR,
  refused type → French message and nothing opened, onboarding not done → opens after onboarding; the channel's
  map parsing; the refusal sentences. Manual: checklist §S (Files, Gallery, WhatsApp, a 60 MB video, 25 photos).

### H3. « Partager vers Constellate » — done (`feat/share-target`, 9 Dec 2026)

What, in plain words: in Files, the Gallery or WhatsApp, « Partager » now lists Constellate for images and PDFs.
One file opens the OCR screen (a PDF's pages are rendered first), several open « Import intelligent », exactly as
« + » → « Importer » does. Files that are not images or PDFs, too big or too many are left out, and the student
is told why in French. The copies the app makes to read them are deleted once the import is done.

- Android, no package: two intent-filters on `MainActivity` (`SEND`, `SEND_MULTIPLE`; `image/*`, `application/pdf`)
  and `SharedFilesReceiver.kt`. Checks per file: `content://` from another app only; the type Android's
  `ContentResolver` reports (the sender's label is ignored); the first bytes must match it (`%PDF-`, JPEG, PNG,
  WebP, HEIC); 20 files; 50 MB, from the size column **and** while copying; our own file names in
  `cache/shared/<batch>/`. A cold start deletes leftovers; reopening from the recent apps does not replay a share.
- Dart: `shared_files.dart` (pure: `SharedBatch`, `ShareRefusal` and its French sentences, `ShareInbox`,
  `SharedFilesWatcher`), `method_channel_share_inbox.dart`, `shared_import_screen.dart` at `/capture/shared`.
- Opening: `main.dart` sets `routeRequests` like the reminders and the widget. `ConstellateApp` now keeps a
  request while the onboarding is not done and opens it once the router has left `/onboarding`.
- **Changed behaviour (said in the commit):** the onboarding screen no longer calls `go(Galaxie)` after « Allumer
  l'étoile » / « Explorer un cours démo ». The router's redirect already goes to the Galaxie when the flag flips;
  the screen's second `go()` arrived after the settings write and closed the import opened in between. Checked:
  with the old `go()` the new onboarding test fails. No existing test changed.
- Found on the emulator, fixed: at a cold start, the `arrived` message Android sends during `onCreate` is kept by
  Flutter's channel and delivered when Dart listens, so the import opened twice and the second (empty) screen
  closed the first. The watcher now treats an arrival before the first `pending` answer as the same share (test
  added). Also: a file Android gives no type for (no read grant) is « illisible », not « wrong type ».
- Checked on the emulator with the real Files app: 3 files (PNG, PDF, a text file named `.png`) at a cold start →
  « Import intelligent » with 2, « 1 fichier ignoré : seuls les images et les PDF… », copies deleted on leaving;
  one PDF while the app is open → pages rendered and read, copy deleted; a share during the onboarding → the
  import opens after « Explorer un cours démo ». WhatsApp and the Samsung Gallery: checklist §S, on the phone.
- Results: `flutter analyze` no issues; **496 tests green** (14 new: refusals, the channel answer, the watcher,
  the channel with a fake handler, routing of 1 image / several / PDF / refused / partly refused / onboarding not
  done / arrival while open / request before build); **6/6 integration tests** on the emulator.
- Files: `android/app/src/main/AndroidManifest.xml`, `.../MainActivity.kt`, `.../SharedFilesReceiver.kt`;
  `lib/features/capture/{domain/shared_files.dart, data/method_channel_share_inbox.dart,
  presentation/shared_import_screen.dart}`, `lib/app.dart`, `lib/main.dart`, `lib/providers.dart`,
  `lib/core/router/{routes,app_router}.dart`, `onboarding_screen.dart`; `test/features/capture/share_target_test.dart`;
  the project guide (item 17), `security.md` (section 6), `design-brief.md` (routes), checklist §S.
- Owner: **Mohamed Amine El Ghezal**. **Read closely:** `copyOne` and `startsLike` in `SharedFilesReceiver.kt`
  (each check and why the sender is not trusted), then `SharedFilesWatcher.start` in `shared_files.dart` (why one
  share could open the screen twice at a cold start).

### H4. « Mode examen » — plan (`feat/exam-mode`, owners Abdelaziz Addali, with Ayoub for navigation)

Goal: before an exam, the student sets its date on the course page; the Liste counts down (« Examen Réseaux IP ·
J-5 ») and a « Révision d'examen » goes through the whole course, not only what is due. The scheduler and the
priority formula do not change; exam grades are ordinary grades.

- Database, **schema 2 → 3**: a nullable `examDate` column on `courses` (a day; null = no exam). `onUpgrade`
  step `from2To3` = `addColumn`; `build_runner`, `make-migrations` (saves `drift_schema_v3.json`, generates
  `schema_v3.dart`); migration tests: 2 → 3 gives the saved v3 schema, and a v2 database **with data** keeps every
  row (the test phone), `examDate` null. `Course.examDate`, `CourseRepository.setExamDate`. The JSON backup writes
  every column, so it carries the date with no change.
- `core/domain/exam.dart` (pure, shared by Cours, Liste and Révision): days until the exam by calendar day
  (0 = today, < 0 = past, DST-safe), « J-5 » / « aujourd'hui », « soon » = 0 to 14 days.
- `review/domain/exam_queue.dart` (pure): every concept of the course, never reviewed first, then Fragile, then
  lowest box (ties: by name), at most 20.
- Cours: « Préparer un examen » → Android's date picker (today … one year) → saved. With an exam ahead: a card
  « Examen le lundi 14 décembre · J-5 », « Révision d'examen · N cartes », « Changer la date », « Retirer ».
- Liste: one chip per course whose exam is in 0–14 days, nearest first, icon + text; a tap opens the exam review.
- Révision: `/review?courseId=…&exam=1`; caption « Révision d'examen », and a note that the answers count as usual
  (the planet changes box). If the exam is past or removed, the route falls back to the course's normal session.
- Past the date nothing is cleaned up: the chip, the card and the mode simply stop showing (by the date test).
- Risks: the phone's data at v2 (migration test with data); a date stored at midnight compared across a DST
  change (calendar-day maths); « J-0 » reads oddly (« aujourd'hui » instead); archived courses (no chip).
- Tests: the ordering rule (new → fragile → box, cap 20, ties), J-n wording and the 14-day window, a past date,
  the migration (schema + data), the repository, the course card states, the Liste chip, the exam session
  (all concepts, not only due ones; the note; past date → normal session).

### H4. « Mode examen » — done (`feat/exam-mode`, 9 Dec 2026)

What, in plain words: on a course's page the student can now « Préparer un examen » by picking its day. From two
weeks before, the Liste shows a chip « Examen Réseaux IP · J-5 »; it starts a « Révision d'examen » that goes
through **every** planet of the course (not only the due ones): the new ones first, then the fragile ones, then
the lowest boxes, at most 20. The answers count like any other (the screen says so). The day after the exam
everything about it disappears by itself.

- **Schema 2 → 3:** nullable `courses.examDate` (the day at local midnight). `from2To3` = `addColumn`;
  `drift_schema_v3.json` and `schema_v3.dart` generated by `make-migrations`. Migration tests: 2 → 3 and 1 → 3
  give the saved schema; a v2 database with data in every table keeps every row, `examDate` null.
  **Checked on the emulator too:** the `main` build (v2) with the demo (2 courses, 12 concepts, 22 answers…), then
  the new build installed over it: `user_version` 2 → 3 and every row of every table identical.
- `core/domain/exam.dart` (pure, used by three features): calendar days (computed on UTC dates, so a summer-time
  change does not shift it), « J-5 » / « aujourd'hui » (« J-0 » read oddly), the 14-day window, spoken forms.
- `review/domain/exam_queue.dart` (pure): the order rule in one sentence (new → fragile → lowest box, ties by
  name, ≤ 20). It only orders the session: Leitner and the priority formula do not know about exams.
- Cours: « Préparer un examen » (French date picker, today to one year) or the card with « Révision d'examen ·
  N cartes », « Changer la date », « Retirer l'examen ». Liste: chips, nearest exam first, archived courses left out.
  Review: `/review?courseId=…&exam=1`; past the date the same link is the course's normal session.
- JSON backup: it writes every column, so `examDate` is in it with no code change.
- Changed test (said in the commit): `app_database_test` checked `schemaVersion == 2`, now 3.
- Results: `flutter analyze` no issues; **525 tests green** (29 new: 10 countdown, 5 order, 1 repository,
  3 migration, 10 screens; incl. a past date, J-14/J-15, the day itself); **6/6 integration tests** on the emulator.
- Files: `lib/core/database/{tables,app_database}.dart` (+ generated), `drift_schemas/constellate/drift_schema_v3.json`,
  `lib/core/domain/{course,exam}.dart`, `lib/core/database/row_mappers.dart`, `library/domain/course_repository.dart`,
  `library/data/drift_course_repository.dart`, `review/domain/exam_queue.dart`, `review/presentation/review_session_{view_model,screen}.dart`,
  `sky/presentation/course_screen.dart`, `today/presentation/today_{view_model,screen}.dart`,
  `lib/core/router/{routes,app_router}.dart`; tests `test/core/domain/exam_test.dart`,
  `test/features/review/domain/exam_queue_test.dart`, `test/features/sky/exam_mode_test.dart`,
  `test/drift/constellate/migration_test.dart`; the project guide (item 18, data model), `design-brief.md`, checklist §T.
- Owners: **Abdelaziz Addali** (rules, session), with **Ayoub** (navigation: route, Liste chip). **Read closely:**
  `examQueue` in `exam_queue.dart` (the three groups and why an exam review is still graded normally), then
  `from2To3` in `app_database.dart` with its data-integrity test in `migration_test.dart` (how the phone's data
  survives the upgrade).

## Phase I — after the release phone test (17 Dec 2026, Samsung Galaxy A26)

Ayoub tested the signed release APK: the OCR sometimes refuses every image, and Wikipédia returns wrong
articles (RIP → « Rest in peace »). Demo filmed soon (due 23 Dec 2026). Order: A (OCR) and B (Wikipédia) first,
then a phone test list; C (logo) and D (demo content) after Ayoub's OK. Every « SUSPECTED » cause is proved
before it is fixed; scheduler, priority formula and schema unchanged; no new package.

### I-A. OCR reliability — plan (`fix/ocr-reliability`)

Goal: tell the failures apart, then remove each one that is proved.

- Diagnostics: one log line per step (step, error type, image size, lines read and kept; never the text, never a
  path) and a short code on the error screens (« Code : OCR-LECTURE »).
- A1 (confirmed in code): « Aucun texte reconnu » only when no line has 2 letters. Text read but nothing spotted →
  the review screen with « Texte lu, mais aucun concept repéré », suggestions (known concepts, acronyms) and the
  read lines, nothing pre-selected. A separate pure function; `spotConcepts` stays strict for the gallery watcher.
  « Import intelligent » says « Texte lu, aucun concept repéré » and opens that file in the OCR screen.
- A2 (confirmed: `retrieveLostData` never called): recover the photo at start, keep it, open the OCR screen through
  `routeRequests` (it already waits for the onboarding); `image_picker` behind an interface.
- A3, A4 (suspected): prove on the emulator first (a drawn page at 0/90/180/270°; a 50 MP image).
- A5: one recognizer, one reading at a time (the student before the gallery watcher), 30 s timeout, one retry with
  a new recognizer. Build the signed release APK and run the OCR on it (the 8 Dec smoke test had no OCR).
- A6 (confirmed in code): extension from the file name only (else the first bytes), HEIC/HEIF in « Importer »,
  « Réessayer » that reads again, « Reprendre une photo », « Écrire les concepts », one message per failure.
- Tests: the four pages of the analysis, no text, the lost photo (onboarding done / not done), a path without
  extension, retry, timeout, one failure then success, no overlap; an integration test with the real ML Kit.

### I-A. OCR reliability — done (`fix/ocr-reliability`, 17 Dec 2026)

What, in plain words: the OCR now works in the release APK (it failed on every image there), says honestly when
it read text but found no concept (and lets the student pick), gets back a photo Android lost during the camera,
reads big photos from a smaller copy, never waits forever, and names each failure with a code.

Causes, proved or not:
- **New, CONFIRMED, the main one: R8 broke ML Kit in release.** On the emulator, the signed release APK showed
  « La lecture de l'image a échoué » for every image; logcat: `NoSuchMethodException` on the `<init>()` of
  `CommonComponentRegistrar`, `VisionCommonRegistrar`, `TextRegistrar` (ML Kit's `ComponentDiscovery` creates
  them by reflection), then a `NullPointerException` in the recognizer. Debug builds were fine, which is why the
  tests never saw it. Fix: one keep rule in `proguard-rules.pro`, for those constructors only (R8 stays on).
  Rebuilt and re-run: the same image is read.
- **A1 CONFIRMED** (tests): a French paragraph, an exercise sheet and an English paragraph give 0 spotted
  concepts, so they said « Aucun texte reconnu ». Now: the review screen with « Suggestions » and « Texte lu ».
- **A2 CONFIRMED in code** (never called). Fixed; the emulator check with « Ne pas conserver les activités » is
  below.
- **A3 WRONG for printed text.** ML Kit read every line of a printed page at 0°, 90°, 180° and 270° (confidence
  0.74–0.90, the angle reported right). The only defect: at 90° and 180° it returns the lines **last first**, which
  breaks « the definition continues on the next line ». So no rotation passes; `inReadingOrder` puts the lines
  back in order from their median angle. Decision 35 corrected.
- **A4 NOT REPRODUCED as a crash.** A 50 MP image was read on the emulator (3.1 s), but Android's low-memory killer
  stopped two background apps during it. Images over 2400 px are now read from a 2400 px copy (1.1 s), deleted
  after; the 220 px preview decodes at its own size (`cacheWidth`).
- **A5 CONFIRMED in the plugin source:** `handleDetection` returns without answering on some paths, so a reading
  could wait forever. Now: one recognizer and `RecognitionQueue` (no overlap, the student first, 30 s timeout,
  one retry with a new recognizer).
- **A6 CONFIRMED** (`/data/user/0/tn.supcom.constellate/cache/file_picker/123/IMG_2041` got the extension
  `.constellate/cache/...`): fixed with `keptExtension`. HEIC/HEIF accepted in « Importer »; **not checked**: no
  HEIC encoder on this computer (checklist U).
- Script lettering: a cursive font is read with confidence 0.59 and wrong words; printed pages 0.82. Below 0.65 the
  review screen says « Lecture peu sûre (écriture à la main ?) ». Real handwriting: checklist U.

- Files: `android/app/proguard-rules.pro`; `capture/domain/{ocr_diagnostics, ocr_fallback, reading_layout,
  recognition_queue, camera, file_kind, text_recognition, document_sorter}.dart`;
  `capture/data/{mlkit_text_recognition_service, image_picker_camera, app_photo_store}.dart`;
  `capture/presentation/{ocr_view_model, ocr_screen, capture_flow, batch_import_screen, recovered_photo_screen}.dart`;
  `lib/core/router/{routes,app_router}.dart` (`/capture/recovered`), `lib/providers.dart`, `lib/main.dart`;
  tests `test/features/capture/{ocr_fallback, ocr_reliability, file_kind, lost_photo}_test.dart`,
  `test/helpers/ocr_pages.dart`, new cases in `ocr_screen_test`, `batch_import_screen_test`,
  `document_sorter_test`; `integration_test/ocr_reliability_test.dart` (real ML Kit).
- Results: `flutter analyze` no issues; **569 tests green** (44 new); the OCR integration test 4/4 on the emulator.
- Owner: **Ayoub** (capture). **Read closely:** the keep rule in `proguard-rules.pro` and its comment (why a release
  build can fail where debug works), then `_read()` in `ocr_view_model.dart` (« no text » vs « text, no concept »).

### I-B. Wikipédia relevance — plan (`fix/wikipedia-relevance`)

Goal: the right article for a concept of a course, or an honest question when there is no single right one.

- Record real answers for the 12 demo concepts once (`test/fixtures/wikipedia/demo_answers.json`), so the rule is
  tuned and tested on what Wikipédia really returns.
- Candidates, French first: the title search (5 hits, with the other name each one matched), the full text with
  « <concept> <course> » and with « "<concept>" », in parallel; then one `titles=A|B` call for the rest.
  Disambiguation pages and lists are never answers.
- A pure rule (`wikipedia/domain/article_ranking.dart`): a name score and a shared-words score; « sure », « ask »
  or « nothing ». English only when French has nothing named like the concept, labelled, never sure.
- An article is known by its title **and** its language: neighbours in the same language, fetched by exact title.
- HTTP 403/5xx get their own message; « search too busy » in an HTTP 200 counts as busy. Clean a leading « ), ».
- The card says what is sent (the concept's and the course's names); the User-Agent gives the repository URL.

### I-B. Wikipédia relevance — done (`fix/wikipedia-relevance`, 17 Dec 2026)

What, in plain words: the Planète page no longer shows the first article whose title looks like the concept. It
compares a few candidates with what the phone knows of the concept (its course, its definition, the other
concepts of the course), shows the article at once only when one clearly fits, and otherwise asks « Lequel
correspond ? » (at most 5 articles and « Aucun »).

Causes (the old code replayed on the recorded answers):
- Only the **first** title-search hit was used, with no context. For « Métrique », « RIP » and « Cellule » that
  French hit is a disambiguation page, so the client fell back to English, whose first hit is unrelated:
  « International System of Units », « Rest in peace », and « Cellule », a village of Chambaron-sur-Morge.
- Concepts without an article of their own (« Distance administrative »…) got nothing, not even a related article.
- Neighbours were searched by title again (and always in French first), so an English article's neighbour could
  come back as another article.

The rule (the paragraph for the defense, also at the top of `article_ranking.dart`): two scores per article.
*Name match* 0–3 (3 = the title, without its parenthesis, or the name the search matched; 2 = the name is a word
of the first sentence; 1 = a broader title the name starts with). *Shared words* 0–5 (meaningful words shared with
the course name, the definition and the other concepts; words that start like the concept's name do not count).
An article sharing 2 words or more is « about the course »; the best of those is shown at once when its name match
is 2 or 3 and it is clearly ahead (a better name match, or 2 more words). Otherwise the student picks among the
broader notions first, then the articles about the course. Tuning on the recordings changed two things from the
starting weights: an article sharing fewer than 2 words is never shown at once (« Rip (auteur) » had name 3 and
0 words), and the broader notions come first in the list (« Passerelle (informatique) »).

Results — recorded answers (`article_ranking_test.dart`) and one live run (17 Dec 2026), the same table:

| Concept | Before | Now |
| --- | --- | --- |
| Routage, Table de routage, OSPF (→ Open Shortest Path First), Masque de sous-réseau (→ Sous-réseau), Handover, Station de base | right | same, shown at once |
| Métrique | « International System of Units » (English) | Métrique (routage), at once |
| RIP | « Rest in peace » (English) | Routing Information Protocol, at once |
| Cellule | « Cellule », a French village (English) | asks: Réseau de téléphonie mobile (never the commune or biology) |
| Distance administrative | nothing | asks: Métrique (routage), Cyclades (réseau), Table de routage, Enhanced Interior Gateway Routing Protocol (en) |
| Passerelle par défaut | nothing | asks: Passerelle (informatique), Table de routage, DHCP, Ipconfig, VRRP |
| Réutilisation des fréquences | nothing | asks: Réseau de téléphonie mobile |

- Sent to Wikipédia: the concept's name and its course's name (and a chosen neighbour's title). The definition
  and the other concepts are used on the phone only. Card, M1, `security.md` and the project guide (item 13) updated.
- Files: `lib/features/wikipedia/domain/{article_ranking, encyclopedia}.dart`,
  `lib/features/wikipedia/data/wikipedia_client.dart` (injectable `JsonFetcher`),
  `lib/features/concept_detail/presentation/{wikipedia_panel_view_model, wikipedia_card}.dart`; tests
  `test/features/wikipedia/{article_ranking, wikipedia}_test.dart`, `test/features/concept_detail/wikipedia_card_test.dart`,
  `test/helpers/recorded_wikipedia.dart`, `test/fixtures/wikipedia/demo_answers.json`; checklist §V.
- Release check (signed x86_64 APK on the emulator): RIP → « Routing Information Protocol » at once; Cellule →
  « Lequel correspond ? » → « Réseau de téléphonie mobile » with its neighbours; no error in logcat.
- Results: `flutter analyze` no issues; **604 tests green** (35 new).
- Seen, not changed: a neighbour can be a concept under another name (« Open Shortest Path First » is offered on
  RIP's page while « OSPF » exists); « + » would then create a second concept for the same idea. Not fixed
  here: it is outside B and needs a decision on how to recognise the same idea under two names.
- Not checked: other courses than the demo. A concept whose course words never appear in the article's first two
  sentences is asked about rather than shown; that is the intended side of the mistake.
- Owner: **Abdelaziz Addali** (Wikipédia, as in D3.4). **Read closely:** `decideArticle` in `article_ranking.dart` (the « about the
  course » set, the « clearly ahead » test, why English is never sure), then `search` in
  `wikipedia_panel_view_model.dart` (what is sent, what stays on the phone).

### I-C. App icon — done (`feat/app-icon`, 17 Dec 2026)

What, in plain words: Flutter's default icon and the lowercase label « constellate » are gone. The app shows the
team's logo A « Orbit C » (a white C as an open orbit, a yellow sun, a pink planet) and the label « Constellate ».

- Launcher and web icons are generated by `flutter_launcher_icons` (dev, already approved) from
  `assets/icon/constellate_icon_A.png`; the config is in `pubspec.yaml`. Android 8+ gets an adaptive icon: the logo
  inset by 16 % on the brand blue `#0B3E8E`, so round, squircle or square masks never cut the planet.
- Reminders: a white vector `drawable/ic_stat_constellate.xml` (the same C, sun and planet on a 1024 viewport).
  Android tints status-bar icons, so a coloured launcher icon there showed as a white square. Release builds drop
  resources that only Dart names, so `res/raw/keep.xml` keeps it; checked with `aapt2` in the release APK.
- Label « Constellate » in the manifest, `web/index.html` and `web/manifest.json` (description « Tes cours
  deviennent un ciel. »).
- Checked on the emulator (signed release APK): launcher icon and label, a real reminder at 18:00 (clock moved
  forward) with the white icon in the status bar. Screenshots: `docs/phone-screens/icon-*.png`.
- Files: `pubspec.yaml`, `android/app/src/main/res/` (mipmaps, `mipmap-anydpi-v26`, `drawable-*dpi`,
  `values/colors.xml`, `drawable/ic_stat_constellate.xml`, `raw/keep.xml`), `AndroidManifest.xml`, `web/`,
  `local_reminder_notifier.dart`; test `test/features/reminders/notification_icon_test.dart`.
- Not checked: the A26's One UI launcher (its own icon shape) and a reminder on the phone (checklist W).
- Owner: **Ayoub Boudhrioua** (release, Android resources). **Read closely:** `res/raw/keep.xml` and its test
  (why a release build can lose a resource that debug keeps, like the ML Kit rule of I-A).
