# Retro Arcade Collection - Architecture Documentation

## Структура проекту

Проект розділений на **3 ізольовані ігрові модулі**, кожен з яких може працювати незалежно:

```
lib/
├── core/                          # Спільні утиліти та константи
│   ├── constants/                 # Константи (кольори, розміри, рядки)
│   ├── theme/                     # Тема додатку
│   ├── utils/                     # Утиліти (sound, vibration, device)
│   └── widgets/                   # Спільні віджети
│
├── features/
│   ├── home/                      # Головний екран
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── home_page.dart
│   │       └── widgets/
│   │           └── game_card.dart
│   │
│   ├── block_puzzle/              # 🎮 ГРА 1: Block Puzzle
│   │   ├── data/                  # Data layer
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/                # Business logic
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/          # UI layer
│   │       ├── bloc/
│   │       ├── pages/
│   │       └── widgets/
│   │
│   ├── snake/                     # 🎮 ГРА 2: Classic Snake
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── block_drop/                # 🎮 ГРА 3: Block Drop (Tetris)
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── leaderboard/               # Спільний модуль для всіх ігор
│       ├── data/
│       ├── domain/
│       └── presentation/
│
└── main.dart
```

## Ізоляція ігор

### ✅ Block Puzzle
- **Шлях**: `lib/features/block_puzzle/`
- **Залежності**: 
  - `core/` (константи, утиліти)
  - `leaderboard/` (для збереження результатів)
- **Незалежність**: ✅ Повністю ізольована

### ✅ Snake
- **Шлях**: `lib/features/snake/`
- **Залежності**: 
  - `core/` (константи, утиліти)
  - `leaderboard/` (для збереження результатів)
- **Незалежність**: ✅ Повністю ізольована

### ✅ Block Drop
- **Шлях**: `lib/features/block_drop/`
- **Залежності**: 
  - `core/` (константи, утиліти)
  - `leaderboard/` (для збереження результатів)
- **Незалежність**: ✅ Повністю ізольована

## Принципи ізоляції

1. **Кожна гра має свою структуру**:
   - `data/` - моделі та репозиторії
   - `domain/` - бізнес-логіка (entities, use cases)
   - `presentation/` - UI (BLoC, pages, widgets)

2. **Немає перехресних залежностей між іграми**:
   - Block Puzzle не знає про Snake
   - Snake не знає про Block Drop
   - Block Drop не знає про інші ігри

3. **Спільні компоненти**:
   - `core/` - використовується всіма іграми
   - `leaderboard/` - спільний модуль для збереження результатів

## Як додати нову гру

1. Створити нову папку `lib/features/new_game/`
2. Додати структуру:
   ```
   new_game/
   ├── data/
   ├── domain/
   └── presentation/
   ```
3. Додати картку гри в `home_page.dart`
4. Налаштувати навігацію

## Видалені застарілі файли

✅ Видалено:
- `lib/screens/` (замінено на `features/`)
- `lib/models/` (замінено на `features/*/data/models/`)
- `lib/services/` (замінено на `features/*/data/repositories/`)
- `lib/core/constants/colors.dart` (замінено на `app_colors.dart`)
- `lib/core/constants/dimensions.dart` (замінено на `app_dimensions.dart`)

## Константи

Всі константи знаходяться в `lib/core/constants/`:
- `app_colors.dart` - кольори додатку
- `app_dimensions.dart` - розміри та відступи
- `app_strings.dart` - текстові рядки
- `snake_colors.dart` - специфічні кольори для Snake
- `game_constants.dart` - ігрові константи (опціонально)

## Перевірка ізоляції

Для перевірки, що гра ізольована:
```bash
# Перевірити імпорти
grep -r "import.*block_puzzle" lib/features/snake/
grep -r "import.*snake" lib/features/block_puzzle/
grep -r "import.*block_drop" lib/features/block_puzzle/
```

Якщо немає результатів - ізоляція працює правильно! ✅



