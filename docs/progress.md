# Constellate — MVP progress log

This file is the working memory of the MVP build. A new session starts here: read it, then continue from
the first unchecked item. Each phase starts with its plan; each finished feature appends what was built,
the files, the owner (from `guide.md`) and the one thing the owner must read closely.

## Status at a glance

| Phase | Branch | State |
| --- | --- | --- |
| 0. Starting state | — | done (2 Dec 2026) |
| A. App skeleton | `feat/app-skeleton` | in progress |
| B. Local data | `feat/database` | todo |
| C. Features 4 → 11 | `feat/library`, `feat/concept-detail`, `feat/sky`, `feat/review`, `feat/today`, `feat/onboarding-settings`, `feat/capture`, `feat/data-control` | todo |
| D. Quality | `feat/quality` | todo (STOP: manual phone checklist) |
| E. Release | `feat/release` | todo (STOP: keystore) |
| F. Documents | `docs/final` | todo |

**Branches merged into local `main` and ready to push:** none yet.

## 0. Starting state (2 Dec 2026)

- `main` at `8b98bc5` (2 commits: snippets + typo fix). `flutter analyze` clean, 92 tests green.
- Flutter 3.47.9 / Dart 3.13.7. Android SDK 36 (platform android-37, build-tools 36), Android Studio JBR,
  emulator `Medium_Phone_API_37.0`. `flutter doctor` still says *cmdline-tools missing* (licence file
  `android-sdk-license` is present); a debug APK build is used to prove the toolchain works.
- Ayoub approved the extra packages: `drift_dev`, `build_runner` (dev), `path_provider`, `share_plus`.

## Decisions (ambiguities resolved; CLAUDE.md + design brief win)

1. **No formal plan mode**: plan mode needs an approval click; the prompt says to execute without waiting.
   Each phase plan is written here instead.
2. **Settings live in Drift** (`app_settings` key/value table), not `shared_preferences`.
3. **Folder rule**: `core/` never imports `features/`. Features may import `core/` and another feature's
   `domain/`, never another feature's `presentation/` (only the router composes screens).
4. **Shared entities** (`Concept`, `Course`, `EdgeType`, `ConceptStatus`, `PlanetParams`) live in
   `lib/core/domain/` because every feature uses them.

## Phase A — app skeleton (plan)

Goal: the real app shell replaces the snippet gallery; snippet code moves (with `git mv`) into
`lib/core/` and `lib/features/`; every existing test keeps passing.

- [ ] Ignore signing files early: `key.properties`, `*.jks`, `*.keystore` in `.gitignore`
- [ ] `CLAUDE.md`: "Current phase" → MVP; folder layout → core/features; branch rule → `feat/<name>`
- [ ] `git mv` theme → `lib/core/theme/`
- [ ] `git mv` design kit widgets → `lib/core/ui/`; planet painter + widget → `lib/core/ui/planet/`
- [ ] `git mv` `planet_params.dart` → `lib/core/domain/`
- [ ] Merge `PlanetStatus` + `ReviewStatus` → `lib/core/domain/concept_status.dart` (+ style extension in `core/ui`)
- [ ] `git mv` scheduler domain → `lib/features/review/domain/`
- [ ] `git mv` concept_list → `lib/features/library/` (domain + view model + form sheet)
- [ ] `git mv` mini_sky domain + painter → `lib/features/sky/`, demo screen → `sky_screen.dart`
- [ ] `git mv` tests to `test/core/...` and `test/features/...`; delete demo-only screens/tests
- [ ] `go_router` shell: `StatefulShellRoute` with 4 branches + centre `+` (Capture sheet), all routes of the
      design brief with placeholder screens on `BlueprintBackground`
- [ ] Delete the gallery (`main.dart` → `app.dart` + router), delete `gallery_test.dart`
- [ ] Router test: tabs switch, `+` opens the sheet, `/review` has no bottom bar
- [ ] `flutter analyze` clean, `flutter test` green → merge `--no-ff` into `main`

Files touched: `lib/**`, `test/**`, `CLAUDE.md`, `.gitignore`, `pubspec.yaml` (go_router).
Risks: import paths after moves (fixed by analyzer); `go_router` API changes (check the resolved version).
