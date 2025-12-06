import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// -----------------------------------------------------------------------------
// SECTION 1: THEME MODEL (State)
// -----------------------------------------------------------------------------

/// Immutable state object representing the user's theme preferences.
@immutable
class AppThemeState {
  final ThemeMode themeMode;
  final Color seedColor;
  final bool highContrast;
  final double textScaleFactor;

  const AppThemeState({
    this.themeMode = ThemeMode.system,
    this.seedColor = const Color(0xFF6366F1), // Default Brand Indigo
    this.highContrast = false,
    this.textScaleFactor = 1.0,
  });

  AppThemeState copyWith({
    ThemeMode? themeMode,
    Color? seedColor,
    bool? highContrast,
    double? textScaleFactor,
  }) {
    return AppThemeState(
      themeMode: themeMode ?? this.themeMode,
      seedColor: seedColor ?? this.seedColor,
      highContrast: highContrast ?? this.highContrast,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppThemeState &&
        other.themeMode == themeMode &&
        other.seedColor.value == seedColor.value &&
        other.highContrast == highContrast &&
        other.textScaleFactor == textScaleFactor;
  }

  @override
  int get hashCode =>
      Object.hash(themeMode, seedColor.value, highContrast, textScaleFactor);
}

// -----------------------------------------------------------------------------
// SECTION 2: THEME CONTROLLER (Riverpod)
// -----------------------------------------------------------------------------

// Protocol for saving theme preferences (Interface)
abstract class ThemePersistence {
  Future<void> saveThemeMode(ThemeMode mode);
  Future<ThemeMode?> loadThemeMode();
  Future<void> saveSeedColor(Color color);
  Future<Color?> loadSeedColor();
  Future<void> saveHighContrast(bool enabled);
  Future<bool?> loadHighContrast();
}

// Mock Implementation (In-Memory) - Replace with Hive/SharedPreferences in Production
class _InMemoryThemePersistence implements ThemePersistence {
  ThemeMode? _mode;
  Color? _seed;
  bool? _highContrast;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async => _mode = mode;
  @override
  Future<ThemeMode?> loadThemeMode() async => _mode;
  @override
  Future<void> saveSeedColor(Color color) async => _seed = color;
  @override
  Future<Color?> loadSeedColor() async => _seed;
  @override
  Future<void> saveHighContrast(bool enabled) async => _highContrast = enabled;
  @override
  Future<bool?> loadHighContrast() async => _highContrast;
}

final themePersistenceProvider = Provider<ThemePersistence>((ref) {
  return _InMemoryThemePersistence();
});

class AppThemeController extends StateNotifier<AppThemeState> {
  final ThemePersistence _persistence;

  AppThemeController(this._persistence) : super(const AppThemeState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final mode = await _persistence.loadThemeMode();
    final seed = await _persistence.loadSeedColor();
    final contrast = await _persistence.loadHighContrast();

    state = state.copyWith(
      themeMode: mode,
      seedColor: seed,
      highContrast: contrast,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _persistence.saveThemeMode(mode);
  }

  void setSeedColor(Color color) {
    state = state.copyWith(seedColor: color);
    _persistence.saveSeedColor(color);
  }

  void toggleHighContrast() {
    final newValue = !state.highContrast;
    state = state.copyWith(highContrast: newValue);
    _persistence.saveHighContrast(newValue);
  }

  void setTextScale(double scale) {
    // We don't persist this in this simple demo, but you could.
    state = state.copyWith(textScaleFactor: scale);
  }
}

final appThemeControllerProvider =
    StateNotifierProvider<AppThemeController, AppThemeState>((ref) {
      final persistence = ref.watch(themePersistenceProvider);
      return AppThemeController(persistence);
    });
