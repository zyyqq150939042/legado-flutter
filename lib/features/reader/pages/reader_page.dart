import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/reader_constants.dart';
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
    _applyImmersiveMode(true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(readerSessionProvider(widget.bookUrl).notifier)
          .initialize(initialChapterIndex: widget.initialChapterIndex);
    });
  }

  @override
  void dispose() {
    _applyImmersiveMode(false);
    _recordReadDuration();
    super.dispose();
  }

  void _applyImmersiveMode(bool immersive) {
    SystemChrome.setEnabledSystemUIMode(
      immersive ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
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
    _applyImmersiveMode(!_showMenu);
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

  void _openCatalog(ReaderSessionState session) {
    setState(() => _showMenu = false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReaderCatalogSheet(
        bookName: session.book?.bookName ?? '目录',
        chapters: session.chapters,
        currentChapterIndex: session.currentChapterIndex,
        onSelectChapter: (idx) {
          ref
              .read(readerSessionProvider(widget.bookUrl).notifier)
              .jumpToChapter(idx);
        },
      ),
    );
  }

  void _openSettings() {
    setState(() => _showMenu = false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final cfg = ref.watch(readerConfigProvider);
          return ReaderSettingsSheet(
            config: cfg,
            onChanged: _updateConfig,
          );
        },
      ),
    );
  }

  void _openPurification() {
    setState(() => _showMenu = false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReplaceRuleSheet(
        onRulesChanged: () {
          ref
              .read(readerSessionProvider(widget.bookUrl).notifier)
              .reloadReplaceRules();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(readerConfigProvider);
    final session = ref.watch(readerSessionProvider(widget.bookUrl));
    final notifier = ref.read(readerSessionProvider(widget.bookUrl).notifier);
    final theme = config.themePreset;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final media = MediaQuery.of(context);
          final contentW =
              (constraints.maxWidth - config.horizontalPadding * 2)
                  .clamp(120.0, 2000.0);
          final contentH = (constraints.maxHeight -
                  media.padding.top -
                  media.padding.bottom -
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
                _buildFlipEngine(session, config, notifier),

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
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                top: _showMenu ? 0 : -110,
                left: 0,
                right: 0,
                child: _buildTopBar(context, session),
              ),

              // 底部控制栏
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                bottom: _showMenu ? 0 : -200,
                left: 0,
                right: 0,
                child: _buildBottomBar(context, session, config, notifier),
              ),

              // 加载指示器
              if (session.isLoading)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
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

  Widget _buildTopBar(BuildContext context, ReaderSessionState session) {
    final cs = Theme.of(context).colorScheme;
    final currentTitle = session.chapters.isNotEmpty
        ? session.chapters[session.currentChapterIndex].title
        : (session.book?.bookName ?? '');

    return Material(
      color: cs.surface.withValues(alpha: 0.96),
      elevation: 4,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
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
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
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
                icon: const Icon(Icons.cleaning_services_outlined),
                onPressed: _openPurification,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    ReaderSessionState session,
    ReaderConfig config,
    ReaderSessionNotifier notifier,
  ) {
    final cs = Theme.of(context).colorScheme;
    final isNight = config.themePreset.isNight;
    final maxChapter = (session.chapters.length - 1).clamp(0, 999999);

    return Material(
      color: cs.surface.withValues(alpha: 0.96),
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
                    onTap: () => _openCatalog(session),
                  ),
                  _BottomAction(
                    icon: Icons.auto_fix_high_outlined,
                    label: '净化',
                    onTap: _openPurification,
                  ),
                  _BottomAction(
                    icon: isNight
                        ? Icons.wb_sunny_outlined
                        : Icons.dark_mode_outlined,
                    label: isNight ? '日间' : '夜间',
                    onTap: () {
                      _updateConfig(
                        config.copyWith(
                          themeId: isNight ? 'warm_parchment' : 'night_dark',
                        ),
                      );
                    },
                  ),
                  _BottomAction(
                    icon: Icons.tune,
                    label: '设置',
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
    required this.onTap,
  });

  final IconData icon;
  final String label;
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
            Icon(icon, size: 22),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(fontSize: 11.5)),
          ],
        ),
      ),
    );
  }
}
