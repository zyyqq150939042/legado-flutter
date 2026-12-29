import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_providers.dart';
import '../../../data/models/book_source.dart';
import '../../../data/services/book_source_service.dart';

/// 书源管理页面（对标 legado-Harmony Find/BookSource/Index.ets）
/// 支持：JSON 文件导入、网络 URL 导入、粘贴 JSON 导入、导出剪贴板、分组筛选、启停、编辑与调试
class BookSourceListPage extends ConsumerStatefulWidget {
  const BookSourceListPage({super.key});

  @override
  ConsumerState<BookSourceListPage> createState() => _BookSourceListPageState();
}

class _BookSourceListPageState extends ConsumerState<BookSourceListPage> {
  List<BookSource> _sources = [];
  List<String> _groups = ['全部'];
  String _selectedGroup = '全部';
  String _keyword = '';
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
    final dao = ref.read(bookSourceDaoProvider);
    final groups = await dao.getAllGroups();
    final list = await dao.getAllSources(
      group: _selectedGroup,
      keyword: _keyword,
    );
    if (mounted) {
      setState(() {
        _groups = groups;
        _sources = list;
        _loading = false;
        _loadedOnce = true;
      });
    }
  }

  Future<void> _importFromFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json', 'txt'],
    );
    if (file == null) return;
    try {
      final path = file.path;
      final raw = path != null
          ? await File(path).readAsString()
          : utf8.decode(await file.readAsBytes(), allowMalformed: true);
      final parsed = BookSourceService.parseSourcesFromJsonString(raw);
      final count = await ref.read(bookSourceDaoProvider).upsertSources(parsed);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成功导入 $count 个书源')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('书源 JSON 解析失败：$e')),
        );
      }
    }
  }

  Future<void> _importFromUrl() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('网络导入书源'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '输入 Legado 书源 JSON 链接 (https://...)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('导入'),
          ),
        ],
      ),
    );
    if (ok != true || ctrl.text.trim().isEmpty) return;

    try {
      final list = await ref
          .read(bookSourceServiceProvider)
          .importSourcesFromUrl(ctrl.text.trim());
      final count = await ref.read(bookSourceDaoProvider).upsertSources(list);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成功从网络导入 $count 个书源')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('网络导入失败：$e')),
        );
      }
    }
  }

  Future<void> _importFromPaste() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('粘贴书源 JSON'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: ctrl,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: '粘贴 Legado 3.0 书源 JSON 对象或数组...',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('解析导入'),
          ),
        ],
      ),
    );
    if (ok != true || ctrl.text.trim().isEmpty) return;
    try {
      final list = BookSourceService.parseSourcesFromJsonString(ctrl.text);
      final count = await ref.read(bookSourceDaoProvider).upsertSources(list);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成功导入 $count 个书源')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('JSON 解析失败：$e')),
        );
      }
    }
  }

  Future<void> _exportAllToClipboard() async {
    final jsonStr = const JsonEncoder.withIndent('  ')
        .convert(_sources.map((s) => s.toJson()).toList());
    await Clipboard.setData(ClipboardData(text: jsonStr));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已复制 ${_sources.length} 个书源 JSON 到剪贴板')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('书源管理 (${_sources.length})'),
        actions: [
          IconButton(
            tooltip: '新建书源',
            icon: const Icon(Icons.add),
            onPressed: () async {
              await context.push('/book-source-edit');
              _load();
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'file':
                  _importFromFile();
                  break;
                case 'url':
                  _importFromUrl();
                  break;
                case 'paste':
                  _importFromPaste();
                  break;
                case 'export':
                  _exportAllToClipboard();
                  break;
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'url', child: Text('网络导入书源')),
              PopupMenuItem(value: 'file', child: Text('本地 JSON 导入')),
              PopupMenuItem(value: 'paste', child: Text('粘贴 JSON 导入')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'export', child: Text('复制当前书源 JSON')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: '搜索书源名称、域名或分组...',
                prefixIcon: Icon(Icons.search, size: 20),
                isDense: true,
              ),
              onChanged: (v) {
                _keyword = v;
                _load();
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _groups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final g = _groups[i];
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
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _sources.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '暂无书源，点击右上角导入或新建',
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: _importFromUrl,
                              icon: const Icon(Icons.link),
                              label: const Text('网络导入 Legado 书源'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                        itemCount: _sources.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final src = _sources[index];
                          return Card(
                            child: ListTile(
                              title: Text(
                                src.bookSourceName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${src.bookSourceGroup} · ${src.bookSourceUrl}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: '调试书源',
                                    icon: const Icon(Icons.bug_report_outlined),
                                    onPressed: () => context.push(
                                      '/book-source-debug',
                                      extra: src,
                                    ),
                                  ),
                                  Switch(
                                    value: src.enabled,
                                    onChanged: (v) async {
                                      await ref
                                          .read(bookSourceDaoProvider)
                                          .setEnabled(src.bookSourceUrl, v);
                                      _load();
                                    },
                                  ),
                                ],
                              ),
                              onTap: () async {
                                await context.push(
                                  '/book-source-edit',
                                  extra: src,
                                );
                                _load();
                              },
                              onLongPress: () async {
                                final del = await showDialog<bool>(
                                  context: context,
                                  builder: (dCtx) => AlertDialog(
                                    title: const Text('删除书源'),
                                    content: Text(
                                      '确认删除书源「${src.bookSourceName}」？',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dCtx, false),
                                        child: const Text('取消'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(dCtx, true),
                                        child: const Text('删除'),
                                      ),
                                    ],
                                  ),
                                );
                                if (del == true) {
                                  await ref
                                      .read(bookSourceDaoProvider)
                                      .deleteSource(src.bookSourceUrl);
                                  _load();
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
