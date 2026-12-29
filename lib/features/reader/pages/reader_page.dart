import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/reader_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../data/models/reader_config.dart';
import '../providers/reader_provider.dart';
import '../widgets/cover_flip_view.dart';
import '../widgets/reader_catalog_sheet.dart';
import '../widgets/reader_settings_sheet.dart';
import '../widgets/replace_rule_sheet.dart';
import '../widgets/simulate_curl_view.dart';
import '../widgets/slide_flip_view.dart';
import '../widgets/up_down_flip_view.dart';

/// 沉浸式阅读页面（对标 legado-Harmony ReaderPage3.ets + readerLibrary）
class ReaderPage extends ConsumerStatefulWidget {
  const ReaderPage({
    super.key,
    required this.bookUrl,
    this.initialChapterIndex,
  });

  final String bookUrl;
  final int? initialChapterIndex;

  @override
  ConsumerState<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends ConsumerState<ReaderPage> {
  bool _showMenu = false;
  Size _lastLayoutSize = Size.zero;
  DateTime? _enterTime;

  @override
  void initState() {
    super.initState();
    _enterTime = DateTime.now();
    // 始终保持 edgeToEdge，避免点击呼出菜单时系统栏反复伸缩引发视口高度跳动与整书重排闪烁
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(readerSessionProvider(widget.bookUrl).notifier)
          .initialize(initialChapterIndex: widget.initialChapterIndex);
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _recordReadDuration();
    super.dispose();
  }

  Future<void> _recordReadDuration() async {
    if (_enterTime == null) return;
    final seconds = DateTime.now().difference(_enterTime!).inSeconds;
    if (seconds <= 1) return;
    final prefs = await SharedPreferences.getInstance();
    final prev = prefs.getInt(AppConstants.prefTotalReadSeconds) ?? 0;
    await prefs.setInt(AppConstants.prefTotalReadSeconds, prev + seconds);
  }

  void _toggleMenu() {
    setState(() => _showMenu = !_showMenu);
  }

  void _updateConfig(ReaderConfig newConfig) {
    ref.read(readerConfigProvider.notifier).update(newConfig);
    if (_lastLayoutSize != Size.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(readerSessionProvider(widget.bookUrl).notifier)
            .updateLayoutAndRepaginate(_lastLayoutSize);
      });
    }
  }

  ThemeData _buildReaderUiTheme(ReaderThemePreset preset) {
    final appPreset = ref.read(appThemeProvider).activePreset;
    return preset.isNight
        ? AppThemes.buildDarkTheme(appPreset)
        : AppThemes.buildLightTheme(appPreset);
  }

  void _openCatalog(ReaderSessionState session, ReaderThemePreset preset) {
    setState(() => _showMenu = false);
    final uiTheme = _buildReaderUiTheme(preset);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: uiTheme.bottomSheetTheme.modalBackgroundColor,
      builder: (_) => Theme(
        data: uiTheme,
        child: ReaderCatalogSheet(
          bookName: session.book?.bookName ?? '目录',
          chapters: session.chapters,
          currentChapterIndex: session.currentChapterIndex,
          onSelectChapter: (idx) {
            ref
                .read(readerSessionProvider(widget.bookUrl).notifier)
                .jumpToChapter(idx);
          },
        ),
      ),
    );
  }

  void _openSettings() {
    setState(() => _showMenu = false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Consumer(
        builder: (sheetContext, ref, _) {
          final cfg = ref.watch(readerConfigProvider);
          final appTheme = ref.watch(appThemeProvider);
          final liveBrightness = switch (appTheme.themeMode) {
            ThemeMode.dark => Brightness.dark,
            ThemeMode.light => Brightness.light,
            ThemeMode.system => MediaQuery.platformBrightnessOf(sheetContext),
          };
          final resolved = cfg.resolveTheme(liveBrightness);
          final uiTheme = resolved.isNight
              ? AppThemes.buildDarkTheme(appTheme.activePreset)
              : AppThemes.buildLightTheme(appTheme.activePreset);
          return Theme(
            data: uiTheme,
            child: Material(
              color: uiTheme.bottomSheetTheme.modalBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: ReaderSettingsSheet(
                config: cfg,
                effectiveBrightness: liveBrightness,
                onChanged: _updateConfig,
              ),
            ),
          );
        },
      ),
    );
  }

  void _openPurification(ReaderThemePreset preset) {
    setState(() => _showMenu = false);
    final uiTheme = _buildReaderUiTheme(preset);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: uiTheme.bottomSheetTheme.modalBackgroundColor,
      builder: (_) => Theme(
        data: uiTheme,
        child: ReplaceRuleSheet(
          onRulesChanged: () {
            ref
                .read(readerSessionProvider(widget.bookUrl).notifier)
                .reloadReplaceRules();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outerBrightness = Theme.of(context).brightness;
    final config = ref.watch(readerConfigProvider);
    final session = ref.watch(readerSessionProvider(widget.bookUrl));
    final notifier = ref.read(readerSessionProvider(widget.bookUrl).notifier);
    final appPreset = ref.watch(appThemeProvider).activePreset;
    final theme = config.resolveTheme(outerBrightness);
    final effectiveConfig = config.copyWith(themeId: theme.id);
    final readerUiTheme = theme.isNight
        ? AppThemes.buildDarkTheme(appPreset)
        : AppThemes.buildLightTheme(appPreset);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          theme.isNight ? Brightness.light : Brightness.dark,
      statusBarBrightness: theme.isNight ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          theme.isNight ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Theme(
        data: readerUiTheme,
        child: Scaffold(
          backgroundColor: theme.backgroundColor,
          body: LayoutBuilder(
            builder: (context, constraints) {
              // 使用稳定的 viewPadding，避免状态栏/键盘变化时触发整书重分页闪烁
              final viewPadding = MediaQuery.viewPaddingOf(context);
              final contentW =
                  (constraints.maxWidth - config.horizontalPadding * 2)
                      .clamp(120.0, 2000.0);
              final contentH = (constraints.maxHeight -
                      viewPadding.top -
                      viewPadding.bottom -
                      config.verticalPadding -
                      64)
                  .clamp(160.0, 4000.0);
              final nextSize = Size(contentW, contentH);

              if ((nextSize.width - _lastLayoutSize.width).abs() > 1 ||
                  (nextSize.height - _lastLayoutSize.height).abs() > 1) {
                _lastLayoutSize = nextSize;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  notifier.updateLayoutAndRepaginate(nextSize);
                });
              }

              return Stack(
                children: [
                  // 核心阅读器内容区（按翻页模式动态路由到 4 种翻页视图）
                  if (session.errorMessage != null)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              session.errorMessage!,
                              style: TextStyle(color: theme.textColor),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () => notifier.initialize(),
                              child: const Text('重试加载'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    _buildFlipEngine(session, effectiveConfig, notifier),

                  // 软件亮度遮罩（当未跟随系统亮度时平滑降低亮度）
                  if (!config.followSystemBrightness && config.brightness < 1.0)
                    IgnorePointer(
                      child: Container(
                        color: Colors.black.withValues(
                          alpha: (1.0 - config.brightness).clamp(0.0, 0.72),
                        ),
                      ),
                    ),

                  // 顶部菜单栏
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    top: _showMenu ? 0 : -(viewPadding.top + 80),
                    left: 0,
                    right: 0,
                    child: _buildTopBar(readerUiTheme, session, theme),
                  ),

                  // 底部控制栏
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    bottom: _showMenu ? 0 : -(viewPadding.bottom + 180),
                    left: 0,
                    right: 0,
                    child: _buildBottomBar(
                      readerUiTheme,
                      session,
                      config,
                      theme,
                      notifier,
                    ),
                  ),

                  // 加载指示器
                  if (session.isLoading)
                    const Center(child: CircularProgressIndicator()),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFlipEngine(
    ReaderSessionState session,
    ReaderConfig config,
    ReaderSessionNotifier notifier,
  ) {
    final bookName = session.book?.bookName ?? '';
    switch (config.flipMode) {
      case FlipPageMode.cover:
        return CoverFlipView(
          currentPage: session.currentPage,
          prevPage: session.prevPage,
          nextPage: session.nextPage,
          config: config,
          totalProgress: session.totalProgress,
          bookName: bookName,
          onNextPage: notifier.nextPage,
          onPrevPage: notifier.prevPage,
          onCenterTap: _toggleMenu,
        );
      case FlipPageMode.slide:
        return SlideFlipView(
          currentPage: session.currentPage,
          prevPage: session.prevPage,
          nextPage: session.nextPage,
          config: config,
          totalProgress: session.totalProgress,
          bookName: bookName,
          onNextPage: notifier.nextPage,
          onPrevPage: notifier.prevPage,
          onCenterTap: _toggleMenu,
        );
      case FlipPageMode.simulate:
        return SimulateCurlView(
          currentPage: session.currentPage,
          prevPage: session.prevPage,
          nextPage: session.nextPage,
          config: config,
          totalProgress: session.totalProgress,
          bookName: bookName,
          onNextPage: notifier.nextPage,
          onPrevPage: notifier.prevPage,
          onCenterTap: _toggleMenu,
        );
      case FlipPageMode.scroll:
        final currentCh = session.chapters.isNotEmpty
            ? session.chapters[session.currentChapterIndex]
            : null;
        return UpDownFlipView(
          chapterTitle: currentCh?.title ?? '',
          rawContent:
              session.chapterContentMap[session.currentChapterIndex] ?? '',
          config: config,
          hasPrevChapter: session.currentChapterIndex > 0,
          hasNextChapter:
              session.currentChapterIndex + 1 < session.chapters.length,
          onPrevChapter: () =>
              notifier.jumpToChapter(session.currentChapterIndex - 1),
          onNextChapter: () =>
              notifier.jumpToChapter(session.currentChapterIndex + 1),
          onCenterTap: _toggleMenu,
        );
    }
  }

  Widget _buildTopBar(
    ThemeData uiTheme,
    ReaderSessionState session,
    ReaderThemePreset preset,
  ) {
    final cs = uiTheme.colorScheme;
    final currentTitle = session.chapters.isNotEmpty
        ? session.chapters[session.currentChapterIndex].title
        : (session.book?.bookName ?? '');

    return Material(
      color: cs.surface.withValues(alpha: 0.97),
      elevation: 4,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: cs.onSurface),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.book?.bookName ?? '阅读',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      currentTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '替换净化',
                icon: Icon(
                  Icons.cleaning_services_outlined,
                  color: cs.onSurface,
                ),
                onPressed: () => _openPurification(preset),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    ThemeData uiTheme,
    ReaderSessionState session,
    ReaderConfig config,
    ReaderThemePreset activeTheme,
    ReaderSessionNotifier notifier,
  ) {
    final cs = uiTheme.colorScheme;
    final isNight = activeTheme.isNight;
    final maxChapter = (session.chapters.length - 1).clamp(0, 999999);

    return Material(
      color: cs.surface.withValues(alpha: 0.97),
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 章节进度条
              Row(
                children: [
                  TextButton(
                    onPressed: session.currentChapterIndex > 0
                        ? () => notifier
                            .jumpToChapter(session.currentChapterIndex - 1)
                        : null,
                    child: const Text('上一章'),
                  ),
                  Expanded(
                    child: Slider(
                      value: session.currentChapterIndex
                          .toDouble()
                          .clamp(0, maxChapter.toDouble()),
                      min: 0,
                      max: maxChapter == 0 ? 1 : maxChapter.toDouble(),
                      onChanged: maxChapter == 0
                          ? null
                          : (v) => notifier.jumpToChapter(v.round()),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        session.currentChapterIndex + 1 < session.chapters.length
                            ? () => notifier
                                .jumpToChapter(session.currentChapterIndex + 1)
                            : null,
                    child: const Text('下一章'),
                  ),
                ],
              ),

              // 功能入口栏（目录 / 净化 / 日夜间切换 / 排版设置）
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomAction(
                    icon: Icons.format_list_bulleted,
                    label: '目录',
                    color: cs.onSurface,
                    onTap: () => _openCatalog(session, activeTheme),
                  ),
                  _BottomAction(
                    icon: Icons.auto_fix_high_outlined,
                    label: '净化',
                    color: cs.onSurface,
                    onTap: () => _openPurification(activeTheme),
                  ),
                  _BottomAction(
                    icon: isNight
                        ? Icons.wb_sunny_outlined
                        : Icons.dark_mode_outlined,
                    label: isNight ? '日间' : '夜间',
                    color: cs.onSurface,
                    onTap: () {
                      if (isNight) {
                        final nextDay = config.dayThemeId == 'night_dark'
                            ? 'warm_parchment'
                            : config.dayThemeId;
                        _updateConfig(
                          config.copyWith(
                            followSystemTheme: false,
                            themeId: nextDay,
                          ),
                        );
                      } else {
                        _updateConfig(
                          config.copyWith(
                            followSystemTheme: false,
                            dayThemeId: activeTheme.id,
                            themeId: 'night_dark',
                          ),
                        );
                      }
                    },
                  ),
                  _BottomAction(
                    icon: Icons.tune,
                    label: '设置',
                    color: cs.onSurface,
                    onTap: _openSettings,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 11.5, color: color)),
          ],
        ),
      ),
    );
  }
}
