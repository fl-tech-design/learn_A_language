# Learn A Language

A powerful, **offline** language learning app with **no ads**, optimized for Android, Linux Desktop and Windows 11.

**[Deutsch](README_de.md) | [Français](README_fr.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Core Requirement)

This app **must** be fully functional **without an internet connection** after installation. This is a hard design constraint that governs every future feature and dependency.

- **Online allowed only for:** app installation/updates and downloading language packs (language ZIPs).
- **Online forbidden for:** app usage, syncing, analytics, cloud services or any server/API call during normal operation.

**Rule:** No dependency may require internet during runtime. Every new feature and dependency **must** comply with this restriction — otherwise it will not be accepted.

> `pubspec.yaml` check (16.12.2026): no hidden online dependencies. The only network library (`http`) is used exclusively for the allowed language-pack download; audio playback uses local files only.

## Current Status

| Component | Value |
|---|---|
| Commit-Hash (code state) | `1789771609742b12ed213759b3c537b22e5210fb` (`1789771`) |
| Branch | `main` |
| App version | `1.48.0+95` (`pubspec.yaml`) |
| Date | 17.12.2026 |

> This section is updated with every relevant change (e.g., before analysis reports) so that the documented code state remains reproducible (Ticket #57). The version is maintained exclusively in `pubspec.yaml` (`<version>+<build>`).

## Key Features

- **100% Offline & Ad-Free**: All data is stored locally on the device. No trackers, no ads, no external dependencies for core functionality.
- **Spaced Repetition System**: 9 levels (0–8) with linear repeat intervals of 1–8 days; from level 8 a word counts as learned and stays in rotation (16, 32, 64, 128, 256 days – cap 256).
- **Exam per course**: unlocked once every word is green; 30 tasks from reading, grammar and vocabulary (60 % to pass, offline, no time limit).
- **Day Streak Logic**: Motivational tracking and display of consecutive learning days.
- **Learning Modes**: Per category, new words, due words and already learned words; the session size is selectable (3, 5 or 10 words).
- **Learning Progress Overview**: A read-only word table per category showing the current level of every word with colored level badges (grey = new, green = mastered).
- **Game Modes**: A "Turbo" quiz for already learned vocabulary, plus Crossword, Hangman, Fill-in-the-blank and Word Search, each with its own level selection.
- **Grammar**: Topic list with an optional CEFR level filter and a detail view per topic.
- **Dialogues**: The course dialogues as a list; every turn is playable as audio.
- **Reading Texts**: Grouped reading texts with comprehension questions that are evaluated immediately (no progress is stored).
- **Local User Management**: Registration, login and management of several user profiles directly on the device.
- **Language Pack Management**: Languages are installed, updated and removed on demand as course ZIPs – no language is preinstalled.
- **Cross-Platform**: Runs natively on Android, Linux Desktop and Windows 11 (x64).

## Tech Stack

- **Framework**: Flutter (Dart, SDK >= 3.1.0; the CI builds with Flutter 3.47.9)
- **State Management**: Provider (ChangeNotifier)
- **Navigation**: `MaterialApp.routes` route table with `Navigator.pushNamed` (declarative routing)
- **Data Persistence**: Local JSON storage via path_provider (with automatic asset copy on first launch)
- **Audio**: `audioplayers`, playing local files only
- **Network**: `http` exclusively for language-pack downloads; `archive` unpacks the course ZIPs
- **Localization**: Flutter l10n (`lib/l10n/app_<lang>.arb`, `generate: true`); UI languages de, en, es, fr, ru, el, it, pt
- **UI/Design**: Platform default fonts with a fallback chain (no bundled fonts, Ticket #112) and a custom AppTheme for a consistent look and feel.

## Supported Platforms

| Platform | Status | Notes |
|---|---|---|
| Android | supported | Application ID `io.github.fltechdesign.learn_a_language`; installation via ADB, wireless debugging works on Android 11+ |
| Linux Desktop | supported | Build needs the GTK 3 and GStreamer development packages listed in the CI workflow |
| Windows 11 (x64) | supported | A release build can only be produced on Windows; distribute the complete bundle folder |

## Architecture

- **Start-up**: `main.dart` only wires up the services and states; the `LoadingScreen` (route `/`) performs the file-system init, the asset copy, the auto-login and exactly one vocabulary init/migration pass.
- **State (Provider/ChangeNotifier)**: `DataState` (base/app data, UI language, colours, installed dictionaries), `NavigationState` (word mode, selected category, active course) and `UserState` (active user and progress). Storage problems are broadcast through `StorageErrorBus`.
- **Services**: `FileService` (JSON I/O, path containment, dictionary layout detection), `UserManager`, `VocabManager`/`VocabQueries` (levels and due dates), `PackManager` (manifests, install/uninstall, recovery), `AudioService`, `GrammarManager`, `DialogueService`, `ReadingService`, `SessionManager` (session restore) and `StorageSpace` (free-space check).
- **Routing**: `lib/routes.dart` is the single source of truth (`AppRoutes` constants plus the `appRoutes` map); there is deliberately no GoRouter.
- **Data location**: the app document directory (resolved via `path_provider`) holds `data_base/base_data.json`, `data_app/app_data.json`, the user profiles in `data_app/files_user/data_<user>.json`, the session snapshot `data_app/last_session.json`, plus `language_dict/`, `audio/`, `grammar/` and the pack markers.
- **Course context**: the target language follows the opened course, not the mother tongue; dictionary lookups and audio use the same course context.
- **Errors**: I/O problems raise `PersistenceException`/`PathRejectedException` and are shown to the user via `StorageErrorBus`; a defective `app_data.json` is reconstructed on start.

## Project Structure

The project follows a clean, modular architecture within the `lib/` directory, ensuring maintainability and scalability:

```
lib/
├── main.dart                          # App entry point (services + Provider wiring)
├── routes.dart                        # Central route table (AppRoutes + appRoutes)
├── managers/                          # DataState, NavigationState, UserState and the managers
│                                      # (user, vocab, vocab_queries, grammar, session)
├── models/                            # JSON models (app, vocab, grammar, dialogue,
│                                      # reading, alphabet, language registry)
├── screens/                           # UI screens and pure-Dart game engines
│   ├── loading_screen.dart            # Splash/init, asset copy, auto-login, vocabulary migration
│   ├── start_screen.dart              # Main menu / start page
│   ├── learning_screen.dart           # Course and category selection
│   ├── top_category_screen.dart       # Collection list of a top category
│   ├── collection_screen.dart         # Collection view listing its sub-categories
│   ├── category_screen.dart           # Category with learning modes (New/Due/Learned)
│   ├── word_screen.dart               # Word flash-cards (display & answer check)
│   ├── due_word_screen.dart           # Due-word review (spaced repetition)
│   ├── progress_group_screen.dart     # Read-only word table per category with level badges
│   ├── dialogue_screen.dart           # Course dialogues with per-turn audio
│   ├── reading_screen.dart            # Reading texts with comprehension questions
│   ├── grammar_screen.dart            # Grammar topic list (optional CEFR level filter)
│   ├── grammar_detail_screen.dart     # Detail view of a single grammar topic
│   ├── game_choose_screen.dart        # "Choose game" hub
│   ├── game_screen.dart               # Turbo quiz (lives, score, timer)
│   ├── turbo_lv_select_screen.dart    # Turbo difficulty selection
│   ├── crossword_screen.dart          # Crossword game screen
│   ├── crossword_lv_select_screen.dart# Crossword difficulty selection
│   ├── hangman_screen.dart            # Hangman game screen
│   ├── hangman_lv_select_screen.dart  # Hangman difficulty selection
│   ├── fill_in_screen.dart            # Fill-in-the-blank game (sentences with gaps)
│   ├── fill_in_lv_select_screen.dart  # Fill-in difficulty selection
│   ├── word_search_screen.dart        # Word-search puzzle screen
│   ├── word_search_lv_select_screen.dart  # Word-search difficulty selection
│   ├── crossword_engine.dart          # Crossword logic (pure Dart, no Flutter)
│   ├── fill_in_engine.dart            # Fill-in logic (pure Dart, no Flutter)
│   ├── hangman_engine.dart            # Hangman logic (pure Dart, no Flutter)
│   ├── word_search_engine.dart        # Word-search grid logic (pure Dart, no Flutter)
│   ├── settings_screen.dart           # Settings (auto-login, words per session, users)
│   └── word_labels.dart               # Label helpers for the word UI
├── services/                          # FileService, PackManager, AudioService, GrammarManager,
│                                      # DialogueService, ReadingService, StorageSpace,
│                                      # StorageErrorBus and the pack path conventions
├── widgets/                           # Reusable UI components (app_widgets, version_label)
├── dialogs/                           # Info, login, create/delete user, limit, game-over,
│                                      # confirm dialogs
├── theme/                             # Central color palette and ThemeData
└── l10n/                              # ARB files + generated AppLocalizations

test/                                  # Unit and widget tests (flutter test)
assets/                                # data_app, data_base, fonts, game_assets, images
```

## Getting Started

### Prerequisites
- Flutter SDK (>= 3.1.0) installed
- An editor of your choice (e.g. VS Code or Android Studio)

### Installation & Run

1. Clone the repository:
   git clone https://github.com/fl-tech-design/learn_A_language.git
   cd learn_A_language

2. Install dependencies:
   flutter pub get

3. Run the app (e.g. on Linux Desktop or a connected Android device/emulator):
   flutter run

### Install over WiFi (Android 11+, keeps user data)

> Installing over an existing app **never deletes** your data. Data is only lost
> when the app is **uninstalled**. Updating a build with `install -r` keeps all
> local user data (words, levels, streaks).

**Build policy:** always use the **release** build. Use a **debug** build only
as a fallback when a release build cannot be installed or when debugging is
explicitly required.

> Release builds are signed with the project's **release keystore**, read from
> `android/key.properties` (never committed; see
> [RELEASE_SIGNING.md](RELEASE_SIGNING.md) for setup, backup and store notes).
> Debug builds keep using the Android **debug keystore**. Release and debug
> builds therefore have *different* signatures: a release APK cannot be
> installed over a debug build — or over older debug-signed `com.example…`
> builds — without uninstalling it first (uninstalling deletes local user data).
> Without `android/key.properties`, release APKs fall back to debug signing and
> bundle (AAB) builds are rejected.

Works on Android 11+ with **Wireless debugging** enabled. The pairing port is
**dynamic** — always use the IP/port shown on the phone.

1. On the phone enable **Developer options → Wireless debugging** and tap
   **Pair device with code**. The phone now shows an IP, a port, and a
   6-digit pairing code.
2. On the computer pair and connect:
   adb pair IP:PORT <6-digit-code>
   adb connect IP:PORT            # use the port shown on the phone
3. Verify the device is connected (it must be listed):
   adb devices
4. Build the **release** APK and install it over the current app (keeps all
   data):
   flutter build apk --release
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-release.apk

Fallback only (e.g. release install fails or for debugging):
   flutter build apk --debug
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` replaces the app while keeping its data. A "signature mismatch" error
> means the installed app was signed with a different key — **do not uninstall**
> (that deletes user data); build the matching build type/keystore instead.

### Windows 11 (Desktop)

**Prerequisites:** Flutter 3.47.9 (stable) and Visual Studio 2022 with the
workload **"Desktop development with C++"** (MSVC toolchain + Windows 10/11 SDK).
A Windows release build can only be produced **on Windows** — not on Linux.

1. Install dependencies:
   flutter pub get
2. Run from source:
   flutter run -d windows
3. Build the release bundle:
   flutter build windows --release

The bundle is written to `build\windows\x64\runner\Release\` (executable
`learn_a_language.exe`, the `data\` folder and the required DLLs). Distribute
**the complete folder** — the EXE alone is not runnable. On machines without the
VC++ runtime, install the **Microsoft Visual C++ Redistributable (x64)**.

User data (profiles, learning progress, installed language packs, audio) is
stored in `%USERPROFILE%\Documents\` (resolved via `path_provider`). The working
directory is irrelevant, so the bundle can be started from any location. If
Windows redirects "Documents" (e.g. via OneDrive), that redirected folder is
used automatically. The Windows build shares the same on-disk data layout as the
Linux build, so language packs install and play identically.

## User Management

- Profiles are stored locally in `data_app/files_user/data_<user>.json`; the registered list and the active login live in `data_app/app_data.json`. Nothing leaves the device.
- Profiles are created, logged in and deleted in the settings; several profiles can coexist on one device.
- The optional automatic login ("stay logged in") skips the login dialog on start.
- The mother tongue and the session size (3, 5 or 10 words) are set in the settings as well.
- Deleting a profile removes its progress file (`data_<user>.json` plus backup). Installed language packs and the app data remain untouched.

## Learning System

- Every vocabulary entry has a level from 0 upwards: 0 = new, 1–8 = wait 1–8 days, from 9 = 16, 32, 64, 128, 256 days (cap 256); learned from level 8 (green check, stays in rotation).
- A category offers the new words, the due words (spaced repetition) and the learned words; the due list is derived from the level and the stored `review_due` date.
- The session size (3, 5 or 10 words) is set in the settings and limits how many cards one session shows.
- The day streak counts consecutive days with learning activity and is displayed on the start page.
- The progress table per category is read-only and shows every word with its level badge (grey = new, green = learned).

## Game Modes

- **Turbo** quizzes already learned vocabulary only and runs with lives, score and a timer.
- **Crossword**, **Hangman**, **Fill-in-the-blank** and **Word Search** each have their own difficulty selection and use the vocabulary of the active course.
- All game logic lives in pure Dart engines (`crossword_engine.dart`, `fill_in_engine.dart`, `hangman_engine.dart`, `word_search_engine.dart`) and is unit-tested without Flutter.
- **Grammar** is independent of the SRS: a topic list (optionally filtered by CEFR level) opens a detail view.
- **Dialogues** lists the dialogues of the active course; every turn plays its audio.
- **Reading texts** works in three steps (groups → texts → text with questions); answers are evaluated immediately and no progress is stored.

## Language Pack Management

- No language is preinstalled (Ticket #68). A language is installed, updated and removed on demand inside the app.
- Source: one repository per language (`fl-tech-design/learn_A_language_packs_<lang>`). The app loads the manifest `main/manifest/manifest.json` of all course languages in parallel and merges them into a single course catalogue; if one repository is unavailable, only its courses are missing.
- One course pack per language and level (ID `<lang>_<level>`). A manifest entry carries version, size, SHA-256, release URL and `min_app_version`.
- Install sequence: `min_app_version` check → free-space check → streaming download → size and SHA-256 verification → extraction. Installation is transactional (staging + backup + journal), and interrupted operations are recovered on the next start.
- Installed dictionaries use the flat layout `language_dict/<lang>_<category>/…`; audio and grammar files sit next to it.
- The app compares the manifest version with the installed marker and offers updates per course. Uninstalling is marker-based: files shared with other courses stay, user progress is untouched.
- After installation the app works completely offline; the pack sources, formats and release process are documented in the `learn_A_language_packs` repository.

## Development and Tests

- Requirements: Flutter SDK (Dart >= 3.1.0); the CI pins Flutter **3.47.9** so that local and CI results match.
- `flutter pub get` installs the dependencies; localization is generated from `lib/l10n/app_*.arb` (`generate: true` in `pubspec.yaml`, configuration in `l10n.yaml`).
- `flutter analyze` applies the rules in `analysis_options.yaml` (`flutter_lints` plus project rules).
- `flutter test` runs the unit and widget tests in `test/`. Services accept injected dependencies (`baseDirOverride`, custom asset/HTTP clients), so the tests need neither device storage nor network.
- `.github/workflows/ci.yml` runs analyze + tests and builds Linux (release), Android (debug APK — the CI has no keystore) and Windows (release). The Linux job installs GTK 3, CMake/Ninja/Clang and the GStreamer development packages; the Windows job installs `unzip`.
- `CONTRIBUTING.md` requires a passing `flutter test` before every pull request.

## Release Process

- **Version**: maintained exclusively in `pubspec.yaml` as `<version>+<build>`; the build part is the Android `versionCode` and must never decrease. Gradle takes `versionName`/`versionCode` from Flutter.
- **Android**: Application ID `io.github.fltechdesign.learn_a_language`. Signing is read from `android/key.properties` (never committed). With it, APK and AAB are signed with the real key; without it a release APK stays debug-signed and an AAB build is rejected. Setup, backups and store notes: [`RELEASE_SIGNING.md`](RELEASE_SIGNING.md).
- **Builds**: `flutter build apk --release`, `flutter build appbundle --release` (requires `key.properties`), `flutter build linux --release`, `flutter build windows --release` (Windows host only; distribute the complete bundle folder).
- **Install/update on a device**: prefer the release build with `adb install -r` (keeps user data); see the Wi-Fi section above.
- **Language packs** are released separately in the per-language repositories, summarised in `learn_A_language_packs`; every pack declares the `min_app_version` it needs.

## License

This project is developed as an ad-free, offline-first application, focused on effective and undisturbed learning.

It is licensed under the **GNU General Public License, version 3 or later (GPL-3.0-or-later)** – see [`LICENSE`](LICENSE).

The language data (dictionaries, grammar, dialogues, reading texts) is licensed under **CC BY-SA 4.0**. Third-party components, TTS models and attributions are listed in [`NOTICE`](NOTICE); the licence inventory with open questions is in [`LICENSES.md`](LICENSES.md).