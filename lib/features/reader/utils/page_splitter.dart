import 'package:flutter/painting.dart';

import '../../../core/utils/text_utils.dart';
import '../../../data/models/reader_config.dart';

/// 单页分页切片（对齐 readerLibrary ReaderChapterPageItem）
class ReaderPageSlice {
  const ReaderPageSlice({
    required this.chapterIndex,
    required this.chapterTitle,
    required this.pageIndex,
    required this.totalPagesInChapter,
    required this.startCharOffset,
    required this.endCharOffset,
    required this.paragraphs,
    required this.isFirstPageOfChapter,
  });

  final int chapterIndex;
  final String chapterTitle;
  final int pageIndex;
  final int totalPagesInChapter;
  final int startCharOffset;
  final int endCharOffset;
  final List<String> paragraphs;
  final bool isFirstPageOfChapter;

  ReaderPageSlice copyWithTotal(int total) => ReaderPageSlice(
        chapterIndex: chapterIndex,
        chapterTitle: chapterTitle,
        pageIndex: pageIndex,
        totalPagesInChapter: total,
        startCharOffset: startCharOffset,
        endCharOffset: endCharOffset,
        paragraphs: paragraphs,
        isFirstPageOfChapter: isFirstPageOfChapter,
      );
}

/// 基于 Flutter TextPainter 的精准章节分页引擎（对标 NovelContentParseHelper.ets）
class PageSplitter {
  PageSplitter._();

  static List<ReaderPageSlice> splitChapter({
    required int chapterIndex,
    required String chapterTitle,
    required String rawContent,
    required Size contentAreaSize,
    required ReaderConfig config,
  }) {
    final maxWidth = contentAreaSize.width.clamp(120.0, 2000.0);
    final maxHeight = contentAreaSize.height.clamp(160.0, 4000.0);

    final formatted = TextUtils.formatChapterContent(
      rawContent,
      indentParagraphs: config.paragraphIndent,
    );
    final paragraphs = formatted
        .split('\n')
        .where((p) => p.trim().isNotEmpty)
        .toList();

    if (paragraphs.isEmpty) {
      return [
        ReaderPageSlice(
          chapterIndex: chapterIndex,
          chapterTitle: chapterTitle,
          pageIndex: 0,
          totalPagesInChapter: 1,
          startCharOffset: 0,
          endCharOffset: 0,
          paragraphs: const ['（本章暂无正文内容）'],
          isFirstPageOfChapter: true,
        ),
      ];
    }

    final bodyStyle = TextStyle(
      fontSize: config.fontSize,
      height: config.lineHeight,
      fontWeight: config.isBold ? FontWeight.w600 : FontWeight.w400,
    );

    final titleStyle = TextStyle(
      fontSize: config.fontSize + 4,
      height: 1.4,
      fontWeight: FontWeight.w700,
    );

    // 计算首页面章节标题占用高度
    final titlePainter = TextPainter(
      text: TextSpan(text: chapterTitle, style: titleStyle),
      textDirection: TextDirection.ltr,
      maxLines: 3,
    )..layout(maxWidth: maxWidth);
    final firstPageTitleHeight = titlePainter.height + 20.0;

    final rawPages = <ReaderPageSlice>[];
    var currentParagraphs = <String>[];
    double usedHeight = firstPageTitleHeight;
    int pageStartOffset = 0;
    int runningOffset = 0;
    bool isFirstPage = true;

    void flushPage() {
      if (currentParagraphs.isEmpty && !isFirstPage) return;
      rawPages.add(
        ReaderPageSlice(
          chapterIndex: chapterIndex,
          chapterTitle: chapterTitle,
          pageIndex: rawPages.length,
          totalPagesInChapter: 1,
          startCharOffset: pageStartOffset,
          endCharOffset: runningOffset,
          paragraphs: List<String>.from(currentParagraphs),
          isFirstPageOfChapter: isFirstPage,
        ),
      );
      currentParagraphs = <String>[];
      usedHeight = 0;
      pageStartOffset = runningOffset;
      isFirstPage = false;
    }

    for (final para in paragraphs) {
      String remaining = para;
      while (remaining.isNotEmpty) {
        final availableHeight = maxHeight - usedHeight;
        final painter = TextPainter(
          text: TextSpan(text: remaining, style: bodyStyle),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: maxWidth);

        final lineMetrics = painter.computeLineMetrics();
        final lineHeightPx =
            lineMetrics.isNotEmpty ? lineMetrics.first.height : config.fontSize * config.lineHeight;

        if (availableHeight < lineHeightPx) {
          flushPage();
          continue;
        }

        if (painter.height <= availableHeight) {
          currentParagraphs.add(remaining);
          usedHeight += painter.height + config.paragraphSpacing;
          runningOffset += remaining.length + 1;
          remaining = '';
        } else {
          // 当前页放不下整段，按行精确切分
          final pos = painter.getPositionForOffset(
            Offset(maxWidth, availableHeight - lineHeightPx * 0.25),
          );
          int cut = pos.offset;
          if (cut <= 0) {
            if (currentParagraphs.isNotEmpty || isFirstPage) {
              flushPage();
              continue;
            }
            cut = 1;
          }
          if (cut > remaining.length) cut = remaining.length;

          final head = remaining.substring(0, cut);
          currentParagraphs.add(head);
          runningOffset += head.length;
          remaining = remaining.substring(cut);
          flushPage();
        }
      }
    }

    if (currentParagraphs.isNotEmpty || rawPages.isEmpty) {
      flushPage();
    }

    final total = rawPages.length;
    return rawPages.map((p) => p.copyWithTotal(total)).toList();
  }

  /// 根据字符偏移量找到对应页码（字号变更后保持阅读位置不丢失）
  static int findPageIndexByCharOffset(
    List<ReaderPageSlice> pages,
    int charOffset,
  ) {
    if (pages.isEmpty || charOffset <= 0) return 0;
    for (int i = 0; i < pages.length; i++) {
      if (charOffset >= pages[i].startCharOffset &&
          charOffset < pages[i].endCharOffset) {
        return i;
      }
    }
    return charOffset >= pages.last.startCharOffset ? pages.length - 1 : 0;
  }
}
