#  SkyRush
### Dodge. Fly. Survive.

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Framework-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/Version-1.3.0-orange" />
</p>

<p align="center">
  <b>A 2D Endless Arcade Flying and Dodging Game Built with Flutter</b>
</p>

<p align="center">
  <img src="android/app/src/main/res/drawable-nodpi/skyrush_launcher_art.png" alt="SkyRush Game Artwork" width="200"/>
</p>

---

##  About the Project

**SkyRush – Dodge. Fly. Survive.** is a 2D endless arcade flying and dodging game developed using Flutter and Dart.

The objective is simple: tap the screen to fly upward, avoid incoming obstacles, collect coins, and survive as long as possible. As the game progresses, obstacles become faster and the challenges become tougher, testing the player's timing, focus, and reflexes.

SkyRush offers multiple playable characters, unique game environments, three difficulty modes, collectible power-ups, achievements, and a coin-based unlocking system.

This project was developed as part of our Mobile App Development journey, providing practical experience in Flutter, Dart, game mechanics, UI development, animation, and application design.

| Project Information | Details |
|---|---|
| Project Name | SkyRush |
| Tagline | Dodge. Fly. Survive. |
| Game Genre | 2D Endless Arcade |
| Framework | Flutter |
| Programming Language | Dart |
| Platform | Android |
| Current Version | 1.3.0+5 |
| Application ID | `com.example.skyrush` |

##  Key Features

- **Tap-to-Fly Gameplay:** Simple touch controls with gravity-based character movement.
- **Three Difficulty Modes:** Choose Easy, Medium, or Hard according to your skill level.
- **Separate High Scores:** Individual high-score records for each difficulty mode.
- **Dynamic Obstacles:** Avoid different types of obstacles as the challenge increases.
- **Coin Collection:** Collect coins during gameplay and use them to unlock items.
- **Multiple Playable Characters:** Choose from five uniquely designed characters.
- **Custom Game Themes:** Explore different visual environments.
- **Power-up System:** Use Shield, Speed Boost, and Coin Magnet abilities.
- **One-time Revive:** Spend 50 coins to continue a run after a collision.
- **Achievement System:** Unlock achievements by completing different challenges.
- **Sound Effects:** Audio feedback for coin collection, power-ups, and collisions.
- **Local Progress Saving:** Save coins, unlocked characters, themes, achievements, and high scores.
- **Game Controls:** Pause, resume, restart, or return to the home screen.
- **Custom Launcher Icon:** Original SkyRush application artwork.
- **Portrait Gameplay:** Designed for Android portrait orientation.

##  Difficulty Modes

Players can select their preferred difficulty before starting a run.

| Difficulty | Starting Speed | Starting Gap | Obstacle Interval |
|---|---:|---:|---:|
| Easy | 170 px/s | 230 px | 1.70 s |
| Medium | 190 px/s | 208 px | 1.55 s |
| Hard | 220 px/s | 185 px | 1.36 s |

Obstacle speed increases and gaps become tighter as the player's score progresses.

Each difficulty mode maintains its own high-score record.

##  Characters and Unlocking System

SkyRush features five playable characters, each with a unique visual design.

| Character | Unlock Cost | Design |
|---|---:|---|
| Sky | Free | Winged Flyer |
| Bolt | 100 Coins | Rocket |
| Luna | 250 Coins | Starship |
| Blaze | 500 Coins | Dragon |
| Phoenix Drone | 200 Coins | Robotic bird with animated wings and feather particles |

All characters are custom-drawn using Dart and Flutter Canvas, without requiring separate character sprite images.

Purchased characters remain unlocked on the device.

##  Game Themes

Players can explore different visual environments while playing.

| Theme | Unlock Cost | Visual Style |
|---|---:|---|
| Blue Sky | Free | Original sky and energy gates |
| Sunset | 150 Coins | Warm sunset colors |
| Aurora | 300 Coins | Teal aurora atmosphere |
| Cosmic | 500 Coins | Deep space environment |
| Natural | Free | Clouds, floating islands, green landscape, and pipes |
| Neon City | 150 Coins | Neon skyline, perspective grid, and glowing barriers |

##  Power-up System

Power-ups provide special abilities to help players survive longer.

| Power-up | Function |
|---|---|
| 🛡️ Shield | Absorbs one collision |
| ⚡ Speed Boost | Slows obstacle movement |
| 🧲 Coin Magnet | Attracts nearby coins |

SkyRush also includes a one-time revive option during each run. Players can spend 50 coins to continue playing after a collision.

##  Scoring, Coins and Achievements

### Scoring and Coins

- Earn one point for every obstacle successfully passed.
- Collect coins during gameplay.
- Collected coins are saved to the device balance.
- Spend coins to unlock characters and themes.
- Use 50 coins for a one-time revive.
- Compare high scores across Easy, Medium, and Hard modes.

### Achievements

| Achievement | Requirement |
|---|---|
| First Flight | Complete your first run |
| Rookie | Reach 25 points in one run |
| Sky Master | Reach 100 points in one run |
| Coin Hunter | Collect 50 coins in total |
| Survivor | Survive for 60 seconds in one run |

Achievement progress and unlocked rewards are saved locally.

##  Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Application framework and UI development |
| Dart | Game logic and application development |
| Flutter Canvas | Custom 2D graphics rendering |
| CustomPainter | Drawing characters, obstacles, coins, and environments |
| Flutter Ticker | Game loop and character animation |
| shared_preferences | Local game progress storage |
| Android SoundPool | Playing short sound effects |
| Flutter MethodChannel | Communication with native Android functionality |
| Gradle Kotlin DSL | Android build configuration |

##  Project Screenshots

Gameplay screenshots and interface previews will be added to this section.

<!-- Add actual screenshots here after uploading them to the repository. -->

## Project Structure

```text
SkyRush/
├── android/
│   └── app/src/main/
│       ├── kotlin/com/example/skyrush/
│       │   └── MainActivity.kt
│       └── res/
│
├── assets/
│   └── audio/
│       ├── coin.wav
│       ├── collision_smooth.wav
│       └── power_up.wav
│
├── lib/
│   ├── game/
│   │   ├── coin.dart
│   │   ├── feather_particle.dart
│   │   ├── obstacle.dart
│   │   ├── player.dart
│   │   ├── power_up.dart
│   │   └── sky_rush_game.dart
│   │
│   ├── models/
│   │   ├── achievement_model.dart
│   │   ├── character_model.dart
│   │   ├── game_difficulty.dart
│   │   └── sky_theme_model.dart
│   │
│   ├── screens/
│   │   ├── achievement_screen.dart
│   │   ├── character_screen.dart
│   │   ├── difficulty_screen.dart
│   │   ├── game_over_screen.dart
│   │   ├── game_screen.dart
│   │   ├── high_score_screen.dart
│   │   ├── home_screen.dart
│   │   ├── settings_screen.dart
│   │   ├── splash_screen.dart
│   │   └── theme_screen.dart
│   │
│   ├── services/
│   │   ├── audio_service.dart
│   │   └── storage_service.dart
│   │
│   ├── widgets/
│   │   ├── character_painter.dart
│   │   ├── game_button.dart
│   │   └── score_display.dart
│   │
│   └── main.dart
│
├── test/
│   ├── sky_rush_game_test.dart
│   ├── storage_service_test.dart
│   └── widget_test.dart
│
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

##  Dependencies

### Runtime Dependencies

| Package | Version | Purpose |
|---|---|---|
| Flutter | Flutter SDK | Application framework |
| shared_preferences | ^2.2.2 | Local game progress storage |
| cupertino_icons | ^1.0.6 | Icon package |

### Development Dependencies

| Package | Version | Purpose |
|---|---|---|
| flutter_test | Flutter SDK | Automated testing |
| flutter_lints | ^3.0.0 | Code quality and lint rules |

**Dart SDK Constraint:** `>=3.0.0 <4.0.0`

Audio playback uses Android's native SoundPool through a Flutter MethodChannel.

##  Getting Started

Follow these steps to run SkyRush on your development environment.

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android SDK and platform tools
- Android Emulator or physical Android device

### 1. Clone the Repository

```bash
git clone https://github.com/hasnat4222/SkyRush-Game.git
```

### 2. Navigate to the Project

```bash
cd SkyRush-Game
```

### 3. Check Your Flutter Environment

```bash
flutter doctor -v
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the Application

Connect an Android device or start an emulator.

```bash
flutter devices
flutter run
```

To run on a specific device:

```bash
flutter run -d DEVICE_ID
```

## 📱 Build APK

To generate an Android release APK, run:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

**Note:** The current Gradle release build uses the debug signing configuration. A private release keystore should be configured before public distribution.

##  Testing

The project includes automated tests for game logic, local storage, and widget behavior.

Run the test suite using:

```bash
flutter test
```

##  Development Details

- `main.dart` initializes Flutter, portrait orientation, local storage, and sound settings.
- `SkyRushGame` manages movement, gravity, obstacle patterns, scoring, coins, power-ups, collisions, and particle state.
- `GameScreen` uses a Ticker-based game loop for simulation and rendering.
- `CharacterPainter` draws all five playable characters.
- Phoenix Drone includes animated wings and optimized feather particle effects.
- `StorageService` manages local scores, coins, unlocked characters, themes, and achievements using shared_preferences.
- Difficulty-specific high scores are stored separately.
- Coin Magnet uses swept pickup checks to improve coin collection reliability.
- Purchase operations check the current balance and prevent repeated charges for already unlocked items.
- `AudioService` communicates with Android SoundPool to play short sound effects.
- Gameplay automatically pauses when the application moves to the background.
- Android gameplay is restricted to portrait orientation.

##  Known Limitations

- Game progress is stored locally and is not synchronized with a cloud server.
- Clearing application data or uninstalling the game may remove saved progress.
- Production Android release signing has not yet been configured.
- The current project targets Android and does not include iOS or Web platform folders.

##  Future Improvements

- Production-ready Android release signing.
- Cloud backup and cross-device progress synchronization.
- More playable characters and game environments.
- Additional game modes and challenges.
- More accessibility and customizable control options.
- Expanded automated testing.
- Additional gameplay animations and visual effects.

##  Contributors

Developed with dedication by:

**Hasnat Hossain**  
Computer Science and Engineering  
[GitHub Profile](https://github.com/hasnat4222)

**Shahriar Asif**  
Project Collaborator

---

##  Project Links

- **GitHub Repository:** https://github.com/hasnat4222/SkyRush-Game
- **Gameplay Trailer:** Coming Soon
- **Android APK:** Coming Soon

---

<p align="center">
  <b>SkyRush – Dodge. Fly. Survive.</b>
  <br/>
  Built with Flutter and Dart ❤️
  <br/><br/>
  <i>Every great journey starts with a first project.</i>
</p>
