import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../data/models/replace_rule.dart';

/// 全局替换净化规则管理页
class ReplaceRulePage extends ConsumerStatefulWidget {
  const ReplaceRulePage({super.key});

  @override
  ConsumerState<ReplaceRulePage> createState() => _ReplaceRulePageState();
}

class _ReplaceRulePageState extends ConsumerState<ReplaceRulePage> {
  List<ReplaceRule> _rules = [];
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
    final list = await ref.read(replaceRuleDaoProvider).getAllRules();
    if (mounted) {
      setState(() {
        _rules = list;
        _loading = false;
        _loadedOnce = true;
      });
    }
  }

  Future<void> _showEditor({ReplaceRule? editing}) async {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final groupCtrl = TextEditingController(text: editing?.groupName ?? '默认');
    final patternCtrl = TextEditingController(text: editing?.pattern ?? '');
    final replaceCtrl = TextEditingController(text: editing?.replacement ?? '');
    final scopeCtrl = TextEditingController(text: editing?.scope ?? '');
    bool isRegex = editing?.isRegex ?? true;
    bool scopeTitle = editing?.scopeTitle ?? false;
    bool scopeContent = editing?.scopeContent ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(editing == null ? '新增净化规则' : '编辑净化规则'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '规则名称 *'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: groupCtrl,
                  decoration: const InputDecoration(labelText: '分组'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: patternCtrl,
                  decoration: const InputDecoration(labelText: '匹配规则 *'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: replaceCtrl,
                  decoration: const InputDecoration(labelText: '替换为（留空即删除）'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: scopeCtrl,
                  decoration: const InputDecoration(
                    labelText: '作用范围（书名或书源，留空为全局）',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('正则表达式'),
                  value: isRegex,
                  onChanged: (v) => setDlg(() => isRegex = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('作用于正文'),
                  value: scopeContent,
                  onChanged: (v) => setDlg(() => scopeContent = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('作用于标题'),
                  value: scopeTitle,
                  onChanged: (v) => setDlg(() => scopeTitle = v),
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
                    patternCtrl.text.trim().isEmpty) {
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

    if (saved == true) {
      await ref.read(replaceRuleDaoProvider).upsertRule(
            (editing ??
                    ReplaceRule(
                      name: nameCtrl.text.trim(),
                      pattern: patternCtrl.text,
                    ))
                .copyWith(
              name: nameCtrl.text.trim(),
              groupName: groupCtrl.text.trim().isEmpty
                  ? '默认'
                  : groupCtrl.text.trim(),
              pattern: patternCtrl.text,
              replacement: replaceCtrl.text,
              scope: scopeCtrl.text.trim(),
              isRegex: isRegex,
              scopeTitle: scopeTitle,
              scopeContent: scopeContent,
            ),
          );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('替换净化规则'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showEditor(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rules.isEmpty
              ? const Center(child: Text('暂无替换净化规则'))
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: _rules.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final rule = _rules[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          rule.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${rule.groupName} · ${rule.pattern}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Switch(
                          value: rule.isEnabled,
                          onChanged: (v) async {
                            if (rule.id != null) {
                              await ref
                                  .read(replaceRuleDaoProvider)
                                  .toggleEnabled(rule.id!, v);
                              _load();
                            }
                          },
                        ),
                        onTap: () => _showEditor(editing: rule),
                        onLongPress: () async {
                          if (rule.id == null) return;
                          await ref
                              .read(replaceRuleDaoProvider)
                              .deleteRule(rule.id!);
                          _load();
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
