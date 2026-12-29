import 'dart:convert';
import 'dart:typed_data';

import 'package:charset/charset.dart';

class TextUtils {
  TextUtils._();

  /// 自动检测并解码字节流（支持 UTF-8 BOM / UTF-16 / UTF-8 / GBK）
  static ({String text, String charset}) decodeBytesSmart(Uint8List bytes) {
    if (bytes.isEmpty) return (text: '', charset: 'utf-8');

    // UTF-8 BOM
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return (
        text: utf8.decode(bytes.sublist(3), allowMalformed: true),
        charset: 'utf-8',
      );
    }

    // UTF-16 LE BOM
    if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
      return (
        text: utf16.decode(bytes),
        charset: 'utf-16le',
      );
    }

    // UTF-16 BE BOM
    if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
      return (
        text: utf16.decode(bytes),
        charset: 'utf-16be',
      );
    }

    // 尝试严格 UTF-8
    try {
      return (text: utf8.decode(bytes, allowMalformed: false), charset: 'utf-8');
    } catch (_) {
      // 回退 GBK（中文 TXT 最常见编码）
      try {
        return (text: gbk.decode(bytes), charset: 'gbk');
      } catch (_) {
        return (
          text: utf8.decode(bytes, allowMalformed: true),
          charset: 'utf-8',
        );
      }
    }
  }

  /// 清理正文空白并规范化段落
  static String formatChapterContent(
    String raw, {
    bool indentParagraphs = true,
  }) {
    final normalized = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u00A0', ' ')
        .replaceAll('&nbsp;', ' ');

    final lines = normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => indentParagraphs ? '　　$line' : line)
        .toList();

    return lines.join('\n');
  }

  static String formatWordCount(int chars) {
    if (chars < 1000) return '$chars字';
    if (chars < 10000) return '${(chars / 1000).toStringAsFixed(1)}千字';
    return '${(chars / 10000).toStringAsFixed(1)}万字';
  }
}
