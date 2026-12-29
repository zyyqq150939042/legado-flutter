import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../data/models/rss_source.dart';
import '../../../data/services/rss_service.dart';

/// 订阅文章列表与内置 WebView 阅读器（对标 legado-Harmony rssWebView.ets）
class RssArticleListPage extends ConsumerStatefulWidget {
  const RssArticleListPage({super.key, required this.source});

  final RssSource source;

  @override
  ConsumerState<RssArticleListPage> createState() => _RssArticleListPageState();
}

class _RssArticleListPageState extends ConsumerState<RssArticleListPage> {
  List<RssArticle> _articles = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list =
          await ref.read(rssServiceProvider).fetchArticles(widget.source);
      if (mounted) {
        setState(() {
          _articles = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '拉取订阅内容失败：$e';
          _loading = false;
        });
      }
    }
  }

  void _openArticle(RssArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _RssWebViewPage(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.source.sourceName),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: _load, child: const Text('重试')),
                      ],
                    ),
                  ),
                )
              : _articles.isEmpty
                  ? const Center(child: Text('未解析到文章列表'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(14),
                      itemCount: _articles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final art = _articles[index];
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _openArticle(art),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    art.title,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (art.description.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      art.description,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                  if (art.pubDate.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      art.pubDate,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurfaceVariant
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

class _RssWebViewPage extends StatefulWidget {
  const _RssWebViewPage({required this.article});

  final RssArticle article;

  @override
  State<_RssWebViewPage> createState() => _RssWebViewPageState();
}

class _RssWebViewPageState extends State<_RssWebViewPage> {
  late final WebViewController _controller;
  int _progress = 0;
  bool? _lastIsDark;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
        ),
      );

    if (widget.article.link.startsWith('http')) {
      _controller.loadRequest(Uri.parse(widget.article.link));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.article.link.startsWith('http')) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_lastIsDark == isDark) return;
    _lastIsDark = isDark;

    final bg = isDark ? '#16181d' : '#ffffff';
    final fg = isDark ? '#e5e7eb' : '#1f2329';
    _controller.loadHtmlString(
      '<html><head><meta name="viewport" content="width=device-width,initial-scale=1.0"></head>'
      '<body style="margin:0;padding:16px;background:$bg;color:$fg;font-family:sans-serif;line-height:1.7;">'
      '<h2>${widget.article.title}</h2>${widget.article.content}'
      '</body></html>',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.article.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _controller.reload,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 100)
            LinearProgressIndicator(value: _progress / 100.0),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
