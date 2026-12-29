import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/book_source.dart';
import '../../../data/services/book_source_service.dart';

/// 书源全链路调试器（对标 legado-Harmony SourceDebug.ets）
class BookSourceDebugPage extends ConsumerStatefulWidget {
  const BookSourceDebugPage({super.key, required this.source});

  final BookSource source;

  @override
  ConsumerState<BookSourceDebugPage> createState() =>
      _BookSourceDebugPageState();
}

class _BookSourceDebugPageState extends ConsumerState<BookSourceDebugPage> {
  final TextEditingController _keywordCtrl = TextEditingController(text: '剑来');
  final List<String> _logs = [];
  bool _running = false;

  @override
  void dispose() {
    _keywordCtrl.dispose();
    super.dispose();
  }

  Future<void> _startDebug() async {
    final kw = _keywordCtrl.text.trim();
    if (kw.isEmpty) return;
    setState(() {
      _logs.clear();
      _running = true;
    });
    final stream =
        ref.read(bookSourceServiceProvider).debugSource(widget.source, kw);
    await for (final line in stream) {
      if (!mounted) break;
      setState(() => _logs.add(line));
    }
    if (mounted) {
      setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('调试：${widget.source.bookSourceName}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _keywordCtrl,
                    decoration: const InputDecoration(
                      labelText: '测试搜索关键词',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _startDebug(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: _running ? null : _startDebug,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('开始调试'),
                ),
              ],
            ),
          ),
          if (_running) const LinearProgressIndicator(),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF14171D),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: _logs.isEmpty
                  ? const Text(
                      '点击“开始调试”将依次验证：搜索规则 -> 详情页规则 -> 目录规则 -> 首章正文规则。',
                      style: TextStyle(color: Colors.white60, fontSize: 13),
                    )
                  : ListView.builder(
                      itemCount: _logs.length,
                      itemBuilder: (_, i) {
                        final line = _logs[i];
                        Color color = Colors.white70;
                        if (line.startsWith('✓') || line.startsWith('🎉')) {
                          color = const Color(0xFF4ADE80);
                        } else if (line.startsWith('✗')) {
                          color = const Color(0xFFF87171);
                        } else if (line.startsWith('⚠')) {
                          color = const Color(0xFFFBBF24);
                        } else if (line.startsWith('▶')) {
                          color = const Color(0xFF60A5FA);
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SelectableText(
                            line,
                            style: TextStyle(
                              color: color,
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                              height: 1.45,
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
}
