# SkyRush

### Dodge. Fly. Survive.

![Flutter](https://img.shields.io/badge/Flutter-framework-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-language-0175C2?logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

## Table of Contents

- [Project Overview](#project-overview)
- [Game Features](#game-features)
- [Technologies Used](#technologies-used)
- [Game Characters and Unlocking System](#game-characters-and-unlocking-system)
- [Game Themes](#game-themes)
- [Scoring, Coins and Achievement System](#scoring-coins-and-achievement-system)
- [Project Screenshots](#project-screenshots)
- [Project Folder Structure](#project-folder-structure)
- [Dependencies](#dependencies)
- [Installation and Setup Guide](#installation-and-setup-guide)
- [How to Run the Game](#how-to-run-the-game)
- [Development Details](#development-details)
- [Known Limitations](#known-limitations)
- [Future Improvements](#future-improvements)
- [Contributors](#contributors)

## Project Overview

SkyRush is a 2D endless arcade flying and dodging game built with Flutter and Dart. Tap the screen to flap upward, use gravity to manage the character’s flight, and pass through incoming obstacles. The game is designed as an Android project for a Mobile App Development course.

Game scenes, obstacles, coins, power-ups, and characters are drawn with Flutter canvas painting. Short WAV effects are bundled locally and played on Android through `SoundPool`.

| Project detail | Value |
| --- | --- |
| Name | SkyRush |
| Tagline | Dodge. Fly. Survive. |
| Game type | 2D endless arcade flying / dodge game |
| Framework | Flutter |
| Language | Dart |
| Configured target | Android |
| App version | 1.3.0+5 |
| Android application ID | `com.example.skyrush` |

## Game Features

- **Tap-to-fly controls:** Tapping gives the character an upward flap; gravity continuously pulls it down.
- **Three difficulty modes:** Choose Easy, Medium, or Hard before each run. Each mode has its own obstacle pace and gap size, with score-based progression during the run.
- **Independent high scores:** Easy, Medium, and Hard records are saved separately. The previous single high score is retained as the Easy record for existing players.
- **Obstacles and scoring:** Pass each obstacle to earn a point. The Natural theme uses green pipes; other themes use energy gates or neon barriers.
- **Coins:** Coins are saved to the device balance as they are collected. They can be spent on characters, themes, and a one-time revive.
- **Power-ups:** Collect a shield to absorb one collision, a speed boost that slows obstacle movement, or a Coin Magnet that attracts nearby coins.
- **Reliable Coin Magnet:** Magnet attraction works on coins ahead of or behind the character. Swept collision checks help collect coins that pass through the pickup radius between game frames.
- **One-time revive:** If the player has at least 50 coins, one revive can be purchased per run. The character returns near the center with a short shield.
- **Sound effects:** Coin pickups, power-ups, and collisions have sound effects. Flapping and interface actions are silent. The Sound Effects setting controls playback.
- **Purchase confirmation:** Coin purchases for locked characters and themes require confirmation. Insufficient balances show a clear message; already unlocked items are not charged again.
- **Progress saved locally:** Coin balance, unlocked items, selected character and theme, achievements, and scores use `shared_preferences`.
- **Achievements:** Unlock achievements for completing a first run, reaching score milestones, collecting coins, and surviving for a set time.
- **Game controls:** Pause, resume, restart, or return home. Runs start with a short countdown.
- **App lifecycle:** Gameplay pauses when the app leaves the foreground and resumes when the app returns.
- **Android launcher icon:** The app includes custom SkyRush launcher artwork.
- **Portrait gameplay:** Android orientation is locked to portrait.

### Difficulty presets

The listed values are the starting settings. Obstacles get faster and gaps tighten as the score increases; each mode has its own limits.

| Mode | Starting obstacle speed | Starting gap | Starting interval |
| --- | ---: | ---: | ---: |
| Easy | 170 px/s | 230 px | 1.70 s |
| Medium | 190 px/s | 208 px | 1.55 s |
| Hard | 220 px/s | 185 px | 1.36 s |

## Technologies Used

| Technology | Use in SkyRush |
| --- | --- |
| Flutter | Android UI, navigation, animations, and custom painting |
| Dart | Game state, physics, UI, persistence calls, and game rules |
| Flutter `Canvas` / `CustomPainter` | Draw game scenes, obstacles, characters, coins, and power-ups |
| Flutter `Ticker` | Drive the game loop and character animation |
| Android `SoundPool` and Flutter `MethodChannel` | Play short bundled sound effects |
| `shared_preferences` | Save game progress locally on the device |
| Gradle Kotlin DSL | Configure and build the Android application |

## Game Characters and Unlocking System

Characters are drawn in Dart; separate sprite image files are not required. Purchased characters remain unlocked on the device.

| Character | Unlock cost | Design |
| --- | ---: | --- |
| Sky | Free | Winged flyer |
| Bolt | 100 coins | Rocket |
| Luna | 250 coins | Starship |
| Blaze | 500 coins | Dragon |
| Phoenix Drone | 200 coins | Robotic bird with animated wings and a light feather-spark trail |

## Game Themes

Themes change the gameplay background and obstacle appearance. Existing themes and unlocks are retained.

| Theme | Unlock cost | Visual style |
| --- | ---: | --- |
| Blue Sky | Free | Original sky and energy gates |
| Sunset | 150 coins | Warm sunset colors |
| Aurora | 300 coins | Teal aurora colors |
| Cosmic | 500 coins | Deep space colors |
| Natural | Free | Bright sky, clouds, floating islands, green landscape, and green pipes |
| Neon City | 150 coins | Neon skyline, sunset, perspective grid, and glowing barriers |

## Scoring, Coins and Achievement System

### Score and coins

- The score increases by one for each obstacle passed.
- The current run score is compared with the saved high score for the selected difficulty.
- Collected coins update the saved balance during gameplay, including before the run ends.
- Coins are used to unlock characters and themes. One revive costs 50 coins.

### Achievements

Achievement unlocks are saved locally.

| Achievement | Requirement |
| --- | --- |
| First Flight | Complete the first run |
| Rookie | Reach 25 points in one run |
| Sky Master | Reach 100 points in one run |
| Coin Hunter | Collect 50 coins in total |
| Survivor | Survive for 60 seconds in one run |

## Project Screenshots

There are no in-app screenshots in the project yet. Replace these placeholders with real screenshots before publishing the repository.

| Home screen | Gameplay | Character selection |
| --- | --- | --- |
| Screenshot to be added | Screenshot to be added | Screenshot to be added |

| Themes | Achievements | Game over |
| --- | --- | --- |
| Screenshot to be added | Screenshot to be added | Screenshot to be added |

## Project Folder Structure

```text
SkyRush/
├── android/
│   └── app/src/main/
│       ├── kotlin/com/example/skyrush/MainActivity.kt  # Android sound channel
│       └── res/                                        # Launcher icon and launch themes
├── assets/
│   └── audio/                                          # Bundled WAV effects
├── lib/
│   ├── game/
│   │   ├── coin.dart
│   │   ├── feather_particle.dart                       # Phoenix feather particles
│   │   ├── obstacle.dart
│   │   ├── player.dart
│   │   ├── power_up.dart
│   │   └── sky_rush_game.dart                           # Simulation and game rules
│   ├── models/
│   │   ├── achievement_model.dart
│   │   ├── character_model.dart
│   │   ├── game_difficulty.dart                        # Easy, Medium, and Hard modes
│   │   └── sky_theme_model.dart
│   ├── screens/
│   │   ├── achievement_screen.dart
│   │   ├── character_screen.dart
│   │   ├── difficulty_screen.dart                      # Mode selection and records
│   │   ├── game_over_screen.dart
│   │   ├── game_screen.dart                            # Game loop and scene painting
│   │   ├── high_score_screen.dart
│   │   ├── home_screen.dart
│   │   ├── settings_screen.dart
│   │   ├── splash_screen.dart
│   │   └── theme_screen.dart
│   ├── services/
│   │   ├── audio_service.dart
│   │   └── storage_service.dart                        # Scores, coins, and unlocks
│   ├── widgets/
│   │   ├── character_painter.dart
│   │   ├── game_button.dart
│   │   └── score_display.dart
│   └── main.dart
├── test/
│   ├── sky_rush_game_test.dart
│   ├── storage_service_test.dart
│   └── widget_test.dart
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Dependencies

Versions below come from `pubspec.yaml`.

### Runtime dependencies

| Dependency | Version / source | Purpose |
| --- | --- | --- |
| `flutter` | Flutter SDK | App framework and Material UI |
| `shared_preferences` | `^2.2.2` | Local game progress storage |
| `cupertino_icons` | `^1.0.6` | Declared icon package |

### Development dependencies

| Dependency | Version / source | Purpose |
| --- | --- | --- |
| `flutter_test` | Flutter SDK | Widget and game logic tests |
| `flutter_lints` | `^3.0.0` | Dart and Flutter lint rules |

The Dart SDK constraint is `>=3.0.0 <4.0.0`. Audio playback uses Android’s native `SoundPool`; no audio-player package is declared.

## Installation and Setup Guide

1. Install the Flutter SDK and Android Studio with the Android SDK and platform tools.
2. Start an Android emulator or prepare a physical Android device with USB debugging enabled.
3. Clone or download this repository and open a terminal in the folder containing `pubspec.yaml`.
4. Check the Android and Flutter setup:

   ```bash
   flutter doctor -v
   ```

5. Fetch the Dart packages:

   ```bash
   flutter pub get
   ```

Accept the USB debugging prompt on a connected device. If Flutter reports missing Android SDK licenses, follow the instructions from `flutter doctor`.

## How to Run the Game

Connect an Android device or start an emulator. From the project root, run:

```bash
flutter devices
flutter run
```

To target a particular connected device, use its ID from `flutter devices`:

```bash
flutter run -d DEVICE_ID
```

Run the automated test suite with:

```bash
flutter test
```

To build an APK for local installation:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The current Gradle release build uses the debug signing configuration; set up a private release keystore before public distribution.

## Development Details

- `main.dart` initializes Flutter, sets portrait orientation, initializes local storage and sound settings, and opens the splash screen.
- `DifficultyScreen` lets the player select a mode and displays that mode's saved high score before a run.
- `SkyRushGame` owns movement, gravity, obstacle patterns, scoring, coins, power-ups, magnet behavior, collisions, and Phoenix particle state. The selected difficulty determines the run's starting balance and progression limits.
- Coin magnet movement includes a swept pickup check so that coins are not missed when crossing the collection radius between frames.
- `GameScreen` uses a `Ticker` for simulation and painting. Its frame delta is capped so a long pause does not cause a large simulation jump.
- The Natural and Neon City scenes are custom-painted in `game_screen.dart`; the other themes retain the classic scene with theme-specific colors.
- `CharacterPainter` draws the five characters. Phoenix Drone wings flap with the game timer, and a capped set of short-lived feather particles is removed as it expires.
- `StorageService` uses `shared_preferences`. Existing Easy score, coin balance, characters, themes, and achievements are preserved. Medium and Hard scores use separate keys.
- Coins are credited as they are collected. Coin spending is serialized and checked against the current balance, and character/theme purchases are idempotent.
- `AudioService` sends coin, power-up, and collision sound events to Android `SoundPool`. Flapping and interface actions are silent. The Sound Effects setting is stored locally, and repeated effects have a brief cooldown to limit overlap.
- The Android application ID is `com.example.skyrush`. Install an update over the existing app without uninstalling it, and use the same signing key to preserve local data.
- Android orientation is restricted to portrait. No `web/` or `ios/` platform folders are included.

## Known Limitations

- Progress is stored on the device only. It is not synchronized with a server and can be lost if app data is cleared or the app is uninstalled.
- The Android release build currently uses debug signing. A private release keystore is needed before distributing publicly.
- Automated Flutter tests pass. A release APK could not be verified in this build environment because Gradle stops during settings initialization (`The settings are not yet available for build`). No Android device or emulator was available for gameplay verification.

## Future Improvements

The following are proposed ideas and are not current features:

- Configure and document a production Android release signing setup.
- Add cloud backup or progress synchronization across devices.
- Add more automated coverage for purchase confirmation screens and the Android sound channel.
- Add adjustable controls and accessibility settings.
- Capture real app screenshots and add them to the repository.

## Contributors

Contributor names and IDs were not available in the project files. Replace these placeholders with verified details:

- [Contributor name] — [Contribution]
- [Contributor name] — [Contribution]

