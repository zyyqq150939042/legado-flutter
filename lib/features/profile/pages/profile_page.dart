import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/date_utils.dart';

/// 我的/个人中心页面（对标 legado-Harmony MyCenter.ets）
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  int _bookCount = 0;
  int _sourceCount = 0;
  int _readSeconds = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final books = await ref.read(bookDaoProvider).countAllBooks();
    final sources = await ref.read(bookSourceDaoProvider).getAllSources();
    final prefs = await SharedPreferences.getInstance();
    final seconds = prefs.getInt(AppConstants.prefTotalReadSeconds) ?? 0;
    if (mounted) {
      setState(() {
        _bookCount = books;
        _sourceCount = sources.length;
        _readSeconds = seconds;
      });
    }
  }

  Future<void> _clearCache() async {
    final affected = await ref.read(bookDaoProvider).clearOnlineChapterCache();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已清理 $affected 章在线缓存正文（保留本地书籍）')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(appThemeProvider).themeMode;
    final modeLabel = switch (themeMode) {
      ThemeMode.system => '跟随系统昼夜',
      ThemeMode.light => '浅色模式',
      ThemeMode.dark => '深色模式',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // 顶部统计卡片（对标 readStatistics.ets）
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: cs.primaryContainer,
                          child: Icon(
                            Icons.auto_stories,
                            color: cs.primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              AppConstants.appName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Flutter 跨平台重构版 · v${AppConstants.appVersion}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatTile(value: '$_bookCount', label: '书架藏书'),
                        _StatTile(value: '$_sourceCount', label: '书源数量'),
                        _StatTile(
                          value: AppDateUtils.formatDuration(_readSeconds),
                          label: '累计阅读',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 核心管理功能
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.source_outlined, color: cs.primary),
                    title: const Text('书源管理'),
                    subtitle: const Text('导入、编辑、启用或调试 Legado 书源'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await context.push('/book-sources');
                      _loadStats();
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.cleaning_services_outlined,
                      color: cs.primary,
                    ),
                    title: const Text('替换净化'),
                    subtitle: const Text('正则去除网页广告、修复排版'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/replace-rules'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.history, color: cs.primary),
                    title: const Text('阅读历史'),
                    subtitle: const Text('查看最近浏览与阅读记录'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/history'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 外观与数据同步
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.palette_outlined, color: cs.primary),
                    title: const Text('主题设置'),
                    subtitle: Text('当前：$modeLabel · 5 套经典主题色与自定义配色'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/theme-config'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.cloud_sync_outlined, color: cs.primary),
                    title: const Text('WebDAV 备份与恢复'),
                    subtitle: const Text('云端同步书架、书源与替换规则'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/webdav'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.delete_sweep_outlined, color: cs.primary),
                    title: const Text('清理在线正文缓存'),
                    subtitle: const Text('释放章节缓存空间，不影响本地书籍'),
                    onTap: _clearCache,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 关于
            Card(
              child: ListTile(
                leading: Icon(Icons.info_outline, color: cs.primary),
                title: const Text('关于开源阅读 Flutter'),
                subtitle: const Text('基于 legado-Harmony 架构重构 · Android & iOS'),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: AppConstants.appName,
                    applicationVersion: AppConstants.appVersion,
                    children: const [
                      Text(
                        '基于 legado-Harmony 开源架构使用 Flutter + Riverpod + Sqflite + GoRouter + Dio 重构的跨平台阅读器。',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(appThemeProvider).themeMode;
    final modeLabel = switch (themeMode) {
      ThemeMode.system => '跟随系统昼夜',
      ThemeMode.light => '浅色模式',
      ThemeMode.dark => '深色模式',
    };
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
