import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_flutter/data/models/replace_rule.dart';
import 'package:legado_flutter/data/services/local_book_parser.dart';

void main() {
  group('LocalBookParser TXT 智能分章测试', () {
    test('能够正确识别序言与中文章节标题', () {
      const txt = '''
这是一段长度超过三十个字符的书前序言内容，用于测试序言是否能够被完整保留下来，避免丢失开篇信息。

第1章 初入江湖
山间晨雾未散，少年背着木剑走下青石台阶。

第2章 剑鸣青锋
铁匠铺里炉火正旺，长剑出鞘发出清越龙吟。
''';

      final parsed = LocalBookParser.parseTxtBytes(
        bytes: Uint8List.fromList(utf8.encode(txt)),
        bookUrl: '/tmp/jianghu.txt',
        bookName: '江湖行',
      );

      expect(parsed.book.bookName, '江湖行');
      expect(parsed.chapters.length, 3);
      expect(parsed.chapters[0].title, '序言');
      expect(parsed.chapters[1].title, '第1章 初入江湖');
      expect(parsed.chapters[2].title, '第2章 剑鸣青锋');
      expect(parsed.chapters[2].content, contains('清越龙吟'));
    });

    test('无章节标题时按字数自动切分', () {
      final longPlain = List.filled(5000, '文').join();
      final parsed = LocalBookParser.parseTxtBytes(
        bytes: Uint8List.fromList(utf8.encode(longPlain)),
        bookUrl: '/tmp/plain.txt',
        bookName: '纯文本测试',
      );
      expect(parsed.chapters.length, 2);
      expect(parsed.chapters[0].title, '第1节');
      expect(parsed.chapters[1].title, '第2节');
    });
  });

  group('ReplaceRule 替换净化测试', () {
    test('支持正则替换与作用域过滤', () {
      const rule = ReplaceRule(
        name: '去广告',
        pattern: r'\[广告:.*?\]',
        replacement: '',
        isRegex: true,
        scope: '江湖行',
      );

      expect(rule.matchesScope(bookName: '江湖行', origin: 'local'), isTrue);
      expect(rule.matchesScope(bookName: '其他书', origin: 'local'), isFalse);
      expect(
        rule.apply('正文开始[广告:点击下载]正文结束'),
        '正文开始正文结束',
      );
    });
  });
}
