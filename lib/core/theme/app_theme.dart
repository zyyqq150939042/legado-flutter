import 'package:flutter/material.dart';

/// 对标 legado-Harmony Theme.ets 的主题配色结构
class AppThemePreset {
  const AppThemePreset({
    required this.name,
    required this.mainColor,
    required this.secondColor,
  });

  final String name;
  final Color mainColor;
  final Color secondColor;
}

class AppThemes {
  AppThemes._();

  /// 对齐 entry/src/main/ets/common/constants/Theme.ets
  static const List<AppThemePreset> presets = [
    AppThemePreset(
      name: '活力橙',
      mainColor: Color(0xFFFF6600),
      secondColor: Color(0xFFFFECE0),
    ),
    AppThemePreset(
      name: '中国红',
      mainColor: Color(0xFFEF4444),
      secondColor: Color(0xFFFDE8E8),
    ),
    AppThemePreset(
      name: '琥珀黄',
      mainColor: Color(0xFFFF9500),
      secondColor: Color(0xFFFFF2E0),
    ),
    AppThemePreset(
      name: '天空蓝',
      mainColor: Color(0xFF188BFF),
      secondColor: Color(0xFFE3F1FF),
    ),
    AppThemePreset(
      name: '翡翠绿',
      mainColor: Color(0xFF24B277),
      secondColor: Color(0xFFE4F5EE),
    ),
  ];

  static ThemeData buildLightTheme(AppThemePreset preset) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.mainColor,
      primary: preset.mainColor,
      primaryContainer: preset.secondColor,
      onPrimaryContainer: preset.mainColor,
      brightness: Brightness.light,
      surface: const Color(0xFFF7F8FA),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1F2329),
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Color(0xFF1F2329),
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: preset.secondColor,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? preset.mainColor : const Color(0xFF6B7280),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? preset.mainColor : const Color(0xFF6B7280),
          );
        }),
      ),
      chipTheme: ChipThemeData(
        selectedColor: preset.secondColor,
        labelStyle: const TextStyle(fontSize: 13),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF1F2F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }

  static ThemeData buildDarkTheme(AppThemePreset preset) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.mainColor,
      primary: preset.mainColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF16181D),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF111317),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF16181D),
        foregroundColor: Color(0xFFE5E7EB),
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Color(0xFFE5E7EB),
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1C1F26),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF16181D),
        indicatorColor: preset.mainColor.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? preset.mainColor : const Color(0xFF9CA3AF),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? preset.mainColor : const Color(0xFF9CA3AF),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF232730),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }
}
