import 'dart:convert';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

/// Legado 3.0 书源规则解析引擎（Flutter 精简高兼容实现）
/// 支持：
/// 1. 标准 CSS 选择器与 Legado 简写（`class.xxx.0`, `id.xxx`, `tag.a.0`, `@text`, `@html`, `@textNodes`, `@href`, `@src`, `@attr`）
/// 2. JSON 路径规则（`@json:$.data.list` 或 `$.data.name`）
/// 3. 正则过滤与替换（`rule##regex##replacement`）
/// 4. 相对 URL 自动解析为绝对 URL
class RuleAnalyzer {
  RuleAnalyzer({
    required this.content,
    this.baseUrl = '',
    dom.Element? element,
    dynamic jsonNode,
  })  : _element = element,
        _jsonNode = jsonNode;

  final String content;
  final String baseUrl;
  dom.Element? _element;
  dynamic _jsonNode;

  bool get _looksLikeJson {
    if (_jsonNode != null) return true;
    final trimmed = content.trimLeft();
    return trimmed.startsWith('{') || trimmed.startsWith('[');
  }

  dom.Element get _rootElement {
    if (_element != null) return _element!;
    final doc = html_parser.parse(content);
    _element = doc.documentElement ?? dom.Element.tag('div');
    return _element!;
  }

  dynamic get _rootJson {
    if (_jsonNode != null) return _jsonNode;
    try {
      _jsonNode = jsonDecode(content);
    } catch (_) {
      _jsonNode = null;
    }
    return _jsonNode;
  }

  /// 提取元素列表（用于 bookList / chapterList）
  List<RuleAnalyzer> getElements(String? rawRule) {
    final rule = rawRule?.trim() ?? '';
    if (rule.isEmpty) return const [];

    // 支持 || 或规则回退
    if (rule.contains('||')) {
      for (final branch in rule.split('||')) {
        final res = getElements(branch);
        if (res.isNotEmpty) return res;
      }
      return const [];
    }

    // JSON 列表提取
    if (rule.startsWith('@json:') || rule.startsWith(r'$.') || _looksLikeJson) {
      final path = rule.startsWith('@json:') ? rule.substring(6).trim() : rule;
      final val = _evalJsonPath(_rootJson, path);
      if (val is List) {
        return val
            .map(
              (item) => RuleAnalyzer(
                content: item is String ? item : jsonEncode(item),
                baseUrl: baseUrl,
                jsonNode: item,
              ),
            )
            .toList();
      }
      if (val != null) {
        return [
          RuleAnalyzer(
            content: val is String ? val : jsonEncode(val),
            baseUrl: baseUrl,
            jsonNode: val,
          ),
        ];
      }
      return const [];
    }

    // HTML/CSS 列表提取
    final cleanedRule =
        rule.startsWith('@css:') ? rule.substring(5).trim() : rule;
    final elements = _selectElements(_rootElement, cleanedRule);
    return elements
        .map(
          (e) => RuleAnalyzer(
            content: e.outerHtml,
            baseUrl: baseUrl,
            element: e,
          ),
        )
        .toList();
  }

  /// 提取字符串（用于 name / author / intro / content / url 等）
  String getString(String? rawRule, {bool isUrl = false}) {
    final rule = rawRule?.trim() ?? '';
    if (rule.isEmpty) return '';

    // 拆分正则替换 suffix: rule##regex##replacement
    String mainRule = rule;
    String? regexPattern;
    String regexReplacement = '';
    if (rule.contains('##')) {
      final parts = rule.split('##');
      mainRule = parts[0].trim();
      if (parts.length >= 2) regexPattern = parts[1];
      if (parts.length >= 3) regexReplacement = parts[2];
    }

    String value = _extractRawString(mainRule);

    if (regexPattern != null && regexPattern.isNotEmpty) {
      try {
        value = value.replaceAll(
          RegExp(regexPattern, multiLine: true),
          regexReplacement,
        );
      } catch (_) {}
    }

    value = value.trim();
    if (isUrl && value.isNotEmpty) {
      return resolveUrl(baseUrl, value);
    }
    return value;
  }

  String _extractRawString(String rule) {
    if (rule.isEmpty) return '';

    // 支持 || 回退
    if (rule.contains('||')) {
      for (final branch in rule.split('||')) {
        final v = _extractRawString(branch.trim());
        if (v.isNotEmpty) return v;
      }
      return '';
    }

    // JSON 提取
    if (rule.startsWith('@json:') || rule.startsWith(r'$.') || _looksLikeJson) {
      final path = rule.startsWith('@json:') ? rule.substring(6).trim() : rule;
      final val = _evalJsonPath(_rootJson, path);
      if (val == null) return '';
      if (val is List) return val.map((e) => e.toString()).join('\n');
      return val.toString();
    }

    // HTML 提取：按 @ 分隔层级或末尾属性
    final cleaned = rule.startsWith('@css:') ? rule.substring(5).trim() : rule;
    final parts = cleaned.split('@');
    String attr = 'text';
    final selectorParts = <String>[];

    if (parts.length == 1) {
      final p = parts.first.trim();
      if (_isAttributeToken(p)) {
        attr = p;
      } else {
        selectorParts.add(p);
      }
    } else {
      final last = parts.last.trim();
      if (_isAttributeToken(last) || !last.contains('.') && !last.contains(' ')) {
        attr = last;
        selectorParts.addAll(parts.sublist(0, parts.length - 1));
      } else {
        selectorParts.addAll(parts);
      }
    }

    List<dom.Element> current = [_rootElement];
    for (final step in selectorParts) {
      final s = step.trim();
      if (s.isEmpty) continue;
      final next = <dom.Element>[];
      for (final el in current) {
        next.addAll(_selectElements(el, s));
      }
      current = next;
      if (current.isEmpty) break;
    }

    if (current.isEmpty) return '';
    return _extractAttribute(current, attr);
  }

  bool _isAttributeToken(String token) {
    const known = {
      'text',
      'textNodes',
      'ownText',
      'html',
      'outerHtml',
      'all',
      'href',
      'src',
      'data-src',
      'data-original',
      'content',
      'title',
      'alt',
    };
    return known.contains(token);
  }

  String _extractAttribute(List<dom.Element> elements, String attr) {
    switch (attr) {
      case 'text':
      case 'all':
        return elements.map(_elementToReadableText).join('\n').trim();
      case 'ownText':
      case 'textNodes':
        return elements
            .expand((e) => e.nodes)
            .whereType<dom.Text>()
            .map((t) => t.text.trim())
            .where((t) => t.isNotEmpty)
            .join('\n');
      case 'html':
        return elements.map((e) => e.innerHtml).join('\n');
      case 'outerHtml':
        return elements.map((e) => e.outerHtml).join('\n');
      default:
        for (final e in elements) {
          final v = e.attributes[attr];
          if (v != null && v.trim().isNotEmpty) return v.trim();
        }
        return '';
    }
  }

  String _elementToReadableText(dom.Element el) {
    // 保留 <br> 和 <p> 换行，适合提取小说正文
    final rawHtml = el.innerHtml
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</div\s*>', caseSensitive: false), '\n');
    final parsed = html_parser.parseFragment(rawHtml);
    return parsed.text ?? '';
  }

  /// 支持 Legado 简写（`class.foo.0` / `id.bar` / `tag.li.1`）以及标准 CSS 选择器
  List<dom.Element> _selectElements(dom.Element root, String selector) {
    String sel = selector.trim();
    if (sel.isEmpty) return [root];

    // 检查尾部索引，如 `class.item.0` 或 `tag.a.-1`
    int? targetIndex;
    final legadoPrefix = RegExp(r'^(class|id|tag)\.([^.]+)(?:\.(-?\d+))?$');
    final match = legadoPrefix.firstMatch(sel);
    if (match != null) {
      final kind = match.group(1)!;
      final name = match.group(2)!;
      final idxStr = match.group(3);
      if (idxStr != null) targetIndex = int.tryParse(idxStr);
      if (kind == 'class') {
        sel = '.${name.trim().replaceAll(RegExp(r'\s+'), '.')}';
      } else if (kind == 'id') {
        sel = '#$name';
      } else {
        sel = name;
      }
    } else {
      // 也支持 `li.0` / `.book-item.1` 末尾数字索引
      final tailIndex = RegExp(r'^(.+?)\.(-?\d+)$').firstMatch(sel);
      if (tailIndex != null) {
        sel = tailIndex.group(1)!;
        targetIndex = int.tryParse(tailIndex.group(2)!);
      }
    }

    List<dom.Element> found;
    try {
      found = root.querySelectorAll(sel);
    } catch (_) {
      found = const [];
    }

    if (found.isEmpty) return const [];
    if (targetIndex != null) {
      final resolvedIdx =
          targetIndex < 0 ? found.length + targetIndex : targetIndex;
      if (resolvedIdx >= 0 && resolvedIdx < found.length) {
        return [found[resolvedIdx]];
      }
      return const [];
    }
    return found;
  }

  /// 轻量 JSONPath 求值器（支持 `$.a.b[0].c` / `a.b.c` / `$..title`）
  dynamic _evalJsonPath(dynamic node, String path) {
    if (node == null) return null;
    String cleaned = path.trim();
    if (cleaned.startsWith(r'$.')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith(r'$')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.isEmpty) return node;

    dynamic current = node;
    final segments = cleaned.split('.');
    for (final rawSeg in segments) {
      if (current == null) return null;
      final seg = rawSeg.trim();
      if (seg.isEmpty) continue;

      final arrayMatch = RegExp(r'^([^\[]*)\[(\d+|\*)\]$').firstMatch(seg);
      if (arrayMatch != null) {
        final key = arrayMatch.group(1)!;
        final idxToken = arrayMatch.group(2)!;
        if (key.isNotEmpty && current is Map) {
          current = current[key];
        }
        if (current is List) {
          if (idxToken == '*') {
            continue;
          }
          final idx = int.tryParse(idxToken);
          if (idx != null && idx >= 0 && idx < current.length) {
            current = current[idx];
          } else {
            return null;
          }
        } else {
          return null;
        }
      } else if (current is Map) {
        current = current[seg];
      } else if (current is List) {
        final idx = int.tryParse(seg);
        if (idx != null && idx >= 0 && idx < current.length) {
          current = current[idx];
        } else {
          // 映射提取列表内每一项的同名字段
          current = current
              .whereType<Map>()
              .map((m) => m[seg])
              .where((v) => v != null)
              .toList();
        }
      } else {
        return null;
      }
    }
    return current;
  }

  static String resolveUrl(String baseUrl, String target) {
    final trimmed = target.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('//')) {
      return 'https:$trimmed';
    }
    if (baseUrl.isEmpty) return trimmed;
    try {
      return Uri.parse(baseUrl).resolve(trimmed).toString();
    } catch (_) {
      return trimmed;
    }
  }
}
