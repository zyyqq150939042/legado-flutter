import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/book_history.dart';
import '../widgets/book_cover_widget.dart';

/// 阅读历史页面（对标 legado-Harmony BookHistoryContent.ets）
class BookHistoryPage extends ConsumerStatefulWidget {
  const BookHistoryPage({super.key});

  @override
  ConsumerState<BookHistoryPage> createState() => _BookHistoryPageState();
}

class _BookHistoryPageState extends ConsumerState<BookHistoryPage> {
  List<BookHistory> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await ref.read(bookHistoryDaoProvider).getRecentHistory();
    if (mounted) {
      setState(() {
        _list = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('阅读历史'),
        actions: [
          if (_list.isNotEmpty)
            TextButton(
              onPressed: () async {
                await ref.read(bookHistoryDaoProvider).clearAll();
                await _load();
              },
              child: const Text('清空'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('暂无阅读记录'))
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: _list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = _list[index];
                    return Card(
                      child: ListTile(
                        leading: BookCoverWidget(
                          bookName: item.bookName,
                          author: item.author,
                          coverUrl: item.coverUrl,
                          width: 44,
                          height: 60,
                        ),
                        title: Text(
                          item.bookName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${item.durChapterTitle} · ${AppDateUtils.formatRelativeTime(item.durChapterTime)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () async {
                            await ref
                                .read(bookHistoryDaoProvider)
                                .deleteHistory(item.bookUrl);
                            await _load();
                          },
                        ),
                        onTap: () =>
                            context.push('/reader', extra: item.bookUrl),
                      ),
                    );
                  },
                ),
    );
  }
}
