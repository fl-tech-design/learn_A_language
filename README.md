# Learn A Language

A powerful, **offline** language learning app with **no ads**, optimized for Android, Linux Desktop and Windows 11.

**[Deutsch](README_de.md) | [Français](README_fr.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Core Requirement)

This app **must** be fully functional **without an internet connection** after installation. This is a hard design constraint that governs every future feature and dependency.

- **Online allowed only for:** app installation/updates and downloading language packs (language ZIPs).
- **Online forbidden for:** app usage, syncing, analytics, cloud services or any server/API call during normal operation.

**Rule:** No dependency may require internet during runtime. Every new feature and dependency **must** comply with this restriction — otherwise it will not be accepted.

> `pubspec.yaml` check (07.12.2026): no hidden online dependencies. The only network library (`http`) is used exclusively for the allowed language-pack download; audio playback uses local files only.

## Current Status

| Component | Value |
|---|---|
| Commit-Hash | `95308f9ccc5121eb2e4a8e6172053e98b599018e` (`95308f9`) |
| Branch | `main` |
| Date | 26.11.2026 |

> This section is updated with every relevant change (e.g., before analysis reports) so that the documented code state remains reproducible (Ticket #57).

## Key Features

- **100% Offline & Ad-Free**: All data is stored locally on the device. No trackers, no ads, no external dependencies for core functionality.
- **Spaced Repetition System**: Scientifically grounded learning rhythm with 9 levels (0–8) for optimal memory retention.
- **Day Streak Logic**: Motivational tracking and display of consecutive learning days.
- **Learning & Game Modes**: Includes a "Turbo" game that specifically quizzes already learned vocabulary to reinforce knowledge.
- **Local User Management**: Simple registration, login, and management of multiple user profiles directly on the device.
- **Learning Progress Overview**: A read-only word table per verb category showing the current level of every word with colored level badges (grey = new, green = mastered).
- **Cross-Platform**: Runs natively and stably on Android, Linux Desktop and Windows 11 (x64).

## Tech Stack

- **Framework**: Flutter (Dart, SDK >= 3.1.0)
- **State Management**: Provider (ChangeNotifier)
- **Navigation**: `MaterialApp.routes` route table with `Navigator.pushNamed` (declarative routing)
- **Data Persistence**: Local JSON storage via path_provider (with automatic asset copy on first launch)
- **UI/Design**: Bundled fonts (Jura, Boycott, LiberationSerif) and a custom AppTheme for a consistent look and feel.

## Project Structure

The project follows a clean, modular architecture within the `lib/` directory, ensuring maintainability and scalability:

lib/
├── main.dart            # App entry point
├── managers/            # Business logic (AppState, User, Vocab, Language)
├── screens/             # UI views (Loading, Start, Learning, Settings, etc.)
│   ├── loading_screen.dart            # Splash/loading screen with async init & auto-login
│   ├── start_screen.dart              # Main menu / start page
│   ├── category_screen.dart           # Sub-category with learning modes (New/Due/Learned)
│   ├── collection_screen.dart         # Collection view listing its sub-categories
│   ├── learning_screen.dart           # Learning category selection
│   ├── word_screen.dart               # Word flash-cards (display & answer check)
│   ├── due_word_screen.dart           # Due-word review (spaced repetition)
│   ├── progress_screen.dart           # Progress overview (read-only collections)
│   ├── progress_group_screen.dart     # Read-only word table per category with level badges
│   ├── settings_screen.dart           # Settings (auto-login, words per session, users)
│   ├── game_choose_screen.dart        # "Choose game" hub
│   ├── game_screen.dart               # Turbo quiz game (lives, score, timer)
│   ├── turbo_lv_select_screen.dart    # Turbo difficulty selection
│   ├── grammar_screen.dart            # Grammar topic list (optional CEFR level filter)
│   ├── grammar_detail_screen.dart     # Detail view of a single grammar topic
│   ├── crossword_screen.dart          # Crossword game screen
│   ├── crossword_lv_select_screen.dart# Crossword difficulty selection
│   ├── fill_in_screen.dart            # Fill-in-the-blank game (sentences with gaps)
│   ├── fill_in_lv_select_screen.dart  # Fill-in difficulty selection
│   ├── hangman_screen.dart            # Hangman game screen
│   ├── hangman_lv_select_screen.dart  # Hangman difficulty selection
│   ├── word_search_screen.dart        # Word-search puzzle screen
│   ├── crossword_engine.dart          # Crossword logic (pure Dart, no Flutter)
│   ├── fill_in_engine.dart            # Fill-in logic (pure Dart, no Flutter)
│   ├── hangman_engine.dart            # Hangman logic (pure Dart, no Flutter)
│   └── word_search_engine.dart        # Word-search grid logic (pure Dart, no Flutter)
├── services/            # Services (e.g. FileService for JSON persistence)
├── models/              # Data models
├── widgets/             # Reusable UI components
├── dialogs/             # Pop-ups and dialogs (Info, Login, GameOver, etc.)
└── test/                # Unit & widget tests (flutter test)
├── theme/               # Central color palette and ThemeData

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

## License

This project is developed as an ad-free, offline-first application, focused on effective and undisturbed learning.

It is licensed under the **GNU General Public License, version 3 or later (GPL-3.0-or-later)** – see [`LICENSE`](LICENSE).

The language data (dictionaries, grammar, dialogues, reading texts) is licensed under **CC BY-SA 4.0**. Third-party components, TTS models and attributions are listed in [`NOTICE`](NOTICE); the licence inventory with open questions is in [`LICENSES.md`](LICENSES.md).