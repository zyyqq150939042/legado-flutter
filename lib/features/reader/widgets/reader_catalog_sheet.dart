import 'package:flutter/material.dart';

import '../../../data/models/book_chapter.dart';

/// 阅读器目录弹窗（对齐 legado-Harmony 目录置顶/当前/置底与倒序切换）
class ReaderCatalogSheet extends StatefulWidget {
  const ReaderCatalogSheet({
    super.key,
    required this.bookName,
    required this.chapters,
    required this.currentChapterIndex,
    required this.onSelectChapter,
  });

  final String bookName;
  final List<BookChapter> chapters;
  final int currentChapterIndex;
  final ValueChanged<int> onSelectChapter;

  @override
  State<ReaderCatalogSheet> createState() => _ReaderCatalogSheetState();
}

class _ReaderCatalogSheetState extends State<ReaderCatalogSheet> {
  final ScrollController _scrollController = ScrollController();
  bool _reversed = false;
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToCurrent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpToCurrent() {
    if (!_scrollController.hasClients || widget.chapters.isEmpty) return;
    final idx = _reversed
        ? (widget.chapters.length - 1 - widget.currentChapterIndex)
        : widget.currentChapterIndex;
    final targetOffset = (idx * 50.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.jumpTo(targetOffset);
  }

  void _jumpToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  void _jumpToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final list = _reversed
        ? widget.chapters.reversed.toList()
        : widget.chapters;
    final filtered = _search.trim().isEmpty
        ? list
        : list
            .where(
              (c) => c.title.toLowerCase().contains(_search.trim().toLowerCase()),
            )
            .toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.bookName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '共 ${widget.chapters.length} 章 · 当前第 ${widget.currentChapterIndex + 1} 章',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _reversed = !_reversed),
                    icon: Icon(
                      _reversed ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 16,
                    ),
                    label: Text(_reversed ? '倒序' : '正序'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: '搜索目录章节...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  ActionChip(
                    label: const Text('顶部'),
                    onPressed: _jumpToTop,
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('当前章'),
                    onPressed: _jumpToCurrent,
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('底部'),
                    onPressed: _jumpToBottom,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: filtered.length,
                itemExtent: 50,
                itemBuilder: (context, i) {
                  final ch = filtered[i];
                  final isCurrent = ch.chapterIndex == widget.currentChapterIndex;
                  return ListTile(
                    dense: true,
                    title: Text(
                      ch.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight:
                            isCurrent ? FontWeight.w600 : FontWeight.w400,
                        color: isCurrent ? cs.primary : null,
                      ),
                    ),
                    trailing: ch.hasCachedContent
                        ? Icon(
                            Icons.offline_pin_outlined,
                            size: 16,
                            color: isCurrent
                                ? cs.primary
                                : cs.onSurfaceVariant.withValues(alpha: 0.6),
                          )
                        : null,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onSelectChapter(ch.chapterIndex);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
