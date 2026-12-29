import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/webdav_service.dart';
import '../../bookshelf/providers/bookshelf_provider.dart';

/// WebDAV 云端同步与备份页（对标 legado-Harmony WebDav.ets）
class WebDavPage extends ConsumerStatefulWidget {
  const WebDavPage({super.key});

  @override
  ConsumerState<WebDavPage> createState() => _WebDavPageState();
}

class _WebDavPageState extends ConsumerState<WebDavPage> {
  final _urlCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _dirCtrl = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    _dirCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final cfg = await ref.read(webDavServiceProvider).loadConfig();
    _urlCtrl.text = cfg.url;
    _userCtrl.text = cfg.username;
    _passCtrl.text = cfg.password;
    _dirCtrl.text = cfg.subDir;
  }

  WebDavConfig get _currentConfig => WebDavConfig(
        url: _urlCtrl.text.trim(),
        username: _userCtrl.text.trim(),
        password: _passCtrl.text,
        subDir: _dirCtrl.text.trim(),
      );

  Future<void> _saveOnly() async {
    await ref.read(webDavServiceProvider).saveConfig(_currentConfig);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WebDAV 配置已保存')),
      );
    }
  }

  Future<void> _runAction(Future<String> Function(WebDavConfig) fn) async {
    setState(() => _busy = true);
    try {
      final cfg = _currentConfig;
      await ref.read(webDavServiceProvider).saveConfig(cfg);
      final msg = await fn(cfg);
      ref.read(bookshelfProvider.notifier).refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失败：$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WebDAV 备份与恢复'),
        actions: [
          TextButton(onPressed: _saveOnly, child: const Text('保存配置')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _urlCtrl,
            decoration: const InputDecoration(
              labelText: 'WebDAV 服务器地址',
              hintText: 'https://dav.jianguoyun.com/dav/',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _userCtrl,
            decoration: const InputDecoration(labelText: '账号 / 邮箱'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passCtrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: '应用授权密码',
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dirCtrl,
            decoration: const InputDecoration(labelText: '远端备份子目录'),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy
                ? null
                : () => _runAction(ref.read(webDavServiceProvider).backup),
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(_busy ? '正在同步...' : '立即备份到 WebDAV'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _runAction(ref.read(webDavServiceProvider).restore),
            icon: const Icon(Icons.cloud_download_outlined),
            label: const Text('从 WebDAV 恢复最新备份'),
          ),
        ],
      ),
    );
  }
}
