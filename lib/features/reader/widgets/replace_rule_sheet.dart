import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../data/models/replace_rule.dart';

/// 阅读器内快捷替换净化面板（对齐 legado-Harmony purificationView.ets）
class ReplaceRuleSheet extends ConsumerStatefulWidget {
  const ReplaceRuleSheet({
    super.key,
    required this.onRulesChanged,
  });

  final VoidCallback onRulesChanged;

  @override
  ConsumerState<ReplaceRuleSheet> createState() => _ReplaceRuleSheetState();
}

class _ReplaceRuleSheetState extends ConsumerState<ReplaceRuleSheet> {
  List<ReplaceRule> _rules = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dao = ref.read(replaceRuleDaoProvider);
    final list = await dao.getAllRules();
    if (mounted) {
      setState(() {
        _rules = list;
        _loading = false;
      });
    }
  }

  Future<void> _showAddDialog() async {
    final nameCtrl = TextEditingController();
    final patternCtrl = TextEditingController();
    final replaceCtrl = TextEditingController();
    bool isRegex = true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('新增替换净化规则'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '规则名称'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: patternCtrl,
                  decoration: const InputDecoration(labelText: '匹配规则（正则或文本）'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: replaceCtrl,
                  decoration:
                      const InputDecoration(labelText: '替换为（留空即删除）'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('使用正则表达式'),
                  value: isRegex,
                  onChanged: (v) => setDlgState(() => isRegex = v),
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
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    patternCtrl.text.trim().isEmpty) {
                  return;
                }
                await ref.read(replaceRuleDaoProvider).upsertRule(
                      ReplaceRule(
                        name: nameCtrl.text.trim(),
                        pattern: patternCtrl.text,
                        replacement: replaceCtrl.text,
                        isRegex: isRegex,
                      ),
                    );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await _load();
      widget.onRulesChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.62,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
              child: Row(
                children: [
                  const Text(
                    '替换净化规则',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: _showAddDialog,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('新增'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _rules.isEmpty
                      ? const Center(child: Text('暂无替换净化规则'))
                      : ListView.separated(
                          itemCount: _rules.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final rule = _rules[index];
                            return SwitchListTile(
                              title: Text(rule.name),
                              subtitle: Text(
                                '${rule.isRegex ? "[正则] " : ""}${rule.pattern} -> "${rule.replacement}"',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              value: rule.isEnabled,
                              onChanged: (v) async {
                                if (rule.id != null) {
                                  await ref
                                      .read(replaceRuleDaoProvider)
                                      .toggleEnabled(rule.id!, v);
                                  await _load();
                                  widget.onRulesChanged();
                                }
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
