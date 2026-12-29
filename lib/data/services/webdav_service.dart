import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/dao/book_dao.dart';
import '../../core/database/dao/book_source_dao.dart';
import '../../core/database/dao/replace_rule_dao.dart';
import '../../core/database/database_providers.dart';
import '../models/book.dart';
import '../models/book_source.dart';
import '../models/replace_rule.dart';

class WebDavConfig {
  const WebDavConfig({
    this.url = 'https://dav.jianguoyun.com/dav/',
    this.username = '',
    this.password = '',
    this.subDir = 'legado_flutter',
  });

  final String url;
  final String username;
  final String password;
  final String subDir;

  bool get isValid =>
      url.trim().isNotEmpty &&
      username.trim().isNotEmpty &&
      password.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
        'url': url,
        'username': username,
        'password': password,
        'subDir': subDir,
      };

  factory WebDavConfig.fromJson(Map<String, dynamic> json) => WebDavConfig(
        url: (json['url'] ?? 'https://dav.jianguoyun.com/dav/').toString(),
        username: (json['username'] ?? '').toString(),
        password: (json['password'] ?? '').toString(),
        subDir: (json['subDir'] ?? 'legado_flutter').toString(),
      );
}

/// WebDAV 备份与恢复服务（对标 legado-Harmony WebDav.ets）
class WebDavService {
  WebDavService({
    required BookDao bookDao,
    required BookSourceDao sourceDao,
    required ReplaceRuleDao replaceDao,
  })  : _bookDao = bookDao,
        _sourceDao = sourceDao,
        _replaceDao = replaceDao;

  final BookDao _bookDao;
  final BookSourceDao _sourceDao;
  final ReplaceRuleDao _replaceDao;

  Future<WebDavConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefWebDavConfig);
    if (raw == null || raw.isEmpty) return const WebDavConfig();
    try {
      return WebDavConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const WebDavConfig();
    }
  }

  Future<void> saveConfig(WebDavConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefWebDavConfig,
      jsonEncode(config.toJson()),
    );
  }

  String _backupEndpoint(WebDavConfig config) {
    final base = config.url.endsWith('/') ? config.url : '${config.url}/';
    final sub = config.subDir.trim().replaceAll('/', '');
    return sub.isEmpty
        ? '${base}legado_backup.json'
        : '$base$sub/legado_backup.json';
  }

  Map<String, String> _authHeaders(WebDavConfig config) {
    final token =
        base64Encode(utf8.encode('${config.username}:${config.password}'));
    return {'Authorization': 'Basic $token'};
  }

  /// 一键备份书架、书源与替换规则到 WebDAV
  Future<String> backup(WebDavConfig config) async {
    if (!config.isValid) {
      throw Exception('请先完善 WebDAV 服务器地址、账号与密码');
    }
    final dio = Dio(BaseOptions(headers: _authHeaders(config)));

    // 尝试创建子目录（MKCOL，已存在则忽略）
    final base = config.url.endsWith('/') ? config.url : '${config.url}/';
    final sub = config.subDir.trim().replaceAll('/', '');
    if (sub.isNotEmpty) {
      try {
        await dio.request('$base$sub/', options: Options(method: 'MKCOL'));
      } catch (_) {}
    }

    final books = await _bookDao.getBookshelfBooks();
    final sources = await _sourceDao.getAllSources();
    final rules = await _replaceDao.getAllRules();

    final payload = {
      'version': AppConstants.appVersion,
      'backupTime': DateTime.now().toIso8601String(),
      'books': books.map((b) => b.toDbMap()).toList(),
      'bookSources': sources.map((s) => s.toJson()).toList(),
      'replaceRules': rules.map((r) => r.toDbMap()).toList(),
    };

    final target = _backupEndpoint(config);
    await dio.put(
      target,
      data: utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
      options: Options(contentType: 'application/json'),
    );

    return '已成功备份 ${books.length} 本书、${sources.length} 个书源、${rules.length} 条净化规则';
  }

  /// 从 WebDAV 恢复最新备份
  Future<String> restore(WebDavConfig config) async {
    if (!config.isValid) {
      throw Exception('请先完善 WebDAV 服务器地址、账号与密码');
    }
    final dio = Dio(BaseOptions(headers: _authHeaders(config)));
    final target = _backupEndpoint(config);
    final res = await dio.get<String>(
      target,
      options: Options(responseType: ResponseType.plain),
    );
    final decoded = jsonDecode(res.data ?? '{}') as Map<String, dynamic>;

    int bookCount = 0;
    if (decoded['books'] is List) {
      for (final item in decoded['books'] as List) {
        if (item is Map<String, dynamic>) {
          await _bookDao.upsertBook(Book.fromDbMap(item));
          bookCount++;
        }
      }
    }

    int sourceCount = 0;
    if (decoded['bookSources'] is List) {
      final list = (decoded['bookSources'] as List)
          .whereType<Map<String, dynamic>>()
          .map(BookSource.fromJson)
          .toList();
      sourceCount = await _sourceDao.upsertSources(list);
    }

    int ruleCount = 0;
    if (decoded['replaceRules'] is List) {
      for (final item in decoded['replaceRules'] as List) {
        if (item is Map<String, dynamic>) {
          await _replaceDao.upsertRule(ReplaceRule.fromDbMap(item));
          ruleCount++;
        }
      }
    }

    return '已恢复 $bookCount 本书、$sourceCount 个书源、$ruleCount 条净化规则';
  }
}

final webDavServiceProvider = Provider<WebDavService>(
  (ref) => WebDavService(
    bookDao: ref.watch(bookDaoProvider),
    sourceDao: ref.watch(bookSourceDaoProvider),
    replaceDao: ref.watch(replaceRuleDaoProvider),
  ),
);
