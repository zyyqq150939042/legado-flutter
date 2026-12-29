import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_providers.dart';
import '../../../data/models/book.dart';
import '../../../data/services/book_source_service.dart';
import '../../bookshelf/widgets/book_cover_widget.dart';

/// 全网多书源聚合搜索页（对标 legado-Harmony SearchBook.ets）
class SearchBookPage extends ConsumerStatefulWidget {
  const SearchBookPage({super.key});

  @override
  ConsumerState<SearchBookPage> createState() => _SearchBookPageState();
}

class _SearchBookPageState extends ConsumerState<SearchBookPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Book> _results = [];
  List<String> _history = [];
  bool _searching = false;
  int _completedSources = 0;
  int _totalSources = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppConstants.prefSearchHistory) ?? [];
    if (mounted) setState(() => _history = list);
  }

  Future<void> _saveHistory(String keyword) async {
    final next = [keyword, ..._history.where((e) => e != keyword)].take(15).toList();
    setState(() => _history = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(AppConstants.prefSearchHistory, next);
  }

  Future<void> _clearHistory() async {
    setState(() => _history = []);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefSearchHistory);
  }

  Future<void> _performSearch(String rawKeyword) async {
    final keyword = rawKeyword.trim();
    if (keyword.isEmpty) return;
    _controller.text = keyword;
    await _saveHistory(keyword);

    final sources = await ref
        .read(bookSourceDaoProvider)
        .getAllSources(onlyEnabled: true);
    final searchable =
        sources.where((s) => s.searchUrl.trim().isNotEmpty).toList();

    if (searchable.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先在书源管理中导入并启用至少一个书源')),
        );
      }
      return;
    }

    setState(() {
      _results.clear();
      _searching = true;
      _completedSources = 0;
      _totalSources = searchable.length;
    });

    final service = ref.read(bookSourceServiceProvider);
    // 并发度控制：每批 5 个书源并行搜索
    const batchSize = 5;
    for (int i = 0; i < searchable.length; i += batchSize) {
      if (!mounted || !_searching) break;
      final chunk = searchable.skip(i).take(batchSize).toList();
      await Future.wait(
        chunk.map((src) async {
          try {
            final books = await service.searchBooks(src, keyword);
            if (mounted && _searching) {
              setState(() {
                _results.addAll(books);
                _completedSources++;
              });
            }
          } catch (_) {
            if (mounted && _searching) {
              setState(() => _completedSources++);
            }
          }
        }),
      );
    }

    if (mounted) {
      setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            controller: _controller,
            autofocus: true,
            style: TextStyle(fontSize: 15, color: cs.onSurface),
            textInputAction: TextInputAction.search,
            onSubmitted: _performSearch,
            decoration: InputDecoration(
              hintText: '搜索书名或作者...',
              isDense: true,
              suffixIcon: IconButton(
                icon: Icon(_searching ? Icons.stop_circle_outlined : Icons.search),
                onPressed: () {
                  if (_searching) {
                    setState(() => _searching = false);
                  } else {
                    _performSearch(_controller.text);
                  }
                },
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_searching)
            Column(
              children: [
                LinearProgressIndicator(
                  value: _totalSources > 0
                      ? _completedSources / _totalSources
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '正在聚合搜索书源：$_completedSources / $_totalSources · 已找到 ${_results.length} 条结果',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          Expanded(
            child: _results.isEmpty && !_searching
                ? _buildHistoryPanel(cs)
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final book = _results[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: BookCoverWidget(
                            bookName: book.bookName,
                            author: book.author,
                            coverUrl: book.displayCover,
                            width: 54,
                            height: 74,
                          ),
                          title: Text(
                            book.bookName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 3),
                              Text(
                                '${book.author} · ${book.originName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (book.latestChapterTitle.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  '最新：${book.latestChapterTitle}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          onTap: () => context.push('/book-detail', extra: book),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryPanel(ColorScheme cs) {
    if (_history.isEmpty) {
      return Center(
        child: Text(
          '输入书名或作者开始多书源聚合搜索',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '搜索历史',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              TextButton(
                onPressed: _clearHistory,
                child: const Text('清空'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _history
                .map(
                  (h) => ActionChip(
                    label: Text(h),
                    onPressed: () => _performSearch(h),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
