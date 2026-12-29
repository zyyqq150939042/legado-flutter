import 'dart:convert';
import 'dart:typed_data';

import 'package:charset/charset.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 统一网络请求封装（支持自定义 Header、GBK/UTF-8 自动解码、POST/GET）
class LegadoHttpClient {
  LegadoHttpClient()
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            followRedirects: true,
            maxRedirects: 5,
            responseType: ResponseType.bytes,
            headers: const {
              'User-Agent':
                  'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
              'Accept':
                  'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            },
          ),
        );

  final Dio _dio;

  Dio get rawDio => _dio;

  Future<String> getText(
    String url, {
    Map<String, dynamic>? headers,
    String? forceCharset,
  }) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(headers: headers, responseType: ResponseType.bytes),
    );
    return _decodeResponse(response, forceCharset: forceCharset);
  }

  Future<String> postText(
    String url, {
    dynamic data,
    Map<String, dynamic>? headers,
    String? contentType,
    String? forceCharset,
  }) async {
    final response = await _dio.post<List<int>>(
      url,
      data: data,
      options: Options(
        headers: headers,
        contentType: contentType ?? Headers.formUrlEncodedContentType,
        responseType: ResponseType.bytes,
      ),
    );
    return _decodeResponse(response, forceCharset: forceCharset);
  }

  String _decodeResponse(
    Response<List<int>> response, {
    String? forceCharset,
  }) {
    final bytes = Uint8List.fromList(response.data ?? const <int>[]);
    if (bytes.isEmpty) return '';

    String? detected = forceCharset?.toLowerCase();
    final contentTypeHeader =
        response.headers.value('content-type')?.toLowerCase() ?? '';
    if (detected == null) {
      final match = RegExp(r'charset=([\w-]+)').firstMatch(contentTypeHeader);
      if (match != null) {
        detected = match.group(1)?.toLowerCase();
      }
    }

    // 如果响应头没指定编码，检查 HTML meta charset
    if (detected == null) {
      final headPreview = latin1.decode(
        bytes.length > 2048 ? bytes.sublist(0, 2048) : bytes,
        allowInvalid: true,
      );
      final metaMatch = RegExp(
        r'charset=["\x27]?\s*([\w-]+)',
        caseSensitive: false,
      ).firstMatch(headPreview);
      if (metaMatch != null) {
        detected = metaMatch.group(1)?.toLowerCase();
      }
    }

    if (detected != null &&
        (detected.contains('gbk') ||
            detected.contains('gb2312') ||
            detected.contains('gb18030'))) {
      try {
        return gbk.decode(bytes);
      } catch (_) {}
    }

    try {
      return utf8.decode(bytes);
    } catch (_) {
      try {
        return gbk.decode(bytes);
      } catch (_) {
        return utf8.decode(bytes, allowMalformed: true);
      }
    }
  }

  /// 解析书源的 header JSON 字符串
  static Map<String, dynamic>? parseHeaderString(String? headerStr) {
    if (headerStr == null || headerStr.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(headerStr);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return null;
  }
}

final httpClientProvider = Provider<LegadoHttpClient>(
  (ref) => LegadoHttpClient(),
);
