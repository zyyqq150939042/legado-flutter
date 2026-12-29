import 'package:flutter_test/flutter_test.dart';
import 'package:legado_flutter/data/services/rule_analyzer.dart';

void main() {
  group('RuleAnalyzer HTML/CSS 解析测试', () {
    const sampleHtml = '''
      <html>
        <body>
          <div class="book-list">
            <div class="item">
              <a class="title" href="/book/1001.html">凡人修仙传</a>
              <span class="author">作者：忘语</span>
              <img src="/covers/1001.jpg" />
            </div>
            <div class="item">
              <a class="title" href="/book/1002.html">诡秘之主</a>
              <span class="author">作者：爱潜水的乌贼</span>
              <img src="//cdn.example.com/1002.jpg" />
            </div>
          </div>
          <div id="content">第一段正文内容<br/>第二段正文内容<p>第三段广告文字</p></div>
        </body>
      </html>
    ''';

    test('支持列表提取、属性提取、正则清洗与相对 URL 解析', () {
      final analyzer = RuleAnalyzer(
        content: sampleHtml,
        baseUrl: 'https://books.example.com/search',
      );
      final items = analyzer.getElements('.book-list .item');
      expect(items.length, 2);

      expect(items[0].getString('a.title@text'), '凡人修仙传');
      expect(
        items[0].getString('a.title@href', isUrl: true),
        'https://books.example.com/book/1001.html',
      );
      expect(items[0].getString('.author@text##作者：##'), '忘语');
      expect(
        items[1].getString('img@src', isUrl: true),
        'https://cdn.example.com/1002.jpg',
      );
    });

    test('支持 Legado 简写语法 (class.xxx.0 / id.xxx) 与正文换行保留', () {
      final analyzer = RuleAnalyzer(content: sampleHtml);
      expect(analyzer.getString('class.title.1@text'), '诡秘之主');

      final content = analyzer.getString('id.content@text##第三段广告文字##');
      expect(content.contains('第一段正文内容'), isTrue);
      expect(content.contains('第二段正文内容'), isTrue);
      expect(content.contains('广告文字'), isFalse);
    });
  });

  group('RuleAnalyzer JSONPath 解析测试', () {
    const sampleJson = '''
      {
        "code": 0,
        "data": {
          "list": [
            {"name": "雪中悍刀行", "author": "烽火戏诸侯", "url": "/b/1"},
            {"name": "剑来", "author": "烽火戏诸侯", "url": "/b/2"}
          ]
        }
      }
    ''';

    test('支持 @json 列表和字段提取', () {
      final analyzer = RuleAnalyzer(
        content: sampleJson,
        baseUrl: 'https://api.example.com',
      );
      final items = analyzer.getElements(r'@json:$.data.list');
      expect(items.length, 2);
      expect(items[0].getString(r'$.name'), '雪中悍刀行');
      expect(
        items[1].getString(r'$.url', isUrl: true),
        'https://api.example.com/b/2',
      );
    });
  });
}
