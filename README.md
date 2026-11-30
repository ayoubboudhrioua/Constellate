# Constellate

A Flutter app that turns a student's course material into a personal knowledge universe:
**a course is a star, a concept is a planet, a typed relation between concepts is gravity.**
Neglected concepts get a "due" halo, and a 2-minute active-recall session brings them back into orbit.

Mobile development course project, Sup'COM. Team: Ayoub Boudhrioua, Mohamed Amine El Ghezal,
Abdelaziz Addali, Rana Touati.

> **Status (30 Nov 2026): snippet phase done.** Five working snippets prove the core pieces
> (design kit, clay planets, mini sky, review scheduler, concept list), covered by about 90 tests.
> Next: turn them into the real app (MVP). See [What's left](#6-whats-left-to-complete-the-project).

---

## Contents

1. [Set up your machine](#1-set-up-your-machine)
2. [Get the code and run it](#2-get-the-code-and-run-it)
3. [Run the tests](#3-run-the-tests)
4. [How the project is organised](#4-how-the-project-is-organised)
5. [What's done](#5-whats-done)
6. [What's left to complete the project](#6-whats-left-to-complete-the-project)
7. [How we work together](#7-how-we-work-together)

---

## 1. Set up your machine

| Tool | Needed for | How |
| --- | --- | --- |
| Git | Getting the code, branches, pull requests | git-scm.com, then `git config --global user.name "Your Name"` and `git config --global user.email "you@example.com"` |
| VS Code + **Flutter** extension | Writing and running the code | Install the extension (it adds Dart), then Command Palette → *Flutter: New Project* to download the SDK into `C:\dev` |
| Google Chrome | Running the snippets now | Nothing to configure |
| Android Studio | Running on a phone/emulator and building the APK (MVP phase) | developer.android.com/studio → SDK Manager: latest platform, Command-line Tools, Build-Tools, Platform-Tools → `flutter doctor --android-licenses` |

Check your setup:

```powershell
flutter doctor -v
```

For the snippets you need green ticks on **Flutter**, **Chrome** and **VS Code**. Red *Android* lines are
fine until you install Android Studio. *Visual Studio* can stay red (we don't target Windows desktop).

---

## 2. Get the code and run it

```powershell
cd C:\dev\projects
git clone https://github.com/ayoubboudhrioua/constellate.git
cd constellate
flutter pub get
flutter run -d chrome
```

- `flutter pub get` downloads the packages listed in `pubspec.yaml` (run it again whenever `pubspec.yaml` changes).
- `flutter run -d chrome` opens the **snippet gallery** in Chrome. The first build takes about 30 seconds.
- **Internet is needed on first launch**: fonts (Fraunces, Atkinson Hyperlegible, IBM Plex Mono) are downloaded by `google_fonts`.

While the app runs, the terminal listens for keys:

| Key | Effect |
| --- | --- |
| `r` | Hot reload: apply your code change, keep the app's state |
| `R` | Hot restart: restart the app, reset its state |
| `q` | Quit |

If something behaves strangely: `flutter clean`, then `flutter pub get`, then run again.

---

## 3. Run the tests

```powershell
flutter analyze                                   # must say: No issues found!
flutter test                                      # must say: All tests passed!
flutter test test/snippets/scheduler -r expanded  # one folder, printing every test name
flutter test --plain-name "again increments lapses"  # only tests whose name contains this text
```

**Run `flutter analyze` and `flutter test` before every pull request.**

| Test file | What it checks |
| --- | --- |
| `test/gallery_test.dart` | The gallery lists the 5 snippets and opens them |
| `test/snippets/scheduler/leitner_scheduler_test.dart` | Every grade from every box (20 generated tests), box limits, lapses, the Hard minimum, a full Good streak |
| `test/snippets/scheduler/priority_and_reason_test.dart` | Priority weights and factors, ordering, fragility window, French reason strings, no guilt wording |
| `test/snippets/scheduler/scheduler_demo_screen_test.dart` | The demo screen reacts to a grade |
| `test/snippets/clay_planet/planet_params_test.dart` | Same id → same planet, different ids → different planets, values in range |
| `test/snippets/clay_planet/clay_planet_widget_test.dart` | The planet widget renders, with its accessibility label |
| `test/snippets/mini_sky/orbit_layout_test.dart` | Box → orbit, deterministic positions, input order doesn't matter, hit-testing |
| `test/snippets/mini_sky/mini_sky_screen_test.dart` | Tapping a planet opens its sheet |
| `test/snippets/concept_list/concept_list_view_model_test.dart` | Add, edit, delete, search, duplicate detection |
| `test/snippets/concept_list/concept_list_screen_test.dart` | The list screen and its duplicate message |
| `test/snippets/design_kit/design_kit_test.dart` | Clay button, status chips, background render and behave |

Widget tests use `ThemeData.dark()` instead of our theme, because `google_fonts` can't download fonts
during `flutter test`. That's why `ConstellateApp` takes its theme as a parameter.

---

## 4. How the project is organised

```
lib/
  main.dart              the gallery: a list of 5 Snippet entries, each opens its demo screen
  shared/theme/
    tokens.dart          every colour, spacing, radius, size and duration (never hardcode one)
    theme.dart           turns the tokens into the app's ThemeData and fonts
  snippets/
    design_kit/          blueprint background, clay button, plate card, status chip, annotation line
    clay_planet/         SHA-256 seeded planet params + the clay planet painter
    mini_sky/            orbit layout, hit-test, sky painter, the course constellation
    scheduler/           Leitner scheduler, review log, priority score, reason strings
    concept_list/        Concept model, repository interface, in-memory repo, MVVM list
      domain/            pure Dart logic: no Flutter import, unit-tested
      presentation/      screens, painters, view models
test/snippets/<name>/    tests for each snippet
docs/design-brief.md     the full UI/UX spec (colours, type, components, every screen)
CLAUDE.md                project rules, loaded automatically by Claude Code
```

Three rules hold the project together:

1. **Logic is pure Dart.** A `domain/` file never imports Flutter. It's tested in milliseconds and will move into the real app unchanged.
2. **Screens don't think (MVVM).** A `ChangeNotifier` ViewModel holds the state and calls the domain; the screen `watch`es it through Provider and only displays.
3. **One id, one planet.** A concept's look comes from the SHA-256 of its id. OSPF has the same id in every snippet, so it's the same planet everywhere.

Read `docs/design-brief.md` before touching any screen. The short version: **information is drawn as blueprint lines, anything you can touch is clay**.

---

## 5. What's done

| Snippet | Proves | Key files |
| --- | --- | --- |
| **design_kit** · Kit de design | The cyanotype + clay art direction works as reusable widgets, all values from tokens | `clay_button.dart` (lip + face, sinks 3 dp, haptics, focus, reduced motion), `blueprint_background.dart`, `plate_card.dart`, `status_chip.dart`, `annotation_line.dart` |
| **clay_planet** · Planètes en argile | The same concept id always draws the same planet, on every device | `planet_params.dart` (SHA-256 → 32 bytes → colour, size, dimples, ring, tilt, speckle), `clay_planet_painter.dart` (8 layers, status painted on top) |
| **mini_sky** · Mini ciel | A course star with concepts on orbits, typed relations, pinch/zoom, tap a planet | `orbit_layout.dart` (deterministic), `planet_hit_test.dart` (nearest within 48 dp), `sky_painter.dart` (orbits, star, arrows, labels) |
| **scheduler** · Planificateur | Deterministic Leitner review with an injected clock, priority score and honest French reasons | `leitner_scheduler.dart`, `review_log.dart` (append-only), `priority.dart` (`P = 0.40U + 0.25I + 0.20F + 0.10C + 0.05D`), `review_reason.dart` |
| **concept_list** · Liste des concepts | MVVM over a repository interface; one idea = one concept (duplicate guard) | `concept_repository.dart` (interface), `in_memory_concept_repository.dart`, `concept_list_view_model.dart` (sealed `SaveResult`), `concept_form_sheet.dart` |

Also done: the product and design work (personas, MVP scope, SWOT, UML, mockups, design brief),
the shared theme (`tokens.dart`, `theme.dart`) and the snippet gallery.

---

## 6. What's left to complete the project

The goal of the MVP: one complete learning loop that works **offline on an Android phone**:
**create a course → add a concept (typed, or from a photo) → see it as a planet in the Sky → review it →
Today shows what's due next and why.** The course delivers a signed APK, the source code on Git and a defense.

### Phase A: from snippets to an app skeleton
- [ ] Update `CLAUDE.md` "Current phase" from snippets to MVP, so Claude Code stops limiting itself to snippets
- [ ] Replace the gallery with the real navigation: `go_router` + bottom bar *Aujourd'hui · Ciel · + · Bibliothèque · Réglages*
- [ ] Move shared widgets (ClayButton, BlueprintBackground, PlateCard, StatusChip, ClayPlanet) into `lib/core/ui/` and the code into `lib/features/<feature>/`
- [ ] Merge `PlanetStatus` and `ReviewStatus` into one `ConceptStatus`
- [ ] Use ClayButton and BlueprintBackground everywhere (see the TODOs below)

### Phase B: real local data
- [ ] Install Android Studio on every machine and run the app on a real phone
- [ ] Drift (SQLite) database with the tables from `CLAUDE.md`: courses, concepts, course_concepts, sources, evidence_links, concept_edges, review_items, review_events (append-only), schedule_state
- [ ] `DriftConceptRepository implements ConceptRepository`, plus repositories for courses, edges and reviews
- [ ] Demo seed: « Réseaux IP » and « Réseaux cellulaires »
- [ ] Bundle the font files in `assets/` so the app works offline

### Phase C: features
- [ ] **Bibliothèque**: courses and concepts, search, create/edit/delete (reuse concept_list)
- [ ] **Fiche concept**: definition, sources, relations (add with typed picker), review history, next due + reason
- [ ] **Ciel**: one constellation per course from the database, « Ouvrir » / « Réviser maintenant » in the sheet (reuse mini_sky)
- [ ] **Révision**: flashcard session, 4 grades, each grade saved in one transaction (reuse scheduler)
- [ ] **Aujourd'hui**: due concepts ordered by priority, with their reason, « Commencer la révision »
- [ ] **Onboarding** (first course or demo) and **Réglages** (reduce motion, reset demo data)
- [ ] **Capture** (stretch, Android): photo or gallery → ML Kit text recognition → pick lines → concepts

### Phase D: quality and delivery
- [ ] Widget/integration test of the full loop; whole loop tested in airplane mode on a real phone
- [ ] Accessibility pass: 48 dp targets, labels, status never by colour alone
- [ ] App name and icon, `flutter build apk --release`, install on all 4 phones
- [ ] Final report, architecture document and defense slides

**Not in the MVP:** PDF/share import, Wikipedia gap discovery, AI/embeddings, accounts/sync/backend,
notifications, widgets, export, Sky Mode, Arabic OCR, iOS builds.

### TODOs already marked in the code

| File | TODO |
| --- | --- |
| `lib/main.dart` | Replace the gallery with the go_router shell; put the gallery on BlueprintBackground |
| `lib/shared/theme/theme.dart` | Bundle the .ttf fonts in `assets/` for offline Android |
| `clay_planet/domain/planet_status.dart`, `design_kit/domain/review_status.dart` | Merge into one `ConceptStatus` |
| `concept_list/domain/in_memory_concept_repository.dart` | Write `DriftConceptRepository` |
| `concept_list/presentation/concept_form_sheet.dart` | Use ClayButton |
| `mini_sky/domain/demo_course.dart` | Load courses, concepts and edges from Drift |
| `mini_sky/presentation/mini_sky_demo_screen.dart` | BlueprintBackground behind the sky; « Ouvrir » and « Réviser maintenant » buttons |
| `scheduler/presentation/scheduler_demo_screen.dart` | Use ClayButton for the grade buttons |

Find them all with: `git grep -n "TODO"`.

### Proposed owners (swap if you prefer)

| Person | MVP feature |
| --- | --- |
| Ayoub | Navigation shell, database + repositories, Ciel, integration, APK |
| Mohamed Amine El Ghezal | Bibliothèque, fiche concept, capture (OCR) |
| Abdelaziz Addali | Révision session, Aujourd'hui dashboard |
| Rana Touati | Onboarding, Réglages, shared UI kit, accessibility and design QA |

---

## 7. How we work together

**Every feature, every time:**

```powershell
git switch main
git pull                                  # start from the latest code
git switch -c feat/<feature>              # one branch per feature, e.g. feat/review-session
# ... code, run, test ...
flutter analyze
flutter test
git add .
git commit -m "feat: review session with 4 grades"
git pull origin main                      # bring in the others' work, fix conflicts
git push -u origin feat/<feature>         # then open a pull request on GitHub
```

- **Never push to `main` directly.** Open a pull request; one teammate reviews and approves; merge with *Squash and merge*.
- **Commit messages:** `feat:` new feature, `fix:` bug fix, `test:` tests, `chore:` setup/tooling, `docs:` documentation.
- **Avoid conflicts:** stay inside your own feature folder. Shared files (`pubspec.yaml`, `lib/main.dart`, `lib/shared/theme/`, later the router and the database) change only after you announce it in the group chat.
- **Never commit** secrets, keystores, `.env` files or `CLAUDE.local.md`.

**Using Claude Code:** run `claude` in the project folder; it reads `CLAUDE.md` automatically. Start each task in
plan mode (Shift+Tab), read the plan before approving, then run and test the result yourself.

**Course rule on AI:** the module allows AI to explain concepts and errors and to improve deliverables, but not to
write the application in our place. Whatever tool you use, **you must be able to explain every line of your
feature at the defense.** Read your own `domain/` files until you can walk through them without notes.
