import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:xml/xml.dart';

import '../../core/network/http_client.dart';
import '../models/rss_source.dart';
import 'rule_analyzer.dart';

/// RSS / Atom 订阅与自定义网页规则抓取服务
class RssService {
  RssService(this._http);
  final LegadoHttpClient _http;

  Future<List<RssArticle>> fetchArticles(RssSource source) async {
    final headers = LegadoHttpClient.parseHeaderString(source.header);
    final raw = await _http.getText(source.sourceUrl, headers: headers);

    // 优先使用用户配置的 HTML 抓取规则
    if (source.ruleArticles.trim().isNotEmpty) {
      return _parseWithRules(raw, source);
    }

    // 默认按 RSS 2.0 / Atom XML 解析
    return parseFeedXml(raw, source.sourceUrl);
  }

  List<RssArticle> _parseWithRules(String body, RssSource source) {
    final analyzer = RuleAnalyzer(content: body, baseUrl: source.sourceUrl);
    final nodes = analyzer.getElements(source.ruleArticles);
    final articles = <RssArticle>[];
    for (final node in nodes) {
      final title = node.getString(source.ruleTitle);
      final link = node.getString(source.ruleLink, isUrl: true);
      if (title.isEmpty) continue;
      articles.add(
        RssArticle(
          origin: source.sourceName,
          title: title,
          link: link.isNotEmpty ? link : source.sourceUrl,
          pubDate: node.getString(source.rulePubDate),
          description: node.getString(source.ruleDescription),
          image: node.getString(source.ruleImage, isUrl: true),
        ),
      );
    }
    return articles;
  }

  /// 解析标准 RSS 2.0 或 Atom 1.0 XML
  static List<RssArticle> parseFeedXml(String xmlRaw, String originUrl) {
    try {
      final doc = XmlDocument.parse(xmlRaw.trim());
      final articles = <RssArticle>[];

      // RSS 2.0: <item>
      final items = doc.findAllElements('item');
      if (items.isNotEmpty) {
        for (final item in items) {
          final title = item.getElement('title')?.innerText.trim() ?? '';
          final link = item.getElement('link')?.innerText.trim() ?? '';
          final pubDate = item.getElement('pubDate')?.innerText.trim() ?? '';
          final rawDesc = item.getElement('description')?.innerText.trim() ?? '';
          final encodedItems = item.findElements('encoded', namespace: '*');
          final encoded =
              encodedItems.isNotEmpty ? encodedItems.first.innerText : '';
          if (title.isEmpty) continue;
          articles.add(
            RssArticle(
              origin: originUrl,
              title: title,
              link: RuleAnalyzer.resolveUrl(originUrl, link),
              pubDate: pubDate,
              description: _stripHtml(rawDesc),
              content: encoded.isNotEmpty ? encoded : rawDesc,
            ),
          );
        }
        return articles;
      }

      // Atom: <entry>
      final entries = doc.findAllElements('entry');
      for (final entry in entries) {
        final title = entry.getElement('title')?.innerText.trim() ?? '';
        final linkEls = entry.findElements('link');
        final linkEl = linkEls.isNotEmpty ? linkEls.first : null;
        final link = linkEl?.getAttribute('href') ?? linkEl?.innerText.trim() ?? '';
        final updated = entry.getElement('updated')?.innerText.trim() ??
            entry.getElement('published')?.innerText.trim() ??
            '';
        final summary = entry.getElement('summary')?.innerText.trim() ?? '';
        final content = entry.getElement('content')?.innerText.trim() ?? summary;
        if (title.isEmpty) continue;
        articles.add(
          RssArticle(
            origin: originUrl,
            title: title,
            link: RuleAnalyzer.resolveUrl(originUrl, link),
            pubDate: updated,
            description: _stripHtml(summary.isNotEmpty ? summary : content),
            content: content,
          ),
        );
      }
      return articles;
    } catch (_) {
      return const [];
    }
  }

  static String _stripHtml(String htmlStr) {
    if (htmlStr.isEmpty) return '';
    final fragment = html_parser.parseFragment(htmlStr);
    return (fragment.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

final rssServiceProvider = Provider<RssService>(
  (ref) => RssService(ref.watch(httpClientProvider)),
);
