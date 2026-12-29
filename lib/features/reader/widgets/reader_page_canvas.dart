import 'package:flutter/material.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/reader_config.dart';
import '../utils/page_splitter.dart';

/// 单页正文画布（对齐 readerLibrary Reader.ets + battery.ets）
class ReaderPageCanvas extends StatelessWidget {
  const ReaderPageCanvas({
    super.key,
    required this.slice,
    required this.config,
    required this.totalProgress,
    this.bookName = '',
  });

  final ReaderPageSlice? slice;
  final ReaderConfig config;
  final double totalProgress;
  final String bookName;

  @override
  Widget build(BuildContext context) {
    final theme = config.themePreset;
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final topInset = viewPadding.top;
    final bottomInset = viewPadding.bottom;

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: theme.backgroundColor,
      padding: EdgeInsets.only(
        top: topInset + config.verticalPadding,
        bottom: bottomInset + 10,
        left: config.horizontalPadding,
        right: config.horizontalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部页眉（书名 / 章节标题）
          SizedBox(
            height: 22,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    slice != null
                        ? (slice!.isFirstPageOfChapter
                            ? bookName
                            : slice!.chapterTitle)
                        : bookName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.secondaryTextColor,
                    ),
                  ),
                ),
                if (slice != null)
                  Text(
                    '${slice!.pageIndex + 1}/${slice!.totalPagesInChapter}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.secondaryTextColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 正文排版区域
          Expanded(
            child: slice == null
                ? Center(
                    child: Text(
                      '正在加载章节内容...',
                      style: TextStyle(
                        fontSize: 15,
                        color: theme.secondaryTextColor,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (slice!.isFirstPageOfChapter) ...[
                        Text(
                          slice!.chapterTitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: config.fontSize + 4,
                            height: 1.4,
                            fontWeight: FontWeight.w700,
                            color: theme.textColor,
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      ...slice!.paragraphs.map(
                        (p) => Padding(
                          padding:
                              EdgeInsets.only(bottom: config.paragraphSpacing),
                          child: Text(
                            p,
                            style: TextStyle(
                              fontSize: config.fontSize,
                              height: config.lineHeight,
                              fontWeight: config.isBold
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: theme.textColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          // 底部页脚（时间与全书总进度）
          SizedBox(
            height: 22,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppDateUtils.formatClockNow(),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.secondaryTextColor,
                  ),
                ),
                Text(
                  '${(totalProgress * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
