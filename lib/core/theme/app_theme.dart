import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  /// 保证浅色容器（如 #FFECE0 / #FFF2E0）上的文字达到 WCAG AA+ 高对比度
  static Color _readableOnLightContainer(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness(hsl.lightness.clamp(0.18, 0.30))
        .withSaturation(hsl.saturation.clamp(0.65, 1.0))
        .toColor();
  }

  /// 保证深色卡片/背景上的高亮文字清晰可见
  static Color _readableOnDarkSurface(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness(hsl.lightness.clamp(0.66, 0.80))
        .withSaturation(hsl.saturation.clamp(0.60, 1.0))
        .toColor();
  }

  /// 根据实心按钮背景亮度自动选取高对比度前景文字色
  static Color _onFilledColor(Color bg) {
    return bg.computeLuminance() > 0.45
        ? const Color(0xFF111317)
        : Colors.white;
  }

  static ThemeData buildLightTheme(AppThemePreset preset) {
    final onLightContainer = _readableOnLightContainer(preset.mainColor);
    final onFilled = _onFilledColor(preset.mainColor);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.mainColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: preset.mainColor,
      onPrimary: onFilled,
      primaryContainer: preset.secondColor,
      onPrimaryContainer: onLightContainer,
      secondaryContainer: preset.secondColor,
      onSecondaryContainer: onLightContainer,
      surface: Colors.white,
      onSurface: const Color(0xFF181C23),
      onSurfaceVariant: const Color(0xFF4B5563),
      outline: const Color(0xFFD1D5DB),
      outlineVariant: const Color(0xFFE5E7EB),
    );

    final baseTextTheme = ThemeData.light().textTheme.apply(
          bodyColor: const Color(0xFF181C23),
          displayColor: const Color(0xFF181C23),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      textTheme: baseTextTheme,
      scaffoldBackgroundColor: const Color(0xFFF3F4F7),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF181C23),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        iconTheme: IconThemeData(color: Color(0xFF181C23)),
        titleTextStyle: TextStyle(
          color: Color(0xFF181C23),
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFEAEDF2), width: 0.8),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xFF181C23),
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: const TextStyle(
          color: Color(0xFF374151),
          fontSize: 14.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        modalBackgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        textStyle: const TextStyle(color: Color(0xFF181C23), fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: Color(0xFF181C23),
        iconColor: Color(0xFF4B5563),
        subtitleTextStyle: TextStyle(color: Color(0xFF5A6472), fontSize: 12.5),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE5E7EB),
        thickness: 0.8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: preset.secondColor,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? onLightContainer : const Color(0xFF5A6472),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? onLightContainer : const Color(0xFF5A6472),
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: preset.secondColor,
        disabledColor: const Color(0xFFE5E7EB),
        checkmarkColor: onLightContainer,
        labelStyle: const TextStyle(
          fontSize: 13,
          color: Color(0xFF1F2937),
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 13,
          color: onLightContainer,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: preset.mainColor.withValues(alpha: 0.5));
          }
          return const BorderSide(color: Color(0xFFD5DAE3));
        }),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: preset.mainColor,
          foregroundColor: onFilled,
          disabledBackgroundColor: const Color(0xFFE5E7EB),
          disabledForegroundColor: const Color(0xFF9CA3AF),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF1F2937),
          disabledForegroundColor: const Color(0xFF9CA3AF),
          side: const BorderSide(color: Color(0xFFCBD2DC)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: onLightContainer,
          disabledForegroundColor: const Color(0xFF9CA3AF),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? preset.secondColor
                : Colors.white;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? onLightContainer
                : const Color(0xFF374151);
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: Color(0xFFD1D5DB)),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: Color(0xFF8C95A4), fontSize: 14),
        labelStyle: const TextStyle(color: Color(0xFF4B5563), fontSize: 14),
        floatingLabelStyle: TextStyle(
          color: onLightContainer,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: const Color(0xFF5A6472),
        suffixIconColor: const Color(0xFF5A6472),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD5DAE3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD5DAE3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: preset.mainColor, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      ),
    );
  }

  static ThemeData buildDarkTheme(AppThemePreset preset) {
    final onDarkAccent = _readableOnDarkSurface(preset.mainColor);
    final onFilled = _onFilledColor(preset.mainColor);
    final darkContainer = Color.alphaBlend(
      preset.mainColor.withValues(alpha: 0.26),
      const Color(0xFF1C1F26),
    );
    final selectedChipBg = Color.alphaBlend(
      preset.mainColor.withValues(alpha: 0.34),
      const Color(0xFF222630),
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.mainColor,
      brightness: Brightness.dark,
    ).copyWith(
      primary: preset.mainColor,
      onPrimary: onFilled,
      primaryContainer: darkContainer,
      onPrimaryContainer: onDarkAccent,
      secondaryContainer: darkContainer,
      onSecondaryContainer: Colors.white,
      surface: const Color(0xFF181B22),
      onSurface: const Color(0xFFF3F4F6),
      onSurfaceVariant: const Color(0xFFB4BCC8),
      outline: const Color(0xFF3D4452),
      outlineVariant: const Color(0xFF2C313C),
    );

    final baseTextTheme = ThemeData.dark().textTheme.apply(
          bodyColor: const Color(0xFFF3F4F6),
          displayColor: const Color(0xFFF3F4F6),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: baseTextTheme,
      scaffoldBackgroundColor: const Color(0xFF111318),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF181B22),
        foregroundColor: Color(0xFFF3F4F6),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Color(0xFF181B22),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        iconTheme: IconThemeData(color: Color(0xFFF3F4F6)),
        titleTextStyle: TextStyle(
          color: Color(0xFFF3F4F6),
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1C2029),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF292E3A), width: 0.8),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF20242E),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xFFF3F4F6),
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: const TextStyle(
          color: Color(0xFFD1D5DB),
          fontSize: 14.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF1D212A),
        modalBackgroundColor: Color(0xFF1D212A),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: const Color(0xFF252A35),
        surfaceTintColor: Colors.transparent,
        textStyle: const TextStyle(color: Color(0xFFF3F4F6), fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: Color(0xFFF3F4F6),
        iconColor: Color(0xFFB4BCC8),
        subtitleTextStyle: TextStyle(color: Color(0xFFA0A8B8), fontSize: 12.5),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF2C313C),
        thickness: 0.8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF181B22),
        surfaceTintColor: Colors.transparent,
        indicatorColor: darkContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? onDarkAccent : const Color(0xFFA0A8B8),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? onDarkAccent : const Color(0xFFA0A8B8),
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF222630),
        selectedColor: selectedChipBg,
        disabledColor: const Color(0xFF262A34),
        checkmarkColor: Colors.white,
        labelStyle: const TextStyle(
          fontSize: 13,
          color: Color(0xFFE5E7EB),
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: onDarkAccent);
          }
          return const BorderSide(color: Color(0xFF343A46));
        }),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: preset.mainColor,
          foregroundColor: onFilled,
          disabledBackgroundColor: const Color(0xFF2C313C),
          disabledForegroundColor: const Color(0xFF6B7280),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFE5E7EB),
          disabledForegroundColor: const Color(0xFF6B7280),
          side: const BorderSide(color: Color(0xFF3E4554)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: onDarkAccent,
          disabledForegroundColor: const Color(0xFF6B7280),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? selectedChipBg
                : const Color(0xFF1C2029);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFFD1D5DB);
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: Color(0xFF3D4452)),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF12151B),
        hintStyle: const TextStyle(color: Color(0xFF8A93A2), fontSize: 14),
        labelStyle: const TextStyle(color: Color(0xFFB4BCC8), fontSize: 14),
        floatingLabelStyle: TextStyle(
          color: onDarkAccent,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: const Color(0xFFA0A8B8),
        suffixIconColor: const Color(0xFFA0A8B8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF363D4A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF363D4A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: onDarkAccent, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      ),
    );
  }
}
