import 'package:flutter/material.dart';

import '../../../core/utils/text_utils.dart';
import '../../../data/models/reader_config.dart';

/// 上下连续滚动阅读引擎（对标 readerLibrary/UpDownFlipView.ets）
class UpDownFlipView extends StatelessWidget {
  const UpDownFlipView({
    super.key,
    required this.chapterTitle,
    required this.rawContent,
    required this.config,
    required this.hasPrevChapter,
    required this.hasNextChapter,
    required this.onPrevChapter,
    required this.onNextChapter,
    required this.onCenterTap,
  });

  final String chapterTitle;
  final String rawContent;
  final ReaderConfig config;
  final bool hasPrevChapter;
  final bool hasNextChapter;
  final VoidCallback onPrevChapter;
  final VoidCallback onNextChapter;
  final VoidCallback onCenterTap;

  @override
  Widget build(BuildContext context) {
    final theme = config.themePreset;
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final formatted = TextUtils.formatChapterContent(
      rawContent,
      indentParagraphs: config.paragraphIndent,
    );
    final paragraphs = formatted
        .split('\n')
        .where((p) => p.trim().isNotEmpty)
        .toList();

    return Container(
      color: theme.backgroundColor,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onCenterTap,
        child: ListView(
          padding: EdgeInsets.only(
            top: viewPadding.top + config.verticalPadding + 12,
            bottom: viewPadding.bottom + 48,
            left: config.horizontalPadding,
            right: config.horizontalPadding,
          ),
          children: [
            Text(
              chapterTitle,
              style: TextStyle(
                fontSize: config.fontSize + 4,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: theme.textColor,
              ),
            ),
            const SizedBox(height: 20),
            ...paragraphs.map(
              (p) => Padding(
                padding: EdgeInsets.only(bottom: config.paragraphSpacing),
                child: Text(
                  p,
                  style: TextStyle(
                    fontSize: config.fontSize,
                    height: config.lineHeight,
                    fontWeight:
                        config.isBold ? FontWeight.w600 : FontWeight.w400,
                    color: theme.textColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: hasPrevChapter ? onPrevChapter : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.textColor,
                    disabledForegroundColor:
                        theme.secondaryTextColor.withValues(alpha: 0.5),
                    side: BorderSide(
                      color: theme.secondaryTextColor.withValues(alpha: 0.45),
                    ),
                  ),
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('上一章'),
                ),
                FilledButton.icon(
                  onPressed: hasNextChapter ? onNextChapter : null,
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('下一章'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
