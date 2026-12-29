import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../database/database_providers.dart';
import 'app_theme.dart';

class AppThemeState {
  const AppThemeState({
    this.presetIndex = 0,
    this.customMainColor,
    this.customSecondColor,
    this.themeMode = ThemeMode.system,
  });

  /// -1 表示使用自定义主题色
  final int presetIndex;
  final Color? customMainColor;
  final Color? customSecondColor;
  final ThemeMode themeMode;

  AppThemePreset get activePreset {
    if (presetIndex == -1 && customMainColor != null) {
      return AppThemePreset(
        name: '自定义',
        mainColor: customMainColor!,
        secondColor:
            customSecondColor ?? customMainColor!.withValues(alpha: 0.14),
      );
    }
    final safeIdx = presetIndex.clamp(0, AppThemes.presets.length - 1);
    return AppThemes.presets[safeIdx];
  }

  AppThemeState copyWith({
    int? presetIndex,
    Color? customMainColor,
    Color? customSecondColor,
    ThemeMode? themeMode,
  }) {
    return AppThemeState(
      presetIndex: presetIndex ?? this.presetIndex,
      customMainColor: customMainColor ?? this.customMainColor,
      customSecondColor: customSecondColor ?? this.customSecondColor,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class AppThemeNotifier extends StateNotifier<AppThemeState> {
  AppThemeNotifier([SharedPreferences? initialPrefs])
      : super(
          initialPrefs != null
              ? _stateFromPrefs(initialPrefs)
              : const AppThemeState(),
        ) {
    if (initialPrefs == null) {
      _load();
    }
  }

  static AppThemeState _stateFromPrefs(SharedPreferences prefs) {
    final idx = prefs.getInt(AppConstants.prefThemeIndex) ?? 0;
    final mainVal = prefs.getInt(AppConstants.prefCustomMainColor);
    final secVal = prefs.getInt(AppConstants.prefCustomSecondColor);
    final modeIdx = prefs.getInt(AppConstants.prefDarkMode) ?? 0;

    return AppThemeState(
      presetIndex: idx,
      customMainColor: mainVal != null ? Color(mainVal) : null,
      customSecondColor: secVal != null ? Color(secVal) : null,
      themeMode: _modeFromInt(modeIdx),
    );
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      state = _stateFromPrefs(prefs);
    }
  }

  Future<void> selectPreset(int index) async {
    state = state.copyWith(presetIndex: index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefThemeIndex, index);
  }

  Future<void> setCustomColor(Color mainColor) async {
    final secondColor = Color.lerp(mainColor, Colors.white, 0.86)!;
    state = state.copyWith(
      presetIndex: -1,
      customMainColor: mainColor,
      customSecondColor: secondColor,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefThemeIndex, -1);
    await prefs.setInt(AppConstants.prefCustomMainColor, mainColor.toARGB32());
    await prefs.setInt(
      AppConstants.prefCustomSecondColor,
      secondColor.toARGB32(),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefDarkMode, _modeToInt(mode));
  }

  static ThemeMode _modeFromInt(int value) {
    switch (value) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static int _modeToInt(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 1;
      case ThemeMode.dark:
        return 2;
      case ThemeMode.system:
        return 0;
    }
  }
}

final appThemeProvider = StateNotifierProvider<AppThemeNotifier, AppThemeState>(
  (ref) => AppThemeNotifier(ref.watch(sharedPreferencesProvider)),
);
