# Core Module

Централізований модуль зі спільною логікою для всіх ігор у Retro Arcade Collection.

## Структура

```
lib/core/
├── constants/          # Константи
│   ├── app_constants.dart      # Глобальні налаштування
│   ├── app_colors.dart         # Загальні кольори
│   ├── app_dimensions.dart     # Розміри та відступи
│   ├── app_strings.dart        # Текстові рядки
│   └── [game]_constants.dart   # Константи конкретних ігор
├── errors/            # Обробка помилок
│   ├── exceptions.dart         # Класи винятків
│   ├── error_handler.dart      # Централізований обробник
│   └── logger.dart             # Логування
├── extensions/        # Розширення
│   ├── date_time_extensions.dart
│   ├── string_extensions.dart
│   └── color_extensions.dart
├── theme/            # Темна тема додатку
│   └── app_theme.dart
├── utils/            # Утиліти
│   ├── storage_manager.dart    # Hive wrapper
│   ├── sound_manager.dart      # Управління звуками
│   ├── vibration_manager.dart  # Управління вібрацією
│   ├── score_calculator.dart   # Підрахунок очок
│   └── device_helper.dart      # Інформація про пристрій
└── widgets/          # Спільні UI компоненти
    ├── app_button.dart
    ├── game_over_dialog.dart
    ├── pause_overlay.dart
    ├── loading_indicator.dart
    └── score_display.dart
```

## Використання

### Storage Manager

```dart
final storageManager = getIt<StorageManager>();
await storageManager.saveBestScore(AppConstants.keyRetroTanksModernBestScore, 1000);
final score = await storageManager.getBestScore(AppConstants.keyRetroTanksModernBestScore);
```

### Error Handler

```dart
final errorHandler = getIt<ErrorHandler>();
try {
  // Some operation
} catch (e, stackTrace) {
  final message = errorHandler.handleError(e, stackTrace: stackTrace);
  // Show message to user
}
```

### Logger

```dart
final logger = getIt<Logger>();
logger.info('Game started');
logger.error('Error occurred', error: exception, stackTrace: stackTrace);
```

### Extensions

```dart
// DateTime
final date = DateTime.now();
print(date.toReadableDate()); // "25/12/2024"
print(date.toRelativeTime()); // "2 hours ago"

// String
final name = "john doe";
print(name.capitalize()); // "John doe"

// Color
final color = Colors.blue;
final lighter = color.lighten(0.2);
final darker = color.darken(0.2);
```

## Залежності

Модуль не залежить від жодної конкретної гри. Всі модулі ігор можуть використовувати core компоненти.

## Принципи

1. **Незалежність**: Core не знає про існування конкретних ігор
2. **Переиспользование**: Всі компоненти мають бути загальними
3. **Type Safety**: Мінімум dynamic types
4. **Error Handling**: Всі помилки обробляються централізовано



