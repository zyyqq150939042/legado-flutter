import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_providers.dart';
import '../../../data/models/rss_source.dart';

/// 订阅源页面（对标 legado-Harmony Subscription.ets）
class SubscriptionPage extends ConsumerStatefulWidget {
  const SubscriptionPage({super.key});

  @override
  ConsumerState<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends ConsumerState<SubscriptionPage> {
  List<RssSource> _sources = [];
  String _selectedGroup = '全部';
  bool _loading = true;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loadedOnce) {
      setState(() => _loading = true);
    }
    final list = await ref
        .read(rssSourceDaoProvider)
        .getAllSources(group: _selectedGroup);
    if (mounted) {
      setState(() {
        _sources = list;
        _loading = false;
        _loadedOnce = true;
      });
    }
  }

  Future<void> _showAddOrEditDialog({RssSource? editing}) async {
    final nameCtrl = TextEditingController(text: editing?.sourceName ?? '');
    final urlCtrl = TextEditingController(text: editing?.sourceUrl ?? '');
    final commentCtrl = TextEditingController(text: editing?.sourceComment ?? '');
    String group = editing?.sourceGroup ?? '资讯';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(editing == null ? '新建订阅源' : '编辑订阅源'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '名称 *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: urlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'RSS / Atom 订阅地址 *',
                    hintText: 'https://example.com/feed',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: AppConstants.rssGroupDefaults.contains(group)
                      ? group
                      : '资讯',
                  decoration: const InputDecoration(labelText: '分组'),
                  items: AppConstants.rssGroupDefaults
                      .where((g) => g != '全部')
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => group = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentCtrl,
                  decoration: const InputDecoration(labelText: '备注说明'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty ||
                    urlCtrl.text.trim().isEmpty) {
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      await ref.read(rssSourceDaoProvider).upsertSource(
            (editing ??
                    RssSource(
                      sourceName: nameCtrl.text.trim(),
                      sourceUrl: urlCtrl.text.trim(),
                    ))
                .copyWith(
              sourceName: nameCtrl.text.trim(),
              sourceUrl: urlCtrl.text.trim(),
              sourceGroup: group,
              sourceComment: commentCtrl.text.trim(),
            ),
          );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('订阅'),
        actions: [
          IconButton(
            tooltip: '新增订阅源',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddOrEditDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.rssGroupDefaults.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final g = AppConstants.rssGroupDefaults[i];
                return ChoiceChip(
                  label: Text(g),
                  selected: g == _selectedGroup,
                  onSelected: (_) {
                    setState(() => _selectedGroup = g);
                    _load();
                  },
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _sources.isEmpty
                      ? Center(
                          child: Text(
                            '当前分组暂无订阅源',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(14),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.55,
                          ),
                          itemCount: _sources.length,
                          itemBuilder: (context, index) {
                            final src = _sources[index];
                            return Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    context.push('/rss-articles', extra: src),
                                onLongPress: () => _showItemActions(src),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor:
                                                cs.primaryContainer,
                                            child: Text(
                                              src.sourceName.isNotEmpty
                                                  ? src.sourceName[0]
                                                  : 'R',
                                              style: TextStyle(
                                                color: cs.onPrimaryContainer,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              src.sourceName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Expanded(
                                        child: Text(
                                          src.sourceComment.isNotEmpty
                                              ? src.sourceComment
                                              : src.sourceUrl,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        src.sourceGroup,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: cs.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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

  void _showItemActions(RssSource src) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('编辑订阅源'),
              onTap: () {
                Navigator.pop(ctx);
                _showAddOrEditDialog(editing: src);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                '删除订阅源',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await ref
                    .read(rssSourceDaoProvider)
                    .deleteSource(src.sourceUrl);
                _load();
              },
            ),
          ],
        ),
      ),
    );
  }
}
