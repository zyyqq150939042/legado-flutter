import 'package:flutter_test/flutter_test.dart';
import 'package:legado_flutter/data/services/book_source_service.dart';
import 'package:legado_flutter/data/services/rss_service.dart';

void main() {
  group('BookSource Legado JSON 兼容性测试', () {
    test('解析标准 Legado 3.0 书源数组与发现频道', () {
      const jsonStr = '''
      [
        {
          "bookSourceUrl": "https://demo.read.example",
          "bookSourceName": "示例书源",
          "bookSourceGroup": "精品,男频",
          "bookSourceType": 0,
          "enabled": true,
          "searchUrl": "/search?q={{key}}&p={{page}}",
          "exploreUrl": "玄幻::/rank/xuanhuan\\n仙侠::/rank/xianxia",
          "ruleSearch": {
            "bookList": ".list .item",
            "name": "a@text",
            "bookUrl": "a@href"
          },
          "ruleToc": {
            "chapterList": "#chapters li",
            "chapterName": "a@text",
            "chapterUrl": "a@href"
          },
          "ruleContent": {
            "content": "#chapter-body@text"
          }
        }
      ]
      ''';

      final list = BookSourceService.parseSourcesFromJsonString(jsonStr);
      expect(list.length, 1);
      final src = list.first;
      expect(src.bookSourceName, '示例书源');
      expect(src.exploreKinds.length, 2);
      expect(src.exploreKinds[0].title, '玄幻');
      expect(src.exploreKinds[1].url, '/rank/xianxia');
      expect(src.ruleContent?.content, '#chapter-body@text');
    });
  });

  group('RssService XML 解析测试', () {
    test('解析 RSS 2.0 Feed', () {
      const rssXml = '''
      <?xml version="1.0" encoding="UTF-8"?>
      <rss version="2.0">
        <channel>
          <title>测试资讯</title>
          <item>
            <title>Flutter 跨平台架构实践</title>
            <link>https://example.com/posts/1</link>
            <description><![CDATA[<p>这是一篇介绍 Flutter 的文章</p>]]></description>
            <pubDate>Tue, 29 Dec 2026 10:00:00 +0800</pubDate>
          </item>
        </channel>
      </rss>
      ''';

      final articles =
          RssService.parseFeedXml(rssXml, 'https://example.com/feed');
      expect(articles.length, 1);
      expect(articles.first.title, 'Flutter 跨平台架构实践');
      expect(articles.first.description, '这是一篇介绍 Flutter 的文章');
    });
  });
}
