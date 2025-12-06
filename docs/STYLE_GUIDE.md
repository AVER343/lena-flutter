# LENA Style Guide & Theme Architecture

## 1. Overview
The LENA application uses a dynamic, semantic, and accessible theming system based on Flutter's `ColorScheme.fromSeed` and Riverpod state management. This ensures that:
- Users can customize the look (Seed Color, Dark Mode, High Contrast).
- Accessibility (WCAG AA/AAA) is maintained automatically.
- Changes propagate instantly across the app without restarts.

## 2. Core Principles
1.  **Strict Semantic Token Usage**: Never use `Colors.red` or hex codes in widgets. Always use `Theme.of(context).colorScheme.error`.
2.  **Centralized Typography**: Use `AppTypography` via `TextTheme`. Do not hardcode font sizes.
3.  **State-Driven**: The theme is a function of `AppThemeState`.

## 3. Theme Architecture

### Data Models
- **AppThemeState**: Immutable record of user preferences (`themeMode`, `seedColor`, `highContrast`).
- **AppSemanticColors**: `ThemeExtension` for semantic roles (`success`, `warning`, `info`).

### File Structure
- `lib/config/theme/app_theme.dart`: Factory to create `ThemeData` from state.
- `lib/config/theme/theme_provider.dart`: Riverpod controller for persistence and state mgmt.
- `lib/config/theme/theme_extensions.dart`: Custom semantic colors.
- `lib/shared/styles/*`: constants for Spacing, Radius, Typography.

## 4. Usage Guide

### Accessing Colors
```dart
final colors = Theme.of(context).colorScheme;
final semantic = Theme.of(context).extension<AppSemanticColors>()!;

// Backgrounds
Container(color: colors.surface);
Container(color: colors.surfaceContainer); // Slightly distinct

// Text
Text('Hello', style: TextStyle(color: colors.onSurface));

// Semantic
Icon(Icons.check, color: semantic.success);
```

### Accessing Typography
```dart
final textTheme = Theme.of(context).textTheme;

Text('Headline', style: textTheme.displayMedium);
Text('Body text', style: textTheme.bodyMedium);
Text('Label', style: textTheme.labelLarge);
```

### Changing the Theme
```dart
ref.read(appThemeControllerProvider.notifier).setSeedColor(Colors.teal);
ref.read(appThemeControllerProvider.notifier).toggleHighContrast();
ref.read(appThemeControllerProvider.notifier).setThemeMode(ThemeMode.dark);
```

## 5. Adding New Features
To add a new semantic color:
1.  Update `AppSemanticColors` in `theme_extensions.dart`.
2.  Add the field to `lerp` and `copyWith`.
3.  Update `AppTheme.create` to assign values based on brightness.

## 6. Testing
- **Contrast**: The system automatically adjusts foreground/background ratios.
- **Golden Tests**: Run `flutter test --update-goldens` after any theme logic change.
