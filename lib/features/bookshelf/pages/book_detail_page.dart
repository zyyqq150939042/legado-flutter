import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_providers.dart';
import '../../../data/models/book.dart';
import '../../../data/models/book_chapter.dart';
import '../../../data/services/book_source_service.dart';
import '../providers/bookshelf_provider.dart';
import '../widgets/book_cover_widget.dart';

/// 书籍详情页（对标 legado-Harmony BookDetailPage.ets）
class BookDetailPage extends ConsumerStatefulWidget {
  const BookDetailPage({super.key, required this.initialBook});

  final Book initialBook;

  @override
  ConsumerState<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends ConsumerState<BookDetailPage> {
  late Book _book;
  List<BookChapter> _chapters = [];
  bool _isInShelf = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _book = widget.initialBook;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final bookDao = ref.read(bookDaoProvider);
    final existing = await bookDao.getBookByUrl(_book.bookUrl);
    if (existing != null) {
      _book = existing;
      _isInShelf = existing.isJoin;
    }

    var chapters = await bookDao.getChapters(_book.bookUrl);
    if (!_book.isLocalBook && _book.origin.isNotEmpty) {
      try {
        final source = await ref.read(bookSourceDaoProvider).getByUrl(_book.origin);
        if (source != null) {
          final service = ref.read(bookSourceServiceProvider);
          _book = await service.fetchBookInfo(_book, source);
          final remoteChapters = await service.fetchChapters(_book, source);
          if (remoteChapters.isNotEmpty) {
            chapters = remoteChapters;
            _book = _book.copyWith(
              totalChapterNum: chapters.length,
              latestChapterTitle: chapters.last.title,
            );
            if (_isInShelf) {
              await bookDao.upsertBook(_book);
              await bookDao.saveChapters(_book.bookUrl, chapters);
            }
          }
        }
      } catch (e) {
        _error = '拉取在线详情失败：$e';
      }
    }

    if (mounted) {
      setState(() {
        _chapters = chapters;
        _loading = false;
      });
    }
  }

  Future<void> _toggleBookshelf() async {
    final bookDao = ref.read(bookDaoProvider);
    if (_isInShelf) {
      await bookDao.deleteBook(_book.bookUrl);
      setState(() => _isInShelf = false);
    } else {
      final toSave = _book.copyWith(
        isJoin: true,
        totalChapterNum: _chapters.length,
        latestChapterTitle:
            _chapters.isNotEmpty ? _chapters.last.title : _book.latestChapterTitle,
      );
      await bookDao.upsertBook(toSave);
      if (_chapters.isNotEmpty) {
        await bookDao.saveChapters(toSave.bookUrl, _chapters);
      }
      setState(() {
        _book = toSave;
        _isInShelf = true;
      });
    }
    ref.read(bookshelfProvider.notifier).refresh();
  }

  Future<void> _startReading({int? chapterIndex}) async {
    final bookDao = ref.read(bookDaoProvider);
    final saved = await bookDao.getBookByUrl(_book.bookUrl);
    if (saved == null) {
      await bookDao.upsertBook(_book.copyWith(isJoin: _isInShelf));
    }
    if (_chapters.isNotEmpty) {
      final dbChapters = await bookDao.getChapters(_book.bookUrl);
      if (dbChapters.isEmpty) {
        await bookDao.saveChapters(_book.bookUrl, _chapters);
      }
    }
    if (!mounted) return;
    await context.push(
      '/reader',
      extra: {
        'bookUrl': _book.bookUrl,
        if (chapterIndex != null) 'chapterIndex': chapterIndex,
      },
    );
    ref.read(bookshelfProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('书籍详情'),
        actions: [
          IconButton(
            tooltip: '刷新目录与简介',
            icon: const Icon(Icons.refresh),
            onPressed: _loadDetail,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCoverWidget(
                bookName: _book.bookName,
                author: _book.author,
                coverUrl: _book.displayCover,
                width: 92,
                height: 126,
                borderRadius: 10,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _book.bookName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '作者：${_book.author}',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '来源：${_book.originName}',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                    if (_book.wordCount.isNotEmpty || _book.kind.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (_book.kind.isNotEmpty)
                            Chip(
                              label: Text(_book.kind),
                              visualDensity: VisualDensity.compact,
                            ),
                          if (_book.wordCount.isNotEmpty)
                            Chip(
                              label: Text(_book.wordCount),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: TextStyle(color: cs.error)),
            ),

          // 简介
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '内容简介',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _book.displayIntro.isNotEmpty
                        ? _book.displayIntro
                        : '暂无书籍简介',
                    style: TextStyle(
                      height: 1.6,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 目录预览
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '目录（共 ${_chapters.length} 章）',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_loading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_chapters.isEmpty && !_loading)
                    Text(
                      '暂无章节目录',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    )
                  else
                    ..._chapters.take(12).map(
                          (ch) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              ch.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.chevron_right, size: 18),
                            onTap: () =>
                                _startReading(chapterIndex: ch.chapterIndex),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _toggleBookshelf,
                  icon: Icon(
                    _isInShelf ? Icons.bookmark_remove : Icons.bookmark_add,
                  ),
                  label: Text(_isInShelf ? '移出书架' : '加入书架'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _startReading(),
                  icon: const Icon(Icons.menu_book),
                  label: const Text('开始阅读'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
