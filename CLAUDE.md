# Constellate — project guide for Claude Code

Constellate is a Flutter mobile app (Android first, iOS later) built by a 4-person student team at Sup'COM
(Ayoub Boudhrioua, Mohamed Amine El Ghezal, Abdelaziz Addali, Rana Touati) for a mobile development course.
It turns a student's course material into a personal knowledge universe:
**a course is a star, a concept is a planet, a typed relation between concepts is gravity.**
Neglected concepts get a "due" halo; a 2-minute active-recall session brings them back into orbit.

Visual + UX rules live in @docs/design-brief.md. Read it before building or changing any screen.

## Current phase: WORKING CODE SNIPPETS (deadline Tue 1 Dec 2026)

We are NOT building the app or a prototype yet. This week we only need a few small, self-contained,
working snippets that prove the core pieces of Constellate work. Each snippet is one screen (or one pure
Dart module + tests) that runs on its own from a snippet gallery home screen.

The snippets must run in **Chrome** (`flutter run -d chrome`): the team has no Android Studio yet.
So: no Drift/SQLite, no ML Kit, no camera, no platform plugins this week. Use in-memory data.

### The snippets (one folder each under `lib/snippets/`)
1. `design_kit` — design tokens + BlueprintBackground, ClayButton (press animation), PlateCard, StatusChip
2. `clay_planet` — ClayPlanet CustomPainter driven by PlanetParams seeded from SHA-256 of an id; a grid of 12 planets
3. `mini_sky` — one course star, 6–8 planets on dashed orbits, relation lines, tap a planet → its name in a bottom sheet
4. `scheduler` — pure Dart Leitner scheduler + priority score + French reason strings, with unit tests
   (`flutter test`), plus a tiny screen that shows a concept's box/due date after tapping grade buttons
5. `concept_list` — Provider + ChangeNotifier ViewModel over an in-memory repository: add / edit / delete
   concepts, with the duplicate-name guard

`lib/main.dart` is only a gallery: a list of the snippets, each opening its demo screen.
If a request is outside these snippets, say so and ask before building it.

### Out of scope (do NOT build now)
Real navigation shell, onboarding, database, OCR/camera, PDF, Wikipedia, AI, backend, notifications, APK builds.
Leave a `// TODO(mvp):` comment where a future feature plugs in, nothing more.

## Tech stack (fixed — do not swap without asking)
- Flutter stable, Dart, null safety. UI strings in **French**; code, identifiers and comments in **English**.
- State: `provider` + MVVM (`ChangeNotifier` ViewModels). No Riverpod/Bloc/GetX.
- Snippet phase packages only: `provider`, `uuid`, `crypto`, `google_fonts`, `intl`. Nothing that needs a
  native platform. Later (MVP): `go_router`, `drift` + `drift_flutter`, `google_mlkit_text_recognition`, `image_picker`.
- IDs: UUID v4 strings (`uuid` package).
- Planet identity seed: SHA-256 of the concept id (`crypto` package). Never use `hashCode` for visuals.
- Add packages with `flutter pub add <name>` so the latest compatible version resolves. Don't hand-pin versions.

## Folder layout (snippet phase)
```
lib/
  main.dart                 # snippet gallery: a list of snippets, each opens its demo screen
  shared/theme/             # tokens.dart, theme.dart (owned by the design_kit snippet)
  snippets/
    design_kit/  clay_planet/  mini_sky/  scheduler/  concept_list/
      domain/               # plain Dart models + pure logic (no Flutter imports)
      presentation/         # the demo screen + its widgets / view model
      README.md             # 5 lines: what it proves, how to run it, what it becomes in the MVP
test/snippets/<name>/       # unit tests for domain logic
```
- Each person stays inside their own snippet folder. Only `main.dart` and `shared/theme/` are shared.
- Domain logic (scheduler, priority score, planet params, orbit layout) is pure Dart and unit-tested, so it
  moves into the real app unchanged later.
- Inject a clock (`DateTime Function() now`) into the scheduler so tests can simulate days.

## Data model (reference for the MVP — snippets use in-memory classes with the same field names)
Core rule: **a concept is not a resource.** One concept can belong to several courses and come from several
sources; never create duplicate concepts for the same idea — offer to merge/link instead.

| table | key fields |
|---|---|
| courses | id, name, colorIndex, createdAt, archived |
| concepts | id, name (unique, normalized lowercase/trimmed for comparison), definition, createdAt |
| course_concepts | courseId, conceptId, importance (0–1) — PK (courseId, conceptId) |
| sources | id, type (manual/photo), localPath?, rawText?, createdAt |
| evidence_links | id, conceptId, sourceId, excerpt |
| concept_edges | id, fromConceptId, toConceptId, type, createdAt |
| review_items | id, conceptId, prompt, answer |
| review_events | id, reviewItemId, grade (again/hard/good/easy), reviewedAt — **append-only, never update/delete** |
| schedule_state | reviewItemId (PK), box (1–5), dueAt, lastReviewedAt, lapses, algoVersion |

Edge types (enum): `prerequisiteOf`, `partOf`, `illustrates`, `contrastsWith`, `similarTo`.
`similarTo` must never be shown or treated as a prerequisite. Use foreign keys; cascade only course_concepts and
evidence_links on concept delete. Start at `schemaVersion = 1` in the first MVP build.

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
- `flutter run -d chrome` to see the gallery · `flutter test` for the domain tests
- `flutter analyze` and `flutter test` must pass before you say a task is done.

## Working rules
- Work in small, reviewable steps. Before a big change, use plan mode and show the plan first.
- One snippet per git branch (`snippet/<name>`), conventional commits (`feat:`, `fix:`, `chore:`, `test:`).
  Never commit directly to `main`. Never commit secrets, keystores or `.env` files.
- This is a graded student project and the team must be able to explain every file at the defense:
  after each step, write a short plain-language summary of what you built, why, and which files changed,
  and point out one thing the teammate should read closely. Prefer clear, idiomatic code over clever code.
- Don't rewrite files unrelated to the current task. Don't reformat the whole project.
- Keep each snippet small: one demo screen, a few files. Polish the core idea, not extra features.
- Accessibility: tap targets ≥ 48 dp, `Semantics` labels on planets and icon buttons, status never conveyed by
  color alone (always icon + text), respect `MediaQuery.disableAnimations`.
