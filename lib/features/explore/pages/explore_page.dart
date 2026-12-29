import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_providers.dart';
import '../../../data/models/book.dart';
import '../../../data/models/book_source.dart';
import '../../../data/services/book_source_service.dart';
import '../../bookshelf/widgets/book_cover_widget.dart';

/// 发现页面（对标 legado-Harmony Find.ets）
/// 按已启用的发现书源展示分类频道，点击频道直接拉取该书源下的推荐书籍
class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  List<BookSource> _sources = [];
  bool _loading = true;
  bool _loadedOnce = false;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loadedOnce) {
      setState(() => _loading = true);
    }
    final list = await ref.read(bookSourceDaoProvider).getExploreSources();
    if (mounted) {
      setState(() {
        _sources = list;
        _loading = false;
        _loadedOnce = true;
      });
    }
  }

  void _openExploreBooks(BookSource source, ExploreKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ExploreBookListPage(source: source, kind: kind),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = _filter.trim().isEmpty
        ? _sources
        : _sources
            .where(
              (s) =>
                  s.bookSourceName
                      .toLowerCase()
                      .contains(_filter.trim().toLowerCase()) ||
                  s.bookSourceGroup
                      .toLowerCase()
                      .contains(_filter.trim().toLowerCase()),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('发现'),
        actions: [
          IconButton(
            tooltip: '全网搜书',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            tooltip: '书源管理',
            icon: const Icon(Icons.source_outlined),
            onPressed: () async {
              await context.push('/book-sources');
              _load();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
            child: TextField(
              decoration: const InputDecoration(
                hintText: '筛选发现书源或分组...',
                prefixIcon: Icon(Icons.filter_list, size: 20),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _filter = v),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.16,
                            ),
                            Icon(
                              Icons.explore_outlined,
                              size: 64,
                              color: cs.primary.withValues(alpha: 0.45),
                            ),
                            const SizedBox(height: 14),
                            const Center(
                              child: Text(
                                '暂无可发现的书源频道',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Center(
                              child: Text(
                                '请先在书源管理中导入 Legado JSON 书源',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: FilledButton.icon(
                                onPressed: () async {
                                  await context.push('/book-sources');
                                  _load();
                                },
                                icon: const Icon(Icons.download_outlined),
                                label: const Text('前往导入书源'),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final src = filtered[index];
                            final kinds = src.exploreKinds;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ExpansionTile(
                                initiallyExpanded: index == 0,
                                title: Text(
                                  src.bookSourceName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${src.bookSourceGroup} · ${kinds.length} 个频道',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                childrenPadding: const EdgeInsets.fromLTRB(
                                  14,
                                  0,
                                  14,
                                  14,
                                ),
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: kinds.map((k) {
                                        return ActionChip(
                                          label: Text(k.title),
                                          onPressed: k.url.isEmpty
                                              ? null
                                              : () => _openExploreBooks(src, k),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreBookListPage extends ConsumerStatefulWidget {
  const _ExploreBookListPage({required this.source, required this.kind});

  final BookSource source;
  final ExploreKind kind;

  @override
  ConsumerState<_ExploreBookListPage> createState() =>
      _ExploreBookListPageState();
}

class _ExploreBookListPageState extends ConsumerState<_ExploreBookListPage> {
  final List<Book> _books = [];
  int _page = 1;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch(reset: true);
  }

  Future<void> _fetch({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _books.clear();
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(bookSourceServiceProvider)
          .fetchExploreBooks(widget.source, widget.kind.url, page: _page);
      if (mounted) {
        setState(() {
          _books.addAll(list);
          _page++;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '拉取发现列表失败：$e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.source.bookSourceName} · ${widget.kind.title}'),
      ),
      body: _error != null && _books.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _fetch(reset: true),
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
            )
          : _loading && _books.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: _books.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == _books.length) {
                      return Center(
                        child: _loading
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              )
                            : TextButton(
                                onPressed: () => _fetch(),
                                child: const Text('加载下一页'),
                              ),
                      );
                    }
                    final book = _books[index];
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
                            const SizedBox(height: 4),
                            Text(
                              '${book.author}${book.kind.isNotEmpty ? " · ${book.kind}" : ""}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (book.intro.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                book.intro,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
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
    );
  }
}
