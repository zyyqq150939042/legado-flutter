import 'package:flutter/material.dart';

/// 翻页模式（对齐 readerLibrary/Constants.ets FlipPageType）
enum FlipPageMode {
  cover(0, '覆盖'),
  simulate(1, '仿真'),
  slide(2, '滑动'),
  scroll(3, '上下滚动');

  const FlipPageMode(this.code, this.label);
  final int code;
  final String label;

  static FlipPageMode fromCode(int code) {
    return FlipPageMode.values.firstWhere(
      (e) => e.code == code,
      orElse: () => FlipPageMode.cover,
    );
  }
}

/// 阅读器背景主题预设（对齐 readerLibrary BG_COLOR_ARRAY 与 ReaderPage3）
class ReaderThemePreset {
  const ReaderThemePreset({
    required this.id,
    required this.name,
    required this.backgroundColor,
    required this.textColor,
    required this.secondaryTextColor,
    this.isNight = false,
  });

  final String id;
  final String name;
  final Color backgroundColor;
  final Color textColor;
  final Color secondaryTextColor;
  final bool isNight;
}

class ReaderConstants {
  ReaderConstants._();

  static const double minFontSize = 12.0;
  static const double maxFontSize = 34.0;
  static const double defaultFontSize = 20.0;

  static const double minLineHeight = 1.2;
  static const double maxLineHeight = 2.6;
  static const double defaultLineHeight = 1.8;

  static const double defaultParagraphSpacing = 10.0;
  static const double defaultHorizontalPadding = 20.0;
  static const double defaultVerticalPadding = 16.0;

  static const Duration flipAnimationDuration = Duration(milliseconds: 280);

  static const List<ReaderThemePreset> themes = [
    ReaderThemePreset(
      id: 'paper_white',
      name: '默认白',
      backgroundColor: Color(0xFFF8F9FA),
      textColor: Color(0xFF1F2329),
      secondaryTextColor: Color(0xFF6B7280),
    ),
    ReaderThemePreset(
      id: 'warm_parchment',
      name: '羊皮纸',
      backgroundColor: Color(0xFFF5ECD7),
      textColor: Color(0xFF3B2F23),
      secondaryTextColor: Color(0xFF7A6855),
    ),
    ReaderThemePreset(
      id: 'eye_green',
      name: '护眼绿',
      backgroundColor: Color(0xFFCDE8D1),
      textColor: Color(0xFF1E3323),
      secondaryTextColor: Color(0xFF537059),
    ),
    ReaderThemePreset(
      id: 'soft_blue',
      name: '淡雅蓝',
      backgroundColor: Color(0xFFE3EEF8),
      textColor: Color(0xFF1D2C3D),
      secondaryTextColor: Color(0xFF5B6E82),
    ),
    ReaderThemePreset(
      id: 'night_dark',
      name: '夜间模式',
      backgroundColor: Color(0xFF181A1D),
      textColor: Color(0xFFB8BDC5),
      secondaryTextColor: Color(0xFF707782),
      isNight: true,
    ),
  ];

  static ReaderThemePreset themeById(String id) {
    return themes.firstWhere(
      (t) => t.id == id,
      orElse: () => themes.first,
    );
  }
}
