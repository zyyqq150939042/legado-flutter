import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/http_client.dart';
import '../models/book.dart';
import '../models/book_chapter.dart';
import '../models/book_source.dart';
import 'rule_analyzer.dart';

/// 书源执行引擎（负责搜索、发现、详情、目录、正文抓取及书源调试）
class BookSourceService {
  BookSourceService(this._http);
  final LegadoHttpClient _http;

  /// 执行网络请求，兼容 Legado URL 规则格式：
  /// `https://example.com/search?q={{key}}&page={{page}}`
  /// 或 `https://example.com/search,{"method":"POST","body":"key={{key}}","headers":{...}}`
  Future<({String body, String resolvedUrl})> _requestByRuleUrl({
    required String rawUrl,
    required BookSource source,
    String key = '',
    int page = 1,
  }) async {
    String urlPart = rawUrl.trim();
    Map<String, dynamic> options = {};

    // 检查 Legado `,{"method":...}` 选项尾巴
    final optIdx = urlPart.indexOf(',{');
    if (optIdx != -1) {
      final jsonPart = urlPart.substring(optIdx + 1).trim();
      urlPart = urlPart.substring(0, optIdx).trim();
      try {
        final decoded = jsonDecode(jsonPart);
        if (decoded is Map<String, dynamic>) {
          options = decoded;
        }
      } catch (_) {}
    }

    urlPart = urlPart
        .replaceAll('{{key}}', Uri.encodeQueryComponent(key))
        .replaceAll('{{page}}', page.toString());

    final resolvedUrl = RuleAnalyzer.resolveUrl(source.bookSourceUrl, urlPart);

    final headers = <String, dynamic>{
      ...?LegadoHttpClient.parseHeaderString(source.header),
      if (options['headers'] is Map)
        ...Map<String, dynamic>.from(options['headers'] as Map),
    };

    final method = (options['method'] ?? 'GET').toString().toUpperCase();
    final charset = options['charset']?.toString();

    if (method == 'POST') {
      final rawBody = (options['body'] ?? '')
          .toString()
          .replaceAll('{{key}}', Uri.encodeQueryComponent(key))
          .replaceAll('{{page}}', page.toString());
      final text = await _http.postText(
        resolvedUrl,
        data: rawBody,
        headers: headers,
        forceCharset: charset,
      );
      return (body: text, resolvedUrl: resolvedUrl);
    }

    final text = await _http.getText(
      resolvedUrl,
      headers: headers,
      forceCharset: charset,
    );
    return (body: text, resolvedUrl: resolvedUrl);
  }

  /// 使用单个书源搜索书籍
  Future<List<Book>> searchBooks(
    BookSource source,
    String keyword, {
    int page = 1,
  }) async {
    if (source.searchUrl.trim().isEmpty || source.ruleSearch == null) {
      return const [];
    }
    final res = await _requestByRuleUrl(
      rawUrl: source.searchUrl,
      source: source,
      key: keyword,
      page: page,
    );
    return _parseBookList(
      body: res.body,
      baseUrl: res.resolvedUrl,
      source: source,
      bookListRule: source.ruleSearch!.bookList,
      nameRule: source.ruleSearch!.name,
      authorRule: source.ruleSearch!.author,
      introRule: source.ruleSearch!.intro,
      kindRule: source.ruleSearch!.kind,
      lastChapterRule: source.ruleSearch!.lastChapter,
      bookUrlRule: source.ruleSearch!.bookUrl,
      coverUrlRule: source.ruleSearch!.coverUrl,
      wordCountRule: source.ruleSearch!.wordCount,
    );
  }

  /// 抓取书源发现频道书籍列表
  Future<List<Book>> fetchExploreBooks(
    BookSource source,
    String exploreUrl, {
    int page = 1,
  }) async {
    if (exploreUrl.trim().isEmpty) return const [];
    final rule = source.ruleExplore;
    final fallbackSearch = source.ruleSearch;
    final res = await _requestByRuleUrl(
      rawUrl: exploreUrl,
      source: source,
      page: page,
    );
    return _parseBookList(
      body: res.body,
      baseUrl: res.resolvedUrl,
      source: source,
      bookListRule: rule?.bookList ?? fallbackSearch?.bookList,
      nameRule: rule?.name ?? fallbackSearch?.name,
      authorRule: rule?.author ?? fallbackSearch?.author,
      introRule: rule?.intro ?? fallbackSearch?.intro,
      kindRule: rule?.kind ?? fallbackSearch?.kind,
      lastChapterRule: rule?.lastChapter ?? fallbackSearch?.lastChapter,
      bookUrlRule: rule?.bookUrl ?? fallbackSearch?.bookUrl,
      coverUrlRule: rule?.coverUrl ?? fallbackSearch?.coverUrl,
      wordCountRule: rule?.wordCount ?? fallbackSearch?.wordCount,
    );
  }

  List<Book> _parseBookList({
    required String body,
    required String baseUrl,
    required BookSource source,
    String? bookListRule,
    String? nameRule,
    String? authorRule,
    String? introRule,
    String? kindRule,
    String? lastChapterRule,
    String? bookUrlRule,
    String? coverUrlRule,
    String? wordCountRule,
  }) {
    final analyzer = RuleAnalyzer(content: body, baseUrl: baseUrl);
    final items = analyzer.getElements(bookListRule);
    final books = <Book>[];

    for (final item in items) {
      final name = item.getString(nameRule);
      final bookUrl = item.getString(bookUrlRule, isUrl: true);
      if (name.isEmpty || bookUrl.isEmpty) continue;
      books.add(
        Book(
          bookUrl: bookUrl,
          origin: source.bookSourceUrl,
          originName: source.bookSourceName,
          bookName: name,
          author: item.getString(authorRule).isEmpty
              ? '未知作者'
              : item.getString(authorRule),
          intro: item.getString(introRule),
          kind: item.getString(kindRule),
          latestChapterTitle: item.getString(lastChapterRule),
          coverUrl: item.getString(coverUrlRule, isUrl: true),
          wordCount: item.getString(wordCountRule),
          bookType: source.bookSourceType,
          isJoin: false,
          isLocalBook: false,
        ),
      );
    }
    return books;
  }

  /// 获取书籍详情页补全信息
  Future<Book> fetchBookInfo(Book book, BookSource source) async {
    final res = await _requestByRuleUrl(rawUrl: book.bookUrl, source: source);
    final infoRule = source.ruleBookInfo;
    if (infoRule == null) {
      return book.copyWith(tocUrl: book.tocUrl.isEmpty ? res.resolvedUrl : book.tocUrl);
    }

    final analyzer = RuleAnalyzer(content: res.body, baseUrl: res.resolvedUrl);
    final name = analyzer.getString(infoRule.name);
    final author = analyzer.getString(infoRule.author);
    final intro = analyzer.getString(infoRule.intro);
    final kind = analyzer.getString(infoRule.kind);
    final lastChapter = analyzer.getString(infoRule.lastChapter);
    final cover = analyzer.getString(infoRule.coverUrl, isUrl: true);
    final tocUrl = analyzer.getString(infoRule.tocUrl, isUrl: true);
    final wordCount = analyzer.getString(infoRule.wordCount);

    return book.copyWith(
      bookName: name.isNotEmpty ? name : book.bookName,
      author: author.isNotEmpty ? author : book.author,
      intro: intro.isNotEmpty ? intro : book.intro,
      kind: kind.isNotEmpty ? kind : book.kind,
      latestChapterTitle:
          lastChapter.isNotEmpty ? lastChapter : book.latestChapterTitle,
      coverUrl: cover.isNotEmpty ? cover : book.coverUrl,
      tocUrl: tocUrl.isNotEmpty ? tocUrl : res.resolvedUrl,
      wordCount: wordCount.isNotEmpty ? wordCount : book.wordCount,
    );
  }

  /// 获取章节目录
  Future<List<BookChapter>> fetchChapters(Book book, BookSource source) async {
    final tocRule = source.ruleToc;
    if (tocRule == null) return const [];

    final targetUrl = book.tocUrl.isNotEmpty ? book.tocUrl : book.bookUrl;
    final res = await _requestByRuleUrl(rawUrl: targetUrl, source: source);
    final analyzer = RuleAnalyzer(content: res.body, baseUrl: res.resolvedUrl);
    final items = analyzer.getElements(tocRule.chapterList);

    final chapters = <BookChapter>[];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final title = item.getString(tocRule.chapterName);
      final url = item.getString(tocRule.chapterUrl, isUrl: true);
      if (title.isEmpty) continue;
      chapters.add(
        BookChapter(
          bookUrl: book.bookUrl,
          chapterIndex: chapters.length,
          title: title,
          url: url.isNotEmpty ? url : res.resolvedUrl,
          updateTime: item.getString(tocRule.updateTime),
        ),
      );
    }
    return chapters;
  }

  /// 获取单章正文内容
  Future<String> fetchChapterContent(
    BookChapter chapter,
    BookSource source,
  ) async {
    final contentRule = source.ruleContent;
    if (contentRule == null) return '';

    final res = await _requestByRuleUrl(rawUrl: chapter.url, source: source);
    final analyzer = RuleAnalyzer(content: res.body, baseUrl: res.resolvedUrl);
    String content = analyzer.getString(contentRule.content);

    final replaceRegex = contentRule.replaceRegex?.trim() ?? '';
    if (replaceRegex.isNotEmpty && content.isNotEmpty) {
      if (replaceRegex.contains('##')) {
        final parts = replaceRegex.split('##');
        final pattern = parts.length > 1 ? parts[1] : parts[0];
        final replacement = parts.length > 2 ? parts[2] : '';
        try {
          content = content.replaceAll(
            RegExp(pattern, multiLine: true),
            replacement,
          );
        } catch (_) {}
      } else {
        try {
          content = content.replaceAll(RegExp(replaceRegex, multiLine: true), '');
        } catch (_) {}
      }
    }
    return content.trim();
  }

  /// 从 JSON 字符串解析书源列表（兼容单对象或数组）
  static List<BookSource> parseSourcesFromJsonString(String rawJson) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) return const [];
    final decoded = jsonDecode(trimmed);
    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BookSource.fromJson)
          .where((s) => s.bookSourceUrl.isNotEmpty && s.bookSourceName.isNotEmpty)
          .toList();
    }
    if (decoded is Map<String, dynamic>) {
      final src = BookSource.fromJson(decoded);
      if (src.bookSourceUrl.isNotEmpty && src.bookSourceName.isNotEmpty) {
        return [src];
      }
    }
    return const [];
  }

  /// 从网络 URL 拉取 JSON 书源
  Future<List<BookSource>> importSourcesFromUrl(String url) async {
    final raw = await _http.getText(url.trim());
    return parseSourcesFromJsonString(raw);
  }

  /// 书源全链路调试（搜索 -> 详情 -> 目录 -> 首章正文）
  Stream<String> debugSource(BookSource source, String keyword) async* {
    yield '▶ 开始调试书源：${source.bookSourceName} (${source.bookSourceUrl})';
    yield '▶ 搜索关键词：$keyword';
    try {
      final books = await searchBooks(source, keyword);
      yield '✓ 搜索完成，共匹配 ${books.length} 本书';
      if (books.isEmpty) {
        yield '⚠ 搜索结果为空，请检查 searchUrl 或 ruleSearch 规则';
        return;
      }
      final first = books.first;
      yield '  - 首条结果：《${first.bookName}》 / ${first.author}';
      yield '  - 书籍地址：${first.bookUrl}';

      yield '▶ 正在获取书籍详情...';
      final detailed = await fetchBookInfo(first, source);
      yield '✓ 详情解析成功，目录地址：${detailed.tocUrl}';
      if (detailed.intro.isNotEmpty) {
        final preview = detailed.intro.length > 80
            ? '${detailed.intro.substring(0, 80)}...'
            : detailed.intro;
        yield '  - 简介：$preview';
      }

      yield '▶ 正在获取章节目录...';
      final chapters = await fetchChapters(detailed, source);
      yield '✓ 目录解析完成，共 ${chapters.length} 章';
      if (chapters.isEmpty) {
        yield '⚠ 未解析到章节，请检查 ruleToc 规则';
        return;
      }
      yield '  - 首章：${chapters.first.title} (${chapters.first.url})';

      yield '▶ 正在获取首章正文...';
      final content = await fetchChapterContent(chapters.first, source);
      yield '✓ 正文解析完成，字数：${content.length}';
      if (content.isNotEmpty) {
        final sample =
            content.length > 150 ? '${content.substring(0, 150)}...' : content;
        yield '  - 正文预览：\n$sample';
      }
      yield '🎉 书源调试全链路通过！';
    } catch (e) {
      yield '✗ 调试异常：$e';
    }
  }
}

final bookSourceServiceProvider = Provider<BookSourceService>(
  (ref) => BookSourceService(ref.watch(httpClientProvider)),
);
