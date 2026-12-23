# Constellate — security review (MobSF) and release signing

On 6 Dec 2026 MobSF scanned our release APK (`app-arm64-v8a-release.apk`): score 51/100, grade B,
2 high and 12 medium findings. The Objectif 6 deck presented a correction plan; branch
`feat/release-security` (Phase E in `progress.md`) puts it in the code. This file lists every finding, our
verdict, and what changed, then covers release signing and the features added since.

Verdicts: **fixed** (we changed our code or configuration) · **library code** (the flagged code is in
Flutter, androidx, Google Play services or a plugin, not ours; we checked that our own code does not do it,
or that a system permission protects it) · **false positive** (MobSF matched a pattern that is not what it
looks like).

## 1. Findings

| # | MobSF finding | Severity | Verdict | What we did / why | Files |
| --- | --- | --- | --- | --- | --- |
| 1 | Application signed with debug certificate | high | fixed | Release builds are signed with our own upload key, read from `android/key.properties` (git-ignored). Without that file a release build **stops** with « android/key.properties missing — see docs/security.md »; it never falls back to the debug key. Debug and profile builds, `flutter test` and integration tests still work without the key. | `android/app/build.gradle.kts`, `android/key.properties.example` |
| 2 | App can be installed on a vulnerable, unpatched Android version (minSdk 24) | high | fixed | `minSdk = 29` (Android 10): Android 7–9 no longer get security patches. targetSdk (Flutter's) and compileSdk 37 unchanged. | `android/app/build.gradle.kts` |
| 3 | `android:allowBackup` flag is missing | medium | fixed | `allowBackup="false"`. On Android 12+ that flag does not stop device-to-device transfer, so `dataExtractionRules` also excludes `root`, `file`, `database`, `sharedpref` and `external` from both cloud backup and device transfer. The student's way to move their data is the JSON export (Réglages → Données → « Exporter mes données (JSON) »). | `AndroidManifest.xml`, `res/xml/data_extraction_rules.xml` |
| 4 | Broadcast receiver `PriorityWidgetProvider` is exported | medium | fixed | `exported="false"`: its broadcasts come from the system (`APPWIDGET_UPDATE`) and from the app itself. Checked on the emulator: still in the widget picker, still shows the data, a tap opens the review; `integration_test/home_widget_test.dart` passes. | `AndroidManifest.xml` |
| 5 | Service `androidx.glance.appwidget.GlanceRemoteViewsService` is exported | medium | library code | Added by Glance (used by `home_widget`). Protected by `android.permission.BIND_REMOTEVIEWS`, which only the system holds. | — |
| 6 | Service `androidx.work…SystemJobService` is exported | medium | library code | Added by WorkManager. Protected by `android.permission.BIND_JOB_SERVICE` (system only). | — |
| 7 | Receiver `androidx.work…DiagnosticsReceiver` is exported | medium | library code | Added by WorkManager. Protected by `android.permission.DUMP` (system / adb only). | — |
| 8 | Receiver `androidx.profileinstaller.ProfileInstallReceiver` is exported | medium | library code | Added by androidx ProfileInstaller. Protected by `android.permission.DUMP`. | — |
| 9 | Activity with a `taskAffinity` set (Glance `InvisibleActionTrampolineActivity`) | medium | library code | Glance sets it on its own **non-exported** trampoline. Our `MainActivity` keeps `taskAffinity=""` (Flutter's default), which is the protection against task hijacking. | — |
| 10 | The app logs information | medium | fixed (our code) + library code | The reminder log (how many were planned) now runs in debug builds only (`kDebugMode`). Since 17 Dec 2026 the OCR also writes one diagnostic line per step, in release builds too: step, error type, image size, number of lines, duration. No concept name, OCR text or file path is ever logged. The remaining `Log.*` calls are in Flutter and the plugins. | `lib/features/reminders/data/local_reminder_notifier.dart`, `lib/features/capture/domain/ocr_diagnostics.dart` |
| 11 | The app creates temporary files | medium | fixed (our code) + library code | Our temporary files no longer stay: JSON, CSV and Markdown exports are deleted before a new export and at app start (not right after `share()`: the receiving app may still be reading it); a PDF's rendered pages (`pdf_pages_*`) are deleted when the OCR screen closes (saved, cancelled, error, retake), after each PDF in Import intelligent, and at app start if a reading was cut short; the file picker's copy is deleted after a single import too. Unit tests use a real temp folder. The flagged `createTempFile` calls are in the plugins (image_picker, share_plus). | `share_plus_data_exporter.dart`, `pdfrx_page_renderer.dart`, `ocr_view_model.dart`, `ocr_screen.dart`, `batch_import_view_model.dart`, `capture_flow.dart`, `main.dart` |
| 12 | App uses SQLite and executes raw SQL queries (SQL injection risk) | medium | library code | Our only custom SQL is constant: `SELECT 1` (a change trigger in `drift_review_repository.dart`) and `PRAGMA foreign_keys = ON` (`app_database.dart`). Every other query is built by Drift with bound parameters; no user text is ever put into SQL. The flagged classes are in sqlite3 / Drift / androidx. | — |
| 13 | App can read/write external storage | medium | library code | We only write app-private storage from `path_provider`: documents (`photos/`, the kept sources), the cache (temporary files above) and the database. The only storage permission is the gallery's, images only and asked on demand (section 5). The flagged code is in path_provider / file_picker / image_picker. | — |
| 14 | App copies data to the clipboard | medium | library code | Our code never uses `Clipboard`. The flagged code is Flutter's text-field copy/paste. | — |
| — | Hardcoded secrets | — | false positive | The matched strings are ML Kit symbol names, not keys. We have no API key, account or backend. | — |
| — | The app reads SMS | — | false positive | There is no `READ_SMS` / `RECEIVE_SMS` permission in the merged manifest, so the app cannot read SMS; the match is in library code. | — |
| — | « Malware » permissions | — | false positive | `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `VIBRATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE` are **normal** permissions used by the daily reminders (re-planned after a reboot) and WorkManager; `INTERNET` / `ACCESS_NETWORK_STATE` are for Wikipédia, on demand only. | — |
| — | APKiD: « DexGuard » detected | — | false positive | We don't use DexGuard. R8 (Android's standard shrinker, `--obfuscate` for Dart) produces the same renaming pattern APKiD looks for. | — |
| — | Native libraries (`.so`): no stack canary, no FORTIFY, RUNPATH set | watch | library code | See section 3: every `.so` is prebuilt upstream; we can only take newer versions. `sqlite3` was upgraded (SQLite 3.54.0, now built with control-flow guards). | `pubspec.lock` |

The MobSF report itself is not in the repo. This table follows the findings named in the deck.

### Also hardened (not a MobSF finding)

- **CSV formula cells** (9 Dec 2026, `feat/export-formats`): a CSV field that starts with `=`, `+`, `-`, `@`,
  tab or CR gets a leading `'`, so Excel or LibreOffice shows it as text instead of running it (« CSV
  injection »). Concept names and definitions can come from OCR of any photo or shared file
  (`csvField` in `lib/features/settings/domain/study_export.dart`).

- **Cleartext HTTP off**: `android:usesCleartextTraffic="false"`. The only network call, Wikipédia
  (`lib/features/wikipedia/data/wikipedia_client.dart`), builds every URL with `Uri.https`.
- **What Wikipédia receives** (only after « Chercher sur Wikipédia »): the concept's name and its course's name,
  and for « + » on a neighbour, that article's title. Never the definition, the other concepts, a photo or an id.
  The card says so: « Le nom du concept et celui de son cours sont envoyés à Wikipédia ; rien d'autre. » The
  User-Agent names the app and its public repository, as Wikimedia asks: `Constellate/1.0 (student project;
  https://github.com/ayoubboudhrioua/Constellate)`; no personal data.
- **Flutter deep links off** (`flutter_deeplinking_enabled = false` on `MainActivity`). Since Flutter 3.27
  they are on by default. Flutter pushed the widget's `constellate://review` to go_router, which showed
  « Page Not Found »; and since `MainActivity` must stay exported, any app could open any of our routes with
  an intent. Widget and reminder taps reach `/review` through `home_widget` and the notification callback.

### Known, not changed in this phase

- **ML Kit metrics.** The text recognizer runs on the phone and never sends the image or its text. Google's
  ML Kit documentation (Terms & Privacy) says the APIs may send usage and performance metrics to Google (`com.google.android.datatransport`
  is in the merged manifest). That is library behaviour; we say « the reading happens on the phone », not
  « the app never touches the network ».
- **Camera photo in the cache.** `image_picker` writes the photo it takes to the app's cache; we keep our
  own copy in `photos/`. The cache copy stays until Android clears the cache (or the student does, in Android's app settings) (app-private,
  never shared). A follow-up could delete it right after `PhotoStore.keep`.

## 2. Release signing

The release key is **ours** and lives **outside the repo**. Ayoub creates it once; nobody else needs the
password. Losing it means the next release can't update the installed app (a new install, data lost
unless exported), so back up the `.jks` file and its password somewhere safe.

### Create the keystore (once, PowerShell)

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\keys" | Out-Null
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v `
  -keystore "$env:USERPROFILE\keys\constellate-release.jks" `
  -keyalg RSA -keysize 2048 -validity 10000 -alias constellate
```

keytool asks for a keystore password, then a name (e.g. « Constellate, Sup'COM »). Use your own name or
the team's, never « Android Debug ».

### Point the build at it

Copy `android/key.properties.example` to `android/key.properties` (git-ignored, like `*.jks` and
`*.keystore`) and fill it in; forward slashes on Windows:

```properties
storeFile=C:/Users/<you>/keys/constellate-release.jks
storePassword=<keystore password>
keyAlias=constellate
keyPassword=<key password>
```

### Build, check, install

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs `
  build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

- The certificate subject must be yours, **not** `CN=Android Debug`.
- `apksigner` needs Java: if it prints nothing, put Android Studio's JDK first in the PATH
  (`$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"; $env:Path = "$env:JAVA_HOME\bin;$env:Path"`).
- Keep `build/symbols` (git-ignored): it is needed to read an obfuscated crash stack trace
  (`flutter symbolize`).
- If the release build fails with `GeneratedPluginRegistrant.java: package dev.flutter.plugins.integration_test
  does not exist`, an integration-test run left the dev-only plugin in the generated (git-ignored) registrant:
  run `flutter clean` then `flutter pub get`, and build again.
- R8 rules are in `android/app/proguard-rules.pro`: `-dontwarn` for the ML Kit Chinese / Devanagari /
  Japanese / Korean recognizers we don't ship (from R8's `missing_rules.txt`); the constructors of ML Kit's
  component registrars kept, because ML Kit creates them by reflection and every reading fails in release
  builds without them (17 Dec 2026); and Gson's `TypeToken` kept, because `flutter_local_notifications`
  stores scheduled reminders with Gson and they fail in release builds only without it.

### Installing on a phone that has the old app

The phone has the **debug-signed** APK. Android refuses to update an app with a different signature, so
the release APK can only be installed after **uninstalling the old app, which deletes its data**:

1. In the old app: Réglages → Données → **« Exporter mes données (JSON) »** (keep the file somewhere safe).
2. Uninstall Constellate.
3. `adb install build\app\outputs\flutter-apk\app-arm64-v8a-release.apk` (or copy the APK to the phone).

From then on, every release signed with the same key updates in place and keeps the data.

### Checked on 8 Dec 2026 (emulator `Medium_Phone_API_37.0`, branch `fix/release-build`)

- `apksigner verify --print-certs` on the three APKs (arm64-v8a, armeabi-v7a, x86_64): signed with our key
  (RSA 2048, APK signature scheme v2; v1 is not needed from Android 7, and minSdk is 29). Subject
  `CN=Unknown, OU=Unknown, …`: keytool's name questions were left empty. It is valid and it is not the debug
  key; a key can never change once an app is distributed, so if we want our name in it, the keystore must
  be recreated **before** the APK goes to anyone.
- `aapt2 dump badging`: minSdk 29, targetSdk 36.
- Smoke test (`manual-test-checklist.md` §O): onboarding → demo → Liste → one card graded « Bien »
  (Boîte 1 → 2, « Demain ») → widget placed and up to date → widget tap opens the review → Wikipédia
  summary with its CC BY-SA credit. A second release APK installed over the first kept the data and the widget.
- Found and fixed: a widget tap could open the Galaxie instead of the review when Android had killed the
  app's process but kept its task. Android then recreates `MainActivity` with its **old** intent and hands
  the tap to `onNewIntent`, before the Dart side listens. `MainActivity.onNewIntent` now calls
  `setIntent(intent)`, so `main()` sees the tap. Same path for a reminder tap.

## 3. Native libraries

The release APK ships prebuilt `.so` files: `libflutter.so` and `libapp.so` (Flutter engine and our
compiled Dart), `libsqlite3.so` (package `sqlite3`, used by Drift), `libpdfium.so` and
`libpdfrx_pdfium_gate.so` (`pdfrx`), `libmlkit_google_ocr_pipeline.so` (ML Kit), `libdartjni.so` (`jni`).
They are built upstream; we can't add compiler flags (stack protector, FORTIFY) to them. What we can do is
take newer versions:

- `sqlite3` 3.5.2 → **3.9.3** (SQLite 3.53.4 → 3.54.0; upstream now applies control-flow guards to the
  prebuilt libraries on every target). Its build-time helpers moved with it (`hooks`, `meta`,
  `native_toolchain_c`, `record_use` 0.6 → 1.1; none of them is in the APK).
- `pdfrx` stays at **3.0.0**: 3.0.1 and later need Dart ≥ 3.14, and our Flutter 3.47.9 ships Dart 3.13.7.
  It moves with the next Flutter upgrade.
- Major upgrades available, left for a later version: `cupertino_icons` 1 → 2 (unused on Android),
  `pdfrx_engine` 0.9 → 0.10 (needs the newer `pdfrx`), `cross_file` 0.3 → 0.4 (pulled by plugins).

## 4. What a new MobSF scan should show

- Gone: the two highs (debug certificate, minSdk), « allowBackup missing », « PriorityWidgetProvider
  exported ».
- Still listed, explained above: the androidx components protected by system permissions, the library-code
  warnings (logs, temp files, raw SQL, storage, clipboard), the false positives, and the native `.so` notes.
- New since 8 Dec 2026 (`feat/gallery-watch`): `READ_MEDIA_IMAGES` and `READ_MEDIA_VISUAL_USER_SELECTED` are
  « dangerous » permissions; expected, explained in section 5.

## 5. Gallery access (« Photos de cours automatiques », 8 Dec 2026, `feat/gallery-watch`)

**Permissions.** `READ_MEDIA_IMAGES` (Android 13+) and `READ_MEDIA_VISUAL_USER_SELECTED` (Android 14+, so
« Seulement les photos choisies » works) in `android/app/src/main/AndroidManifest.xml`. `photo_manager`'s own
manifest adds `READ_EXTERNAL_STORAGE` with `maxSdkVersion="32"` (Android 10 – 12). No video, no audio, no
`ACCESS_MEDIA_LOCATION` (we ask with `mediaLocation: false`: the photos' GPS position is never read).
`photo_manager`'s README says video is also needed on Android 13+; its native code (3.12.0) asks only for
images when the request type is images (read in its source; the dialog itself is checklist P on a phone).

**When.** Only when the student turns the switch on in Réglages. Refused → the switch stays off and the card
says how to allow it in Android's settings. The feature is off by default and « Tout supprimer » turns it off.

**What is read, what is kept.**
- The gallery is queried while the app is open (start, resume, a change, « Analyser maintenant »), at most 15
  photos per scan, only photos added after the switch-on (or the last 7 days, on demand).
- A photo is read in place by ML Kit (on the phone). On Android 10 only, `photo_manager` hands a temporary copy
  in the app's cache (`pm_…`); `clearFileCache()` deletes those after each scan and at app start (`main.dart`).
- **Personal photo** (ignored): nothing copied, the text read is dropped; `gallery_items` keeps the gallery id,
  the verdict and a fixed French reason (« Peu de texte : photo personnelle ? »), so it is not read twice.
  « Oublier les photos ignorées » deletes those rows.
- **Course photo added**: copied to `photos/` like a Capture photo, the text kept with its source.
- **« À vérifier »**: the text read and the spotted notions wait in `gallery_items.pendingJson` until the
  student decides; « Mettre de côté » clears them.
- Logs: only the OCR diagnostic line (section 1, row 10). No path, OCR text or concept name is printed. `gallery_items` is left out of the JSON export
  (bookkeeping, and gallery ids mean nothing on another phone).
- Not while the app is closed: that needs `workmanager` (not approved; `TODO(post-mvp)` in
  `gallery_watch_service.dart`).

**Google Play (if the app is ever published there).** Since 2024, Google Play's *Photo and Video Permissions*
policy lets an app hold `READ_MEDIA_IMAGES` only if broad photo access is part of its core use, and it must be
declared in the Play Console (*App content → Photo and video permissions*), explaining why the system photo
picker is not enough. Our case: watching **new** photos to file course material needs ongoing access, which
the picker cannot give. Google may still refuse: then the fallback is to remove the two permissions and keep
« Importer » (the picker, no permission). Our deliverable is a signed APK, so this is not blocking today.

## 6. Files shared from other apps (« Partager vers Constellate », 9 Dec 2026, `feat/share-target`)

A new entry point: `MainActivity` (already `exported`, it is the launcher) now also answers `SEND` and
`SEND_MULTIPLE` for `image/*` and `application/pdf`. Any app can send us files this way, so each file is
treated as untrusted (`android/app/src/main/kotlin/tn/supcom/constellate/SharedFilesReceiver.kt`):

- **Only `content://` links from another app.** `file://` paths are refused (they could point into our own
  data), and so are links of our own provider.
- **The type is Android's, not the sender's.** The MIME type is the one `ContentResolver.getType` reports
  (the intent's label is ignored); only JPEG, PNG, WebP, HEIC/HEIF and PDF. No type (no read grant) → refused.
- **The content must match the type.** The first bytes are checked: `%PDF-`, JPEG `FF D8 FF`, PNG `89 50 4E 47`,
  WebP `RIFF…WEBP`, HEIC `…ftyp`. A renamed file is refused.
- **Size.** At most 20 files per share; 50 MB each, checked from the size column **and** while copying (the
  column can be missing or false; the copy stops at the limit). Empty files are refused.
- **Our names, our folder.** Accepted files are copied to `cache/shared/<random>/shared_<n>.<ext>`: the sender's
  file name is never used (no path tricks, no name shown). The copy runs on a background thread.
- **Nothing kept.** The import keeps its own copy only for a course document (as « + » → « Importer » does);
  the shared copies are deleted after the import, and any leftover at the next cold start.
- **French messages, no detail.** Refused files are counted by reason and told in French (« 2 fichiers
  ignorés : seuls les images et les PDF peuvent être importés. »). Nothing is logged.
- **Not replayed.** Reopening the app from the recent apps (`FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`) or after
  the process was killed does not import the old share again.
- **No new permission.** The read access is the one-off grant the sender gives with the share.
- **Onboarding first.** A share during the first launch waits until the onboarding is done (`ConstellateApp`).
