<p align="center">
  <img src="assets/icon/constellate_icon_A.png" alt="Constellate logo" width="120">
</p>

# Constellate

**English** | [Français](README.fr.md)

**Your courses become a sky.** Constellate is an Android app, built with Flutter, that turns a student's course
material into a personal universe: a course is a star, a concept is a planet, and a relation between two
concepts is a line between their planets. Planets that need attention look dry or cracked, and a two-minute
review session brings them back into orbit.

Mobile development course project, Sup'COM, 2026. The app's interface is in French.

## Contents

1. [Features](#1-features)
2. [Architecture](#2-architecture)
3. [Requirements](#3-requirements)
4. [Run the frontend](#4-run-the-frontend)
5. [Run the backend](#5-run-the-backend)
6. [Build and install the APK](#6-build-and-install-the-apk)
7. [Tests](#7-tests)
8. [Project structure](#8-project-structure)
9. [Known limits](#9-known-limits)
10. [Documentation](#10-documentation)
11. [Team](#11-team)

## 1. Features

**Capture**
- Add a concept by typing it, photographing a page, or importing images and PDFs. Text is read on the phone (ML Kit).
- A rule-based spotter proposes the concepts it finds; the student corrects and confirms them.
- « Import intelligent » sorts several files at once: course material or personal photo, and which course.
- « Partager vers Constellate » receives images and PDFs from other apps.
- « Photos de cours automatiques » (off by default) files new course photos from the gallery while the app is open.

**Explore**
- « Galaxie »: every course and its planets on one map. « Mode Ciel »: the same sky, turned with the compass.
- « Planète »: a concept's definition, sources, typed relations and review history.
- « Chercher sur Wikipédia »: a short summary chosen for the concept's course, only on request.
- « Bibliothèque »: search, edit, merge duplicates, archive a course.

**Review**
- « Liste »: what is due today, ordered by priority, each with its reason.
- Flashcard sessions with four grades and four card formats: definition, fill in the blanks, comparison, relation.
- « Mode examen »: set an exam date and review the whole course before it.
- Daily reminders, and a home-screen widget showing the most urgent concept.

**Data**
- No account. Everything is stored on the phone and works offline, except the Wikipedia search.
- Export to JSON, CSV or Markdown; delete everything in one action.

## 2. Architecture

Constellate is offline-first and **has no remote server**. Its backend, meaning the business rules, the data access and
the SQLite database, is embedded in the app and runs on the phone.

```mermaid
flowchart TB
  subgraph Phone
    UI["Frontend: Flutter screens"] <--> VM["ViewModels (Provider)"]
    VM <--> R["Backend: domain rules and repository interfaces"]
    R <--> D["Drift repositories"]
    D <--> DB[("SQLite database")]
    VM --> S["Phone services: ML Kit OCR, PDF, gallery, sensors, notifications"]
  end
  VM -->|"HTTPS, on request"| W["Wikipedia API"]
```

**How the two sides communicate.** A screen calls its ViewModel, which calls a repository interface or a domain rule.
The Drift implementation reads or writes SQLite. Changes come back as streams, so the screens update by themselves.
All the pieces are connected in `lib/providers.dart`.

| Part | Technology |
| --- | --- |
| Frontend | Flutter, Dart, Provider (MVVM), go_router |
| Backend (embedded) | Pure Dart domain rules, Drift repositories |
| Database | SQLite through Drift, schema version 3 with tested migrations |
| Text and documents | Google ML Kit text recognition (on the phone), pdfrx |
| Android integration | Notifications, home-screen widget, share target, sensors, gallery |

### External API

The only network API called by our code is Wikipedia's, at `https://{fr|en}.wikipedia.org`. It needs no key.

| Endpoint (GET) | Used for |
| --- | --- |
| `/w/rest.php/v1/search/title` | Articles whose title matches the concept |
| `/w/api.php?action=query&generator=search` | Articles matching the concept and its course |
| `/w/api.php?action=query&titles=…` | The summary of a chosen article |
| `/w/api.php?action=query&list=search` (`morelike:`) | Neighbouring notions |

Only the concept's name, its course's name and the titles of the articles are sent.

### Review rules

Reviews follow a deterministic Leitner scheduler with five boxes (0, 1, 3, 7 and 14 days):

| Grade | Effect |
| --- | --- |
| Oublié | Back to box 1, due the same day |
| Hésitant | Same box, half the interval (at least 1 day) |
| Bien | One box up |
| Facile | Two boxes up |

Due concepts are ordered by `P = 0.40 U + 0.25 I + 0.20 F + 0.10 C + 0.05 D`: urgency, importance in the course,
fragility, number of concepts that depend on it, and the student's own « Revoir en priorité » switch.

## 3. Requirements

| Tool | Version |
| --- | --- |
| Flutter (stable) | 3.47.9, with Dart 3.13.7 or later |
| Android Studio | With the Android SDK (platform 37), build-tools and command-line tools |
| Java | 17 or later (the one bundled with Android Studio works) |
| Android phone or emulator | Android 10 (API 29) or later |

Check the setup with `flutter doctor`, and accept the licences with `flutter doctor --android-licenses`.

## 4. Run the frontend

```bash
git clone https://github.com/ayoubboudhrioua/Constellate.git
cd Constellate
flutter pub get
flutter devices                # note the id of your phone or emulator
flutter run -d <device-id>
```

On a phone, first turn on *USB debugging* in the developer options. The first build can take over 20 minutes while Gradle
downloads the Android NDK and CMake; later builds are much faster. No signing key is needed for a debug run.

On the first launch, « Explorer un cours démo » loads two sample courses, « Réseaux IP » and « Réseaux cellulaires ».

Android is the only supported target: the app relies on Android features, so it does not run in a browser.

## 5. Run the backend

There is **no server to install or start**. The embedded backend starts with the app:

1. `flutter pub get` installs Drift and SQLite with the other packages.
2. On the first launch, the app creates its `constellate.sqlite` database on the phone.
3. After an update, the database migrations run by themselves.

The backend can be run on its own, without a phone, through its tests:

```bash
flutter test test/core/database test/drift     # database, constraints, migrations
flutter test test/features/review              # scheduler, priority, review sessions
```

The generated database code is already in the repository. Regenerate it only after changing a table:

```bash
dart run build_runner build
```

## 6. Build and install the APK

A release build must be signed with your own key; without `android/key.properties` it stops with an explicit message.
[docs/security.md](docs/security.md#2-release-signing) explains how to create the key. Then:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

`arm64-v8a` suits most recent phones. The other APKs, `armeabi-v7a` and `x86_64` (emulators), are in the same folder.

To try the app without a key, build a debug APK with `flutter build apk --debug`.

## 7. Tests

```bash
flutter analyze
flutter test
flutter test integration_test -d <device-id>   # needs a phone or an emulator
```

- **Unit and widget tests** (more than 600): domain rules, repositories on an in-memory database, migrations, every main
  screen, accessibility and colour contrast.
- **Integration tests** (6 files): the full learning loop, OCR, PDF import, gallery watch, reminders and the widget.
- **Manual tests** on a real phone: [docs/manual-test-checklist.md](docs/manual-test-checklist.md).

## 8. Project structure

```
lib/
  main.dart, app.dart     start-up and root widget
  providers.dart          connects interfaces to their implementations
  core/                   shared code: theme, UI kit, entities, router, settings, database
  features/<feature>/
    domain/               business rules and repository interfaces
    data/                 Drift, Android and network implementations
    presentation/         screens and ViewModels
android/                  Android project: manifest, widget, share receiver (Kotlin)
drift_schemas/            one snapshot per database version
test/                     unit and widget tests, same layout as lib/
integration_test/         tests on a device
docs/                     project documentation
```

Features: `capture`, `concept_detail`, `gallery_watch`, `home_widget`, `library`, `onboarding`, `reminders`, `review`,
`settings`, `sky`, `today`, `wikipedia`.

## 9. Known limits

- The data stays on one phone: there is no account and no synchronisation.
- Text recognition covers the Latin alphabet, not Arabic. Handwriting is less reliable than print, so the app always
  asks the student to check the result.
- Automatic course photos are only read while the app is open.
- There is no iOS version.

## 10. Documentation

| Document | Content |
| --- | --- |
| [docs/design-brief.md](docs/design-brief.md) | Visual identity, navigation and every screen |
| [docs/security.md](docs/security.md) | MobSF findings, release signing, permissions and data handling |
| [docs/manual-test-checklist.md](docs/manual-test-checklist.md) | Step-by-step tests on a real phone |
| [docs/progress.md](docs/progress.md) | Development log: decisions, features and test results |

## 11. Team

| Member | Main areas |
| --- | --- |
| Ayoub Boudhrioua | Navigation, database, Galaxie and Mode Ciel, OCR reliability, integration, release |
| Mohamed Amine El Ghezal | Bibliothèque, concept page, capture (OCR, PDF, smart import, sharing, gallery) |
| Abdelaziz Addali | Review sessions, Liste, card formats, exam mode, widget, Wikipedia |
| Rana Touati | Onboarding, settings, UI kit, accessibility, reminders, exports |

**AI tools.** The team used Claude Code during development.

## Credits

Fonts: Instrument Serif and Nunito, under the SIL Open Font License (texts in `assets/fonts/`).
Article summaries: Wikipedia, CC BY-SA.
