# Retro Arcade Collection

A modern Flutter-based retro arcade collection featuring classic games with authentic pixel-art graphics and nostalgic gameplay.

## 🎮 Games

A collection of classic retro arcade games with authentic gameplay and pixel-art graphics.

## ✨ Features

- **Retro Arcade Design**: Authentic pixel-art graphics and retro UI with nostalgic aesthetics
- **Clean Architecture**: Feature-based modular architecture with clear separation of concerns
- **BLoC Pattern**: Reactive state management using `flutter_bloc` for predictable state flow
- **Local Storage**: Persistent high scores and game data using Hive and SharedPreferences
- **Immersive Audio**: Authentic sound effects and background music for enhanced gameplay
- **Haptic Feedback**: Tactile vibration feedback for game actions
- **Android Support**: Optimized for Android devices
- **Offline Play**: Fully functional offline gameplay with no internet connection required
- **Leaderboard**: Local leaderboard system to track your best scores

## 🏗️ Architecture

The project follows **Clean Architecture** principles with a feature-based modular structure:

```
lib/
├── core/                          # Shared utilities and infrastructure
│   ├── constants/                 # App-wide constants (colors, dimensions, strings)
│   ├── errors/                    # Error handling and logging
│   ├── extensions/                # Dart extensions
│   ├── theme/                     # App theme configuration
│   ├── utils/                     # Utility classes (sound, vibration, storage)
│   └── widgets/                   # Reusable UI components
│
├── features/                      # Feature modules (isolated and independent)
│   ├── home/                      # Home screen with game selection
│   │   └── presentation/
│   │       ├── pages/
│   │       └── widgets/
│   │
│   ├── tetris_classic/            # Block-stacking puzzle game
│   │   ├── gamer/                 # Game logic
│   │   ├── material/              # Assets and resources
│   │   └── panel/                 # UI panels
│   │
│   ├── battle_city/               # Tank combat game
│   │   ├── game/                  # Game engine and components
│   │   └── widgets/               # Game UI widgets
│   │
│   ├── tetris/                    # Modern Tetris implementation (domain-driven)
│   │   ├── data/                  # Data layer (models, repositories)
│   │   ├── domain/                # Business logic (entities, use cases)
│   │   └── presentation/           # UI layer (BLoC, pages, widgets)
│   │
│   ├── tank_battle/               # Modern Tank Battle implementation
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── leaderboard/               # Shared leaderboard feature
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── settings/                  # Settings and configuration
│   │   └── presentation/
│   │
│   └── common/                    # Shared feature components
│
├── navigation/                    # App routing configuration
│   └── app_router.dart
│
└── injection/                     # Dependency injection setup
    └── injection_container.dart
```

### Architecture Principles

- **Feature Isolation**: Each game feature is completely isolated and can function independently
- **Layered Architecture**: Clear separation between data, domain, and presentation layers
- **Dependency Injection**: Centralized dependency management using `get_it`
- **State Management**: BLoC pattern for reactive and testable state management
- **Repository Pattern**: Abstracted data access through repository interfaces

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK**: >=3.0.0 (latest stable recommended)
- **Dart SDK**: >=3.0.0
- **Android Studio** / **VS Code** with Flutter extensions
- **Git** for version control

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd 1-5-main
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify Flutter setup:**
   ```bash
   flutter doctor
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### Android
- Minimum SDK: 21 (Android 5.0)
- Target SDK: Latest stable
- No additional configuration required

## 📦 Dependencies

### Core Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_bloc` | ^8.1.3 | State management |
| `go_router` | ^12.1.3 | Declarative routing |
| `get_it` | ^7.6.4 | Dependency injection |
| `equatable` | ^2.0.5 | Value equality |

### Game Engine

| Package | Version | Purpose |
|---------|---------|---------|
| `flame` | ^1.18.0 | 2D game engine |
| `flame_audio` | ^2.10.1 | Audio system for games |
| `vector_math` | ^2.1.4 | Vector mathematics |

### Storage & Persistence

| Package | Version | Purpose |
|---------|---------|---------|
| `hive_flutter` | ^1.1.0 | Fast local database |
| `shared_preferences` | ^2.2.2 | Key-value storage |

### Utilities

| Package | Version | Purpose |
|---------|---------|---------|
| `audioplayers` | ^5.2.1 | Audio playback |
| `vibration` | ^3.1.4 | Haptic feedback |
| `google_fonts` | ^6.1.0 | Custom typography |
| `device_info_plus` | ^9.1.1 | Device information |
| `url_launcher` | ^6.2.1 | URL handling |
| `uuid` | ^4.3.3 | UUID generation |

For a complete list of licenses, see [LICENSES.md](LICENSES.md).

## 🎯 Game Rules

Each game in the collection features classic arcade gameplay mechanics with intuitive controls and engaging challenges.

## 🛠️ Building

### Development Build
```bash
flutter run
```

### Release Builds

#### Android APK
```bash
flutter build apk --release
```

#### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 📱 Supported Platforms

- ✅ Android

## 🔧 Development

### Code Structure

- **Features**: Each feature is self-contained in `lib/features/`
- **Core**: Shared utilities and infrastructure in `lib/core/`
- **Navigation**: Routing configuration in `lib/navigation/`
- **Injection**: Dependency injection setup in `lib/injection/`

### Adding a New Game

1. Create a new feature module in `lib/features/<game_name>/`
2. Implement the game following the Clean Architecture pattern:
   - `data/` - Data models and repositories
   - `domain/` - Business logic and entities
   - `presentation/` - UI with BLoC pattern
3. Register the game in `lib/navigation/app_router.dart`
4. Add a game card in `lib/features/home/presentation/pages/home_page.dart`
5. Update dependencies in `lib/injection/injection_container.dart` if needed

### Code Style

- Follow Flutter/Dart style guidelines
- Use `flutter_lints` for code analysis
- Run `flutter analyze` before committing

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

### Third-Party Licenses

This project uses several open-source packages. See the [LICENSES.md](LICENSES.md) file for a complete list of third-party licenses and their terms.

## 👨‍💻 Developer

**UzorGame Inc.**

- Website: [https://uzorgame.github.io/](https://uzorgame.github.io/)

## 🙏 Acknowledgments

- Classic game mechanics inspired by original retro arcade games
- Built with Flutter and the amazing open-source community
- Special thanks to all contributors and package maintainers

## 📝 Version

Current version: **1.0.3+3**

## 📚 Additional Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) - Detailed architecture documentation
- [LICENSES.md](LICENSES.md) - Complete third-party license information

---

**Enjoy the retro gaming experience! 🎮**
