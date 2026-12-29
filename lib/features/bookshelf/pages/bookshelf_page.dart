import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/book.dart';
import '../providers/bookshelf_provider.dart';
import '../widgets/book_cover_widget.dart';

/// 书架页面（对标 legado-Harmony BookShelf.ets）
/// 支持：列表/网格视图切换、分组筛选、新增分组、排序模式、多本本地 TXT/EPUB 导入、置顶与管理
class BookshelfPage extends ConsumerWidget {
  const BookshelfPage({super.key});

  Future<void> _handleImportLocal(BuildContext context, WidgetRef ref) async {
    final res = await ref.read(bookshelfProvider.notifier).importLocalBooks();
    if (!context.mounted) return;
    if (res.imported > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('成功导入 ${res.imported} 本本地书籍')),
      );
    } else if (res.errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入失败：${res.errors.first}')),
      );
    }
  }

  Future<void> _showCreateGroupDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新建书架分组'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入分组名称（如：玄幻、追更）'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('创建'),
          ),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await ref.read(bookshelfProvider.notifier).createGroup(ctrl.text.trim());
    }
  }

  void _showBookActionSheet(
    BuildContext context,
    WidgetRef ref,
    Book book,
  ) {
    final groups = ref.read(bookshelfProvider).groups;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: BookCoverWidget(
                bookName: book.bookName,
                author: book.author,
                coverUrl: book.displayCover,
                width: 40,
                height: 54,
              ),
              title: Text(
                book.bookName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('${book.author} · ${book.originName}'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('书籍详情'),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/book-detail', extra: book);
              },
            ),
            ListTile(
              leading: Icon(
                book.isTop ? Icons.push_pin_outlined : Icons.push_pin,
              ),
              title: Text(book.isTop ? '取消置顶' : '置顶书籍'),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(bookshelfProvider.notifier).togglePin(book);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('移动到分组'),
              onTap: () async {
                Navigator.pop(ctx);
                final targetGroup = await showDialog<int>(
                  context: context,
                  builder: (dCtx) => SimpleDialog(
                    title: const Text('选择分组'),
                    children: groups
                        .where((g) => g.groupId != 1 && g.groupId != 2)
                        .map(
                          (g) => SimpleDialogOption(
                            onPressed: () => Navigator.pop(dCtx, g.groupId),
                            child: Text(g.groupName),
                          ),
                        )
                        .toList(),
                  ),
                );
                if (targetGroup != null) {
                  await ref
                      .read(bookshelfProvider.notifier)
                      .moveBookToGroup(book.bookUrl, targetGroup);
                }
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                '移出书架',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await ref
                    .read(bookshelfProvider.notifier)
                    .deleteBook(book.bookUrl);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookshelfProvider);
    final notifier = ref.read(bookshelfProvider.notifier);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('书架'),
        actions: [
          IconButton(
            tooltip: '全网搜书',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            tooltip: state.isGridMode ? '切换为列表视图' : '切换为网格视图',
            icon: Icon(
              state.isGridMode
                  ? Icons.view_list_outlined
                  : Icons.grid_view_outlined,
            ),
            onPressed: notifier.toggleViewMode,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.add_circle_outline),
            onSelected: (value) {
              switch (value) {
                case 'import_local':
                  _handleImportLocal(context, ref);
                  break;
                case 'new_group':
                  _showCreateGroupDialog(context, ref);
                  break;
                case 'history':
                  context.push('/history');
                  break;
                case 'sort_0':
                  notifier.setSortMode(0);
                  break;
                case 'sort_1':
                  notifier.setSortMode(1);
                  break;
                case 'sort_2':
                  notifier.setSortMode(2);
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'import_local',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.upload_file_outlined),
                  title: Text('导入本地 TXT / EPUB'),
                ),
              ),
              const PopupMenuItem(
                value: 'new_group',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.create_new_folder_outlined),
                  title: Text('新建书架分组'),
                ),
              ),
              const PopupMenuItem(
                value: 'history',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.history),
                  title: Text('阅读历史'),
                ),
              ),
              const PopupMenuDivider(),
              ...List.generate(AppConstants.bookshelfSortLabels.length, (i) {
                final selected = state.sortMode == i;
                return PopupMenuItem(
                  value: 'sort_$i',
                  child: Row(
                    children: [
                      Icon(
                        selected ? Icons.check : Icons.sort,
                        size: 18,
                        color: selected ? cs.primary : null,
                      ),
                      const SizedBox(width: 10),
                      Text(AppConstants.bookshelfSortLabels[i]),
                    ],
                  ),
                );
              }),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 分组标签栏（全部 / 本地 / 未分组 / 自定义分组）
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: state.groups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final group = state.groups[index];
                final selected = group.groupId == state.selectedGroupId;
                return ChoiceChip(
                  label: Text(group.groupName),
                  selected: selected,
                  onSelected: (_) {
                    if (group.groupId != null) {
                      notifier.selectGroup(group.groupId!);
                    }
                  },
                );
              },
            ),
          ),

          // 书架正文列表/网格
          Expanded(
            child: RefreshIndicator(
              onRefresh: notifier.refresh,
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.books.isEmpty
                      ? _buildEmptyState(context, ref)
                      : state.isGridMode
                          ? _buildGrid(context, ref, state.books)
                          : _buildList(context, ref, state.books),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.16),
        Icon(
          Icons.auto_stories_outlined,
          size: 64,
          color: cs.primary.withValues(alpha: 0.45),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            '当前书架暂无书籍',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            '可导入本地 TXT / EPUB 电子书，或通过书源搜索添加',
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: () => _handleImportLocal(context, ref),
              icon: const Icon(Icons.upload_file),
              label: const Text('导入本地书'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/search'),
              icon: const Icon(Icons.search),
              label: const Text('全网搜书'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<Book> books) {
    final cs = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
      itemCount: books.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          key: ValueKey(book.bookUrl),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              await context.push('/reader', extra: book.bookUrl);
              ref.read(bookshelfProvider.notifier).refresh();
            },
            onLongPress: () => _showBookActionSheet(context, ref, book),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Stack(
                    children: [
                      BookCoverWidget(
                        bookName: book.bookName,
                        author: book.author,
                        coverUrl: book.displayCover,
                      ),
                      if (book.isTop)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(8),
                                bottomLeft: Radius.circular(6),
                              ),
                            ),
                            child: const Text(
                              '置顶',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                book.bookName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${(book.readProgress * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${book.author} · ${book.originName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          book.durChapterTitle.isNotEmpty
                              ? '读至：${book.durChapterTitle}'
                              : (book.latestChapterTitle.isNotEmpty
                                  ? '最新：${book.latestChapterTitle}'
                                  : '尚未开始阅读'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppDateUtils.formatRelativeTime(book.durChapterTime),
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context, WidgetRef ref, List<Book> books) {
    final cs = Theme.of(context).colorScheme;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return InkWell(
          key: ValueKey(book.bookUrl),
          borderRadius: BorderRadius.circular(10),
          onTap: () async {
            await context.push('/reader', extra: book.bookUrl);
            ref.read(bookshelfProvider.notifier).refresh();
          },
          onLongPress: () => _showBookActionSheet(context, ref, book),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (_, c) => Stack(
                    children: [
                      BookCoverWidget(
                        bookName: book.bookName,
                        author: book.author,
                        coverUrl: book.displayCover,
                        width: c.maxWidth,
                        height: c.maxHeight,
                      ),
                      if (book.isTop)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(8),
                                bottomLeft: Radius.circular(6),
                              ),
                            ),
                            child: const Text(
                              '置顶',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                book.bookName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                book.totalChapterNum > 0
                    ? '${book.durChapterIndex + 1}/${book.totalChapterNum}章'
                    : book.originName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
    );
  }
}
