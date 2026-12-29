import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../../core/utils/text_utils.dart';
import '../models/book.dart';
import '../models/book_chapter.dart';

class ParsedLocalBook {
  const ParsedLocalBook({
    required this.book,
    required this.chapters,
  });

  final Book book;
  final List<BookChapter> chapters;
}

/// 本地电子书解析器：支持 TXT 智能编码识别与正则分章 + EPUB 完整解析
class LocalBookParser {
  LocalBookParser._();

  static final RegExp _chapterTitleRegex = RegExp(
    r'^\s*(第[零一二三四五六七八九十百千万两0-9]{1,9}[章节回卷集部篇].*|Chapter\s+\d+.*|序章.*|楔子.*|引子.*|尾声.*|番外.*)$',
    multiLine: true,
    caseSensitive: false,
  );

  static Future<ParsedLocalBook> parseFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('文件不存在：$filePath');
    }
    final bytes = await file.readAsBytes();
    final ext = p.extension(filePath).toLowerCase();
    final fileName = p.basenameWithoutExtension(filePath);

    if (ext == '.epub') {
      return parseEpubBytes(
        bytes: bytes,
        bookUrl: filePath,
        fallbackTitle: fileName,
      );
    }
    return parseTxtBytes(
      bytes: bytes,
      bookUrl: filePath,
      bookName: fileName,
    );
  }

  /// 解析本地 TXT 字节流（纯函数，便于单元测试）
  static ParsedLocalBook parseTxtBytes({
    required Uint8List bytes,
    required String bookUrl,
    required String bookName,
  }) {
    final decoded = TextUtils.decodeBytesSmart(bytes);
    final fullText = decoded.text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final matches = _chapterTitleRegex.allMatches(fullText).toList();

    final chapters = <BookChapter>[];
    if (matches.isEmpty) {
      // 无明显章节标题，按每 4000 字自动切片
      const chunkSize = 4000;
      int index = 0;
      for (int offset = 0; offset < fullText.length; offset += chunkSize) {
        final end = (offset + chunkSize).clamp(0, fullText.length);
        final chunk = fullText.substring(offset, end).trim();
        if (chunk.isEmpty) continue;
        chapters.add(
          BookChapter(
            bookUrl: bookUrl,
            chapterIndex: index,
            title: '第${index + 1}节',
            url: '$bookUrl#$index',
            content: chunk,
          ),
        );
        index++;
      }
    } else {
      int chapterIdx = 0;
      // 保留首章之前的序言内容
      if (matches.first.start > 30) {
        final preface = fullText.substring(0, matches.first.start).trim();
        if (preface.isNotEmpty) {
          chapters.add(
            BookChapter(
              bookUrl: bookUrl,
              chapterIndex: chapterIdx++,
              title: '序言',
              url: '$bookUrl#0',
              content: preface,
            ),
          );
        }
      }

      for (int i = 0; i < matches.length; i++) {
        final current = matches[i];
        final title = current.group(0)!.trim();
        final contentStart = current.end;
        final contentEnd =
            (i + 1 < matches.length) ? matches[i + 1].start : fullText.length;
        final body = fullText.substring(contentStart, contentEnd).trim();
        chapters.add(
          BookChapter(
            bookUrl: bookUrl,
            chapterIndex: chapterIdx,
            title: title,
            url: '$bookUrl#$chapterIdx',
            content: body.isEmpty ? title : body,
          ),
        );
        chapterIdx++;
      }
    }

    if (chapters.isEmpty) {
      chapters.add(
        BookChapter(
          bookUrl: bookUrl,
          chapterIndex: 0,
          title: '正文',
          url: '$bookUrl#0',
          content: fullText.trim(),
        ),
      );
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final book = Book(
      bookUrl: bookUrl,
      origin: 'local',
      originName: '本地 TXT',
      bookName: bookName,
      author: '本地导入',
      charset: decoded.charset,
      bookGroup: 2,
      latestChapterTitle: chapters.last.title,
      latestChapterTime: now,
      totalChapterNum: chapters.length,
      durChapterTitle: chapters.first.title,
      durChapterIndex: 0,
      durChapterTime: now,
      wordCount: TextUtils.formatWordCount(fullText.length),
      isLocalBook: true,
      isJoin: true,
      createTime: now,
      updateTime: now,
    );

    return ParsedLocalBook(book: book, chapters: chapters);
  }

  /// 解析本地 EPUB 字节流
  static ParsedLocalBook parseEpubBytes({
    required Uint8List bytes,
    required String bookUrl,
    required String fallbackTitle,
  }) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final fileMap = <String, ArchiveFile>{};
    for (final file in archive) {
      if (file.isFile) {
        fileMap[file.name.replaceAll('\\', '/')] = file;
      }
    }

    // 1. 定位 OPF 路径
    String opfPath = '';
    final containerFile = fileMap['META-INF/container.xml'];
    if (containerFile != null) {
      final containerXml = XmlDocument.parse(
        TextUtils.decodeBytesSmart(
          Uint8List.fromList(containerFile.content as List<int>),
        ).text,
      );
      final rootfile = _firstOrNull(containerXml.findAllElements('rootfile'));
      opfPath = rootfile?.getAttribute('full-path') ?? '';
    }
    if (opfPath.isEmpty) {
      opfPath = fileMap.keys.firstWhere(
        (k) => k.toLowerCase().endsWith('.opf'),
        orElse: () => '',
      );
    }

    String title = fallbackTitle;
    String author = '未知作者';
    String intro = '';
    final chapters = <BookChapter>[];

    if (opfPath.isNotEmpty && fileMap.containsKey(opfPath)) {
      final opfDir = p.posix.dirname(opfPath);
      final opfText = TextUtils.decodeBytesSmart(
        Uint8List.fromList(fileMap[opfPath]!.content as List<int>),
      ).text;
      final opfDoc = XmlDocument.parse(opfText);

      final dcTitle = _firstOrNull(
        opfDoc.findAllElements('title', namespace: '*'),
      )?.innerText.trim();
      if (dcTitle != null && dcTitle.isNotEmpty) title = dcTitle;

      final dcCreator = _firstOrNull(
        opfDoc.findAllElements('creator', namespace: '*'),
      )?.innerText.trim();
      if (dcCreator != null && dcCreator.isNotEmpty) author = dcCreator;

      final dcDesc = _firstOrNull(
        opfDoc.findAllElements('description', namespace: '*'),
      )?.innerText.trim();
      if (dcDesc != null && dcDesc.isNotEmpty) intro = dcDesc;

      // manifest id -> href
      final manifest = <String, String>{};
      for (final item in opfDoc.findAllElements('item')) {
        final id = item.getAttribute('id');
        final href = item.getAttribute('href');
        if (id != null && href != null) {
          manifest[id] = opfDir == '.' ? href : p.posix.normalize('$opfDir/$href');
        }
      }

      // 尝试从 toc.ncx 提取章节标题映射
      final hrefTitleMap = <String, String>{};
      final ncxPath = manifest.values.firstWhere(
        (v) => v.toLowerCase().endsWith('.ncx'),
        orElse: () => '',
      );
      if (ncxPath.isNotEmpty && fileMap.containsKey(ncxPath)) {
        try {
          final ncxDir = p.posix.dirname(ncxPath);
          final ncxDoc = XmlDocument.parse(
            TextUtils.decodeBytesSmart(
              Uint8List.fromList(fileMap[ncxPath]!.content as List<int>),
            ).text,
          );
          for (final navPoint in ncxDoc.findAllElements('navPoint')) {
            final label = _firstOrNull(navPoint.findAllElements('text'))
                ?.innerText
                .trim();
            final src = _firstOrNull(navPoint.findAllElements('content'))
                ?.getAttribute('src');
            if (label != null && label.isNotEmpty && src != null) {
              final cleanSrc = src.split('#').first;
              final fullSrc = ncxDir == '.'
                  ? cleanSrc
                  : p.posix.normalize('$ncxDir/$cleanSrc');
              hrefTitleMap.putIfAbsent(fullSrc, () => label);
            }
          }
        } catch (_) {}
      }

      // 按 spine 顺序读取章节
      int chapterIdx = 0;
      for (final itemRef in opfDoc.findAllElements('itemref')) {
        final idref = itemRef.getAttribute('idref');
        final entryPath = idref != null ? manifest[idref] : null;
        if (entryPath == null || !fileMap.containsKey(entryPath)) continue;

        final htmlRaw = TextUtils.decodeBytesSmart(
          Uint8List.fromList(fileMap[entryPath]!.content as List<int>),
        ).text;
        final doc = html_parser.parse(htmlRaw);
        final bodyText = _extractCleanEpubText(doc.body?.innerHtml ?? htmlRaw);
        if (bodyText.trim().isEmpty) continue;

        final heading = doc.querySelector('h1, h2, h3, title')?.text.trim();
        final chTitle = hrefTitleMap[entryPath] ??
            (heading != null && heading.isNotEmpty
                ? heading
                : '第${chapterIdx + 1}章');

        chapters.add(
          BookChapter(
            bookUrl: bookUrl,
            chapterIndex: chapterIdx,
            title: chTitle,
            url: '$bookUrl#$entryPath',
            content: bodyText,
          ),
        );
        chapterIdx++;
      }
    }

    if (chapters.isEmpty) {
      throw Exception('无法解析该 EPUB 文件的章节内容');
    }

    final totalChars = chapters.fold<int>(
      0,
      (sum, c) => sum + (c.content?.length ?? 0),
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    final book = Book(
      bookUrl: bookUrl,
      origin: 'local',
      originName: '本地 EPUB',
      bookName: title,
      author: author,
      intro: intro,
      bookGroup: 2,
      latestChapterTitle: chapters.last.title,
      latestChapterTime: now,
      totalChapterNum: chapters.length,
      durChapterTitle: chapters.first.title,
      durChapterIndex: 0,
      durChapterTime: now,
      wordCount: TextUtils.formatWordCount(totalChars),
      isLocalBook: true,
      isJoin: true,
      createTime: now,
      updateTime: now,
    );

    return ParsedLocalBook(book: book, chapters: chapters);
  }

  static T? _firstOrNull<T>(Iterable<T> items) {
    final it = items.iterator;
    return it.moveNext() ? it.current : null;
  }

  static String _extractCleanEpubText(String htmlStr) {
    final withBreaks = htmlStr
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</div\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</h[1-6]\s*>', caseSensitive: false), '\n');
    final fragment = html_parser.parseFragment(withBreaks);
    return (fragment.text ?? '')
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join('\n');
  }
}
