import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_flutter/core/theme/app_theme.dart';
import 'package:legado_flutter/data/models/reader_config.dart';
import 'package:legado_flutter/features/reader/utils/page_splitter.dart';

void main() {
  test('主题预设包含 5 套 legado-Harmony 配色', () {
    expect(AppThemes.presets.length, 5);
    expect(AppThemes.presets.first.name, '活力橙');
    final light = AppThemes.buildLightTheme(AppThemes.presets.first);
    final dark = AppThemes.buildDarkTheme(AppThemes.presets.first);
    expect(light.colorScheme.primary, AppThemes.presets.first.mainColor);
    expect(dark.colorScheme.primary, AppThemes.presets.first.mainColor);
  });

  testWidgets('PageSplitter 能正确将长章节切分为多页并保持偏移量映射', (tester) async {
    final longBody = List.generate(
      40,
      (i) => '这是第${i + 1}段测试正文，用于验证 Flutter TextPainter 在移动端视口下的精准分页逻辑。',
    ).join('\n');

    final pages = PageSplitter.splitChapter(
      chapterIndex: 0,
      chapterTitle: '第1章 分页测试',
      rawContent: longBody,
      contentAreaSize: const Size(340, 560),
      config: const ReaderConfig(),
    );

    expect(pages.length, greaterThan(1));
    expect(pages.first.isFirstPageOfChapter, isTrue);
    expect(pages.last.totalPagesInChapter, pages.length);

    final secondPageStart = pages[1].startCharOffset;
    expect(
      PageSplitter.findPageIndexByCharOffset(pages, secondPageStart),
      1,
    );
  });

  test('ReaderConfig 默认跟随系统昼夜自动切换并记忆日间纸张', () {
    const cfg = ReaderConfig(dayThemeId: 'eye_green');
    expect(cfg.followSystemTheme, isTrue);
    expect(cfg.resolveTheme(Brightness.light).id, 'eye_green');
    expect(cfg.resolveTheme(Brightness.dark).id, 'night_dark');

    final manual = cfg.copyWith(
      followSystemTheme: false,
      themeId: 'soft_blue',
    );
    expect(manual.resolveTheme(Brightness.dark).id, 'soft_blue');

    // 旧版 JSON 升级兼容：未包含 followSystemTheme 字段时默认开启跟随系统
    final legacy = ReaderConfig.fromJson(const {'themeId': 'paper_white'});
    expect(legacy.followSystemTheme, isTrue);
    expect(legacy.dayThemeId, 'paper_white');
    expect(legacy.resolveTheme(Brightness.light).id, 'paper_white');
    expect(legacy.resolveTheme(Brightness.dark).id, 'night_dark');
  });
}
