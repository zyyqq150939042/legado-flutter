import 'dart:convert';
import 'dart:ui';

import '../../core/constants/reader_constants.dart';

/// 阅读器排版与交互配置（对齐 readerLibrary configProvider 与 ReaderPage3）
class ReaderConfig {
  const ReaderConfig({
    this.fontSize = ReaderConstants.defaultFontSize,
    this.lineHeight = ReaderConstants.defaultLineHeight,
    this.paragraphSpacing = ReaderConstants.defaultParagraphSpacing,
    this.horizontalPadding = ReaderConstants.defaultHorizontalPadding,
    this.verticalPadding = ReaderConstants.defaultVerticalPadding,
    this.isBold = false,
    this.themeId = 'warm_parchment',
    this.dayThemeId = 'warm_parchment',
    this.followSystemTheme = true,
    this.flipMode = FlipPageMode.cover,
    this.brightness = 1.0,
    this.followSystemBrightness = true,
    this.showStatusBar = false,
    this.enableReplaceRules = true,
    this.paragraphIndent = true,
  });

  final double fontSize;
  final double lineHeight;
  final double paragraphSpacing;
  final double horizontalPadding;
  final double verticalPadding;
  final bool isBold;
  final String themeId;

  /// 白天模式偏好纸张（跟随系统昼夜切换时，白天自动恢复此纸张）
  final String dayThemeId;

  /// 阅读背景是否跟随系统/应用昼夜模式自动切换
  final bool followSystemTheme;
  final FlipPageMode flipMode;
  final double brightness;
  final bool followSystemBrightness;
  final bool showStatusBar;
  final bool enableReplaceRules;
  final bool paragraphIndent;

  ReaderThemePreset get themePreset => ReaderConstants.themeById(themeId);

  /// 结合系统/应用当前昼夜亮度解析最终阅读纸张主题
  ReaderThemePreset resolveTheme(Brightness brightness) {
    if (followSystemTheme) {
      if (brightness == Brightness.dark) {
        return ReaderConstants.themeById('night_dark');
      }
      final safeDayId =
          dayThemeId == 'night_dark' ? 'warm_parchment' : dayThemeId;
      return ReaderConstants.themeById(safeDayId);
    }
    return ReaderConstants.themeById(themeId);
  }

  ReaderConfig copyWith({
    double? fontSize,
    double? lineHeight,
    double? paragraphSpacing,
    double? horizontalPadding,
    double? verticalPadding,
    bool? isBold,
    String? themeId,
    String? dayThemeId,
    bool? followSystemTheme,
    FlipPageMode? flipMode,
    double? brightness,
    bool? followSystemBrightness,
    bool? showStatusBar,
    bool? enableReplaceRules,
    bool? paragraphIndent,
  }) {
    return ReaderConfig(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      paragraphSpacing: paragraphSpacing ?? this.paragraphSpacing,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      isBold: isBold ?? this.isBold,
      themeId: themeId ?? this.themeId,
      dayThemeId: dayThemeId ?? this.dayThemeId,
      followSystemTheme: followSystemTheme ?? this.followSystemTheme,
      flipMode: flipMode ?? this.flipMode,
      brightness: brightness ?? this.brightness,
      followSystemBrightness:
          followSystemBrightness ?? this.followSystemBrightness,
      showStatusBar: showStatusBar ?? this.showStatusBar,
      enableReplaceRules: enableReplaceRules ?? this.enableReplaceRules,
      paragraphIndent: paragraphIndent ?? this.paragraphIndent,
    );
  }

  Map<String, dynamic> toJson() => {
        'fontSize': fontSize,
        'lineHeight': lineHeight,
        'paragraphSpacing': paragraphSpacing,
        'horizontalPadding': horizontalPadding,
        'verticalPadding': verticalPadding,
        'isBold': isBold,
        'themeId': themeId,
        'dayThemeId': dayThemeId,
        'followSystemTheme': followSystemTheme,
        'flipMode': flipMode.code,
        'brightness': brightness,
        'followSystemBrightness': followSystemBrightness,
        'showStatusBar': showStatusBar,
        'enableReplaceRules': enableReplaceRules,
        'paragraphIndent': paragraphIndent,
      };

  String toJsonString() => jsonEncode(toJson());

  factory ReaderConfig.fromJson(Map<String, dynamic> json) {
    final savedThemeId = (json['themeId'] as String?) ?? 'warm_parchment';
    final savedDayThemeId = (json['dayThemeId'] as String?) ??
        (savedThemeId != 'night_dark' ? savedThemeId : 'warm_parchment');
    return ReaderConfig(
      fontSize: (json['fontSize'] as num?)?.toDouble() ??
          ReaderConstants.defaultFontSize,
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ??
          ReaderConstants.defaultLineHeight,
      paragraphSpacing: (json['paragraphSpacing'] as num?)?.toDouble() ??
          ReaderConstants.defaultParagraphSpacing,
      horizontalPadding: (json['horizontalPadding'] as num?)?.toDouble() ??
          ReaderConstants.defaultHorizontalPadding,
      verticalPadding: (json['verticalPadding'] as num?)?.toDouble() ??
          ReaderConstants.defaultVerticalPadding,
      isBold: (json['isBold'] as bool?) ?? false,
      themeId: savedThemeId,
      dayThemeId: savedDayThemeId,
      followSystemTheme: (json['followSystemTheme'] as bool?) ?? true,
      flipMode: FlipPageMode.fromCode((json['flipMode'] as int?) ?? 0),
      brightness: (json['brightness'] as num?)?.toDouble() ?? 1.0,
      followSystemBrightness:
          (json['followSystemBrightness'] as bool?) ?? true,
      showStatusBar: (json['showStatusBar'] as bool?) ?? false,
      enableReplaceRules: (json['enableReplaceRules'] as bool?) ?? true,
      paragraphIndent: (json['paragraphIndent'] as bool?) ?? true,
    );
  }

  factory ReaderConfig.fromJsonString(String raw) {
    try {
      return ReaderConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ReaderConfig();
    }
  }
}
