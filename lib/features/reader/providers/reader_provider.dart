import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/dao/book_dao.dart';
import '../../../core/database/dao/book_history_dao.dart';
import '../../../core/database/dao/book_source_dao.dart';
import '../../../core/database/dao/replace_rule_dao.dart';
import '../../../core/database/database_providers.dart';
import '../../../data/models/book.dart';
import '../../../data/models/book_chapter.dart';
import '../../../data/models/book_history.dart';
import '../../../data/models/book_source.dart';
import '../../../data/models/reader_config.dart';
import '../../../data/models/replace_rule.dart';
import '../../../data/services/book_source_service.dart';
import '../utils/page_splitter.dart';

/// 阅读器全局排版配置 Notifier
class ReaderConfigNotifier extends StateNotifier<ReaderConfig> {
  ReaderConfigNotifier([SharedPreferences? initialPrefs])
      : super(
          initialPrefs != null
              ? _configFromPrefs(initialPrefs)
              : const ReaderConfig(),
        ) {
    if (initialPrefs == null) {
      _load();
    }
  }

  static ReaderConfig _configFromPrefs(SharedPreferences prefs) {
    final raw = prefs.getString(AppConstants.prefReaderConfig);
    if (raw != null && raw.isNotEmpty) {
      return ReaderConfig.fromJsonString(raw);
    }
    return const ReaderConfig();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      state = _configFromPrefs(prefs);
    }
  }

  Future<void> update(ReaderConfig config) async {
    state = config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefReaderConfig, config.toJsonString());
  }
}

final readerConfigProvider =
    StateNotifierProvider<ReaderConfigNotifier, ReaderConfig>(
  (ref) => ReaderConfigNotifier(ref.watch(sharedPreferencesProvider)),
);

/// 单本书阅读会话状态
class ReaderSessionState {
  const ReaderSessionState({
    this.book,
    this.source,
    this.chapters = const [],
    this.chapterContentMap = const {},
    this.chapterPagesMap = const {},
    this.currentChapterIndex = 0,
    this.currentPageIndex = 0,
    this.isLoading = true,
    this.errorMessage,
    this.replaceRules = const [],
    this.contentAreaSize = Size.zero,
  });

  final Book? book;
  final BookSource? source;
  final List<BookChapter> chapters;
  final Map<int, String> chapterContentMap;
  final Map<int, List<ReaderPageSlice>> chapterPagesMap;
  final int currentChapterIndex;
  final int currentPageIndex;
  final bool isLoading;
  final String? errorMessage;
  final List<ReplaceRule> replaceRules;
  final Size contentAreaSize;

  List<ReaderPageSlice> get currentChapterPages =>
      chapterPagesMap[currentChapterIndex] ?? const [];

  ReaderPageSlice? get currentPage {
    final pages = currentChapterPages;
    if (pages.isEmpty) return null;
    final idx = currentPageIndex.clamp(0, pages.length - 1);
    return pages[idx];
  }

  ReaderPageSlice? get prevPage {
    final pages = currentChapterPages;
    if (currentPageIndex > 0 && currentPageIndex - 1 < pages.length) {
      return pages[currentPageIndex - 1];
    }
    if (currentChapterIndex > 0) {
      final prevChPages = chapterPagesMap[currentChapterIndex - 1];
      if (prevChPages != null && prevChPages.isNotEmpty) {
        return prevChPages.last;
      }
    }
    return null;
  }

  ReaderPageSlice? get nextPage {
    final pages = currentChapterPages;
    if (currentPageIndex + 1 < pages.length) {
      return pages[currentPageIndex + 1];
    }
    if (currentChapterIndex + 1 < chapters.length) {
      final nextChPages = chapterPagesMap[currentChapterIndex + 1];
      if (nextChPages != null && nextChPages.isNotEmpty) {
        return nextChPages.first;
      }
    }
    return null;
  }

  double get totalProgress {
    if (chapters.isEmpty) return 0;
    final pageCount =
        currentChapterPages.isEmpty ? 1 : currentChapterPages.length;
    final chapterFraction = (currentPageIndex + 1) / pageCount;
    return ((currentChapterIndex + chapterFraction) / chapters.length)
        .clamp(0.0, 1.0);
  }

  ReaderSessionState copyWith({
    Book? book,
    BookSource? source,
    List<BookChapter>? chapters,
    Map<int, String>? chapterContentMap,
    Map<int, List<ReaderPageSlice>>? chapterPagesMap,
    int? currentChapterIndex,
    int? currentPageIndex,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<ReplaceRule>? replaceRules,
    Size? contentAreaSize,
  }) {
    return ReaderSessionState(
      book: book ?? this.book,
      source: source ?? this.source,
      chapters: chapters ?? this.chapters,
      chapterContentMap: chapterContentMap ?? this.chapterContentMap,
      chapterPagesMap: chapterPagesMap ?? this.chapterPagesMap,
      currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      replaceRules: replaceRules ?? this.replaceRules,
      contentAreaSize: contentAreaSize ?? this.contentAreaSize,
    );
  }
}

class ReaderSessionNotifier extends StateNotifier<ReaderSessionState> {
  ReaderSessionNotifier({
    required this.bookUrl,
    required this.bookDao,
    required this.bookSourceDao,
    required this.replaceRuleDao,
    required this.bookHistoryDao,
    required this.bookSourceService,
    required this.ref,
  }) : super(const ReaderSessionState());

  final String bookUrl;
  final BookDao bookDao;
  final BookSourceDao bookSourceDao;
  final ReplaceRuleDao replaceRuleDao;
  final BookHistoryDao bookHistoryDao;
  final BookSourceService bookSourceService;
  final Ref ref;

  Future<void> initialize({int? initialChapterIndex}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final book = await bookDao.getBookByUrl(bookUrl);
      if (book == null) {
        state = state.copyWith(isLoading: false, errorMessage: '未找到书籍记录');
        return;
      }

      BookSource? source;
      if (!book.isLocalBook && book.origin.isNotEmpty) {
        source = await bookSourceDao.getByUrl(book.origin);
      }

      var chapters = await bookDao.getChapters(bookUrl);
      if (chapters.isEmpty && !book.isLocalBook && source != null) {
        chapters = await bookSourceService.fetchChapters(book, source);
        if (chapters.isNotEmpty) {
          await bookDao.saveChapters(bookUrl, chapters);
          await bookDao.upsertBook(
            book.copyWith(
              totalChapterNum: chapters.length,
              latestChapterTitle: chapters.last.title,
            ),
          );
        }
      }

      final rules = await replaceRuleDao.getAllRules(onlyEnabled: true);
      final targetChapter = (initialChapterIndex ?? book.durChapterIndex)
          .clamp(0, chapters.isEmpty ? 0 : chapters.length - 1);

      state = state.copyWith(
        book: book,
        source: source,
        chapters: chapters,
        replaceRules: rules,
        currentChapterIndex: targetChapter,
        currentPageIndex: 0,
        isLoading: false,
      );

      if (chapters.isNotEmpty) {
        await _ensureChapterLoaded(targetChapter);
        _repaginateChapter(targetChapter, restoreOffset: book.durChapterPos);
        _preloadNeighbors(targetChapter);
        await _persistProgress();
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: '加载书籍失败：$e');
    }
  }

  /// 视图尺寸或排版配置变更时重新分页（并保留当前阅读字符位置）
  void updateLayoutAndRepaginate(Size contentAreaSize) {
    if (contentAreaSize.width < 100 || contentAreaSize.height < 100) return;
    final currentOffset = state.currentPage?.startCharOffset ??
        state.book?.durChapterPos ??
        0;

    state = state.copyWith(
      contentAreaSize: contentAreaSize,
      chapterPagesMap: const {},
    );

    final idx = state.currentChapterIndex;
    if (state.chapterContentMap.containsKey(idx)) {
      _repaginateChapter(idx, restoreOffset: currentOffset);
    }
    if (idx > 0 && state.chapterContentMap.containsKey(idx - 1)) {
      _repaginateChapter(idx - 1);
    }
    if (idx + 1 < state.chapters.length &&
        state.chapterContentMap.containsKey(idx + 1)) {
      _repaginateChapter(idx + 1);
    }
  }

  Future<void> reloadReplaceRules() async {
    final rules = await replaceRuleDao.getAllRules(onlyEnabled: true);
    state = state.copyWith(
      replaceRules: rules,
      chapterPagesMap: const {},
    );
    final idx = state.currentChapterIndex;
    if (state.chapterContentMap.containsKey(idx)) {
      _repaginateChapter(idx);
      _preloadNeighbors(idx);
    }
  }

  Future<void> _ensureChapterLoaded(int chapterIndex) async {
    if (chapterIndex < 0 || chapterIndex >= state.chapters.length) return;
    if (state.chapterContentMap.containsKey(chapterIndex)) return;

    final ch = state.chapters[chapterIndex];
    String? content = ch.content;

    if (content == null || content.isEmpty) {
      final dbChapter = await bookDao.getChapter(bookUrl, chapterIndex);
      content = dbChapter?.content;
    }

    if ((content == null || content.isEmpty) &&
        state.book != null &&
        !state.book!.isLocalBook &&
        state.source != null) {
      try {
        content =
            await bookSourceService.fetchChapterContent(ch, state.source!);
        if (content.isNotEmpty) {
          await bookDao.cacheChapterContent(bookUrl, chapterIndex, content);
        }
      } catch (e) {
        content = '章节加载失败：$e\n\n请检查网络连接或书源正文规则。';
      }
    }

    final updatedMap = Map<int, String>.from(state.chapterContentMap);
    updatedMap[chapterIndex] = content ?? '（暂无正文内容）';
    state = state.copyWith(chapterContentMap: updatedMap);
  }

  void _repaginateChapter(int chapterIndex, {int? restoreOffset}) {
    if (state.contentAreaSize == Size.zero) return;
    if (chapterIndex < 0 || chapterIndex >= state.chapters.length) return;
    final raw = state.chapterContentMap[chapterIndex];
    if (raw == null) return;

    final config = ref.read(readerConfigProvider);
    final book = state.book;
    final ch = state.chapters[chapterIndex];

    String processedTitle = ch.title;
    String processedContent = raw;

    if (config.enableReplaceRules && book != null) {
      for (final rule in state.replaceRules) {
        if (!rule.matchesScope(bookName: book.bookName, origin: book.origin)) {
          continue;
        }
        if (rule.scopeTitle) processedTitle = rule.apply(processedTitle);
        if (rule.scopeContent) processedContent = rule.apply(processedContent);
      }
    }

    final pages = PageSplitter.splitChapter(
      chapterIndex: chapterIndex,
      chapterTitle: processedTitle,
      rawContent: processedContent,
      contentAreaSize: state.contentAreaSize,
      config: config,
    );

    final pagesMap = Map<int, List<ReaderPageSlice>>.from(state.chapterPagesMap);
    pagesMap[chapterIndex] = pages;

    int nextPageIdx = state.currentPageIndex;
    if (chapterIndex == state.currentChapterIndex) {
      if (restoreOffset != null && restoreOffset > 0) {
        nextPageIdx =
            PageSplitter.findPageIndexByCharOffset(pages, restoreOffset);
      } else {
        nextPageIdx = nextPageIdx.clamp(0, pages.length - 1);
      }
    }

    state = state.copyWith(
      chapterPagesMap: pagesMap,
      currentPageIndex: nextPageIdx,
    );
  }

  void _preloadNeighbors(int chapterIndex) {
    if (chapterIndex > 0) {
      _ensureChapterLoaded(chapterIndex - 1).then((_) {
        if (mounted) _repaginateChapter(chapterIndex - 1);
      });
    }
    if (chapterIndex + 1 < state.chapters.length) {
      _ensureChapterLoaded(chapterIndex + 1).then((_) {
        if (mounted) _repaginateChapter(chapterIndex + 1);
      });
    }
  }

  /// 下一页（同步更新内存分页状态，后台异步落库，杜绝翻页动画结束后的闪页）
  Future<bool> nextPage() async {
    final pages = state.currentChapterPages;
    if (state.currentPageIndex + 1 < pages.length) {
      state = state.copyWith(currentPageIndex: state.currentPageIndex + 1);
      unawaited(_persistProgress());
      return true;
    }
    final nextIdx = state.currentChapterIndex + 1;
    if (nextIdx < state.chapters.length) {
      if (state.chapterContentMap.containsKey(nextIdx)) {
        if (!state.chapterPagesMap.containsKey(nextIdx)) {
          _repaginateChapter(nextIdx);
        }
        state = state.copyWith(
          currentChapterIndex: nextIdx,
          currentPageIndex: 0,
          isLoading: false,
        );
        _preloadNeighbors(nextIdx);
        unawaited(_persistProgress());
        return true;
      }
      await jumpToChapter(nextIdx, pageIndex: 0);
      return true;
    }
    return false;
  }

  /// 上一页（同步更新内存分页状态，支持已预加载章节零闪烁无缝跨章）
  Future<bool> prevPage() async {
    if (state.currentPageIndex > 0) {
      state = state.copyWith(currentPageIndex: state.currentPageIndex - 1);
      unawaited(_persistProgress());
      return true;
    }
    final prevIdx = state.currentChapterIndex - 1;
    if (prevIdx >= 0) {
      if (state.chapterContentMap.containsKey(prevIdx)) {
        if (!state.chapterPagesMap.containsKey(prevIdx)) {
          _repaginateChapter(prevIdx);
        }
        final prevPages = state.chapterPagesMap[prevIdx] ?? const [];
        state = state.copyWith(
          currentChapterIndex: prevIdx,
          currentPageIndex: prevPages.isEmpty ? 0 : prevPages.length - 1,
          isLoading: false,
        );
        _preloadNeighbors(prevIdx);
        unawaited(_persistProgress());
        return true;
      }
      await _ensureChapterLoaded(prevIdx);
      _repaginateChapter(prevIdx);
      final prevPages = state.chapterPagesMap[prevIdx] ?? const [];
      state = state.copyWith(
        currentChapterIndex: prevIdx,
        currentPageIndex: prevPages.isEmpty ? 0 : prevPages.length - 1,
      );
      _preloadNeighbors(prevIdx);
      unawaited(_persistProgress());
      return true;
    }
    return false;
  }

  /// 跳转到指定章节
  Future<void> jumpToChapter(int chapterIndex, {int pageIndex = 0}) async {
    if (state.chapters.isEmpty) return;
    final target = chapterIndex.clamp(0, state.chapters.length - 1);
    final hasCached = state.chapterContentMap.containsKey(target);
    if (!hasCached) {
      state = state.copyWith(isLoading: true);
      await _ensureChapterLoaded(target);
    }
    if (!state.chapterPagesMap.containsKey(target)) {
      _repaginateChapter(target);
    }
    final pages = state.chapterPagesMap[target] ?? const [];
    state = state.copyWith(
      currentChapterIndex: target,
      currentPageIndex: pages.isEmpty ? 0 : pageIndex.clamp(0, pages.length - 1),
      isLoading: false,
    );
    _preloadNeighbors(target);
    unawaited(_persistProgress());
  }

  Future<void> _persistProgress() async {
    final book = state.book;
    if (book == null || state.chapters.isEmpty) return;
    final ch = state.chapters[state.currentChapterIndex];
    final pos = state.currentPage?.startCharOffset ?? 0;

    await bookDao.updateReadingProgress(
      bookUrl: book.bookUrl,
      chapterIndex: state.currentChapterIndex,
      chapterTitle: ch.title,
      chapterPos: pos,
    );

    await bookHistoryDao.recordHistory(
      BookHistory(
        bookName: book.bookName,
        author: book.author,
        bookUrl: book.bookUrl,
        coverUrl: book.displayCover,
        durChapterTime: DateTime.now().millisecondsSinceEpoch,
        durChapterIndex: state.currentChapterIndex,
        durChapterTitle: ch.title,
        bookType: book.bookType,
        originBookId: book.id,
      ),
    );
  }
}

final readerSessionProvider = StateNotifierProvider.autoDispose
    .family<ReaderSessionNotifier, ReaderSessionState, String>((ref, bookUrl) {
  return ReaderSessionNotifier(
    bookUrl: bookUrl,
    bookDao: ref.watch(bookDaoProvider),
    bookSourceDao: ref.watch(bookSourceDaoProvider),
    replaceRuleDao: ref.watch(replaceRuleDaoProvider),
    bookHistoryDao: ref.watch(bookHistoryDaoProvider),
    bookSourceService: ref.watch(bookSourceServiceProvider),
    ref: ref,
  );
});
