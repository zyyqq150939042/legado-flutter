import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../data/models/book_source.dart';

/// 书源新建与编辑页（对标 legado-Harmony AddSourcePage.ets）
class BookSourceEditPage extends ConsumerStatefulWidget {
  const BookSourceEditPage({super.key, this.initialSource});

  final BookSource? initialSource;

  @override
  ConsumerState<BookSourceEditPage> createState() => _BookSourceEditPageState();
}

class _BookSourceEditPageState extends ConsumerState<BookSourceEditPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _urlCtrl;
  late final TextEditingController _groupCtrl;
  late final TextEditingController _headerCtrl;
  late final TextEditingController _searchUrlCtrl;
  late final TextEditingController _exploreUrlCtrl;

  // 搜索规则
  late final TextEditingController _sBookListCtrl;
  late final TextEditingController _sNameCtrl;
  late final TextEditingController _sAuthorCtrl;
  late final TextEditingController _sBookUrlCtrl;
  late final TextEditingController _sCoverCtrl;

  // 详情 & 目录 & 正文规则
  late final TextEditingController _infoIntroCtrl;
  late final TextEditingController _infoTocUrlCtrl;
  late final TextEditingController _tocListCtrl;
  late final TextEditingController _tocNameCtrl;
  late final TextEditingController _tocUrlCtrl;
  late final TextEditingController _contentCtrl;
  late final TextEditingController _replaceRegexCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.initialSource;
    _nameCtrl = TextEditingController(text: s?.bookSourceName ?? '');
    _urlCtrl = TextEditingController(text: s?.bookSourceUrl ?? '');
    _groupCtrl = TextEditingController(text: s?.bookSourceGroup ?? '综合');
    _headerCtrl = TextEditingController(text: s?.header ?? '');
    _searchUrlCtrl = TextEditingController(text: s?.searchUrl ?? '');
    _exploreUrlCtrl = TextEditingController(text: s?.exploreUrl ?? '');

    _sBookListCtrl = TextEditingController(text: s?.ruleSearch?.bookList ?? '');
    _sNameCtrl = TextEditingController(text: s?.ruleSearch?.name ?? '');
    _sAuthorCtrl = TextEditingController(text: s?.ruleSearch?.author ?? '');
    _sBookUrlCtrl = TextEditingController(text: s?.ruleSearch?.bookUrl ?? '');
    _sCoverCtrl = TextEditingController(text: s?.ruleSearch?.coverUrl ?? '');

    _infoIntroCtrl = TextEditingController(text: s?.ruleBookInfo?.intro ?? '');
    _infoTocUrlCtrl = TextEditingController(text: s?.ruleBookInfo?.tocUrl ?? '');
    _tocListCtrl = TextEditingController(text: s?.ruleToc?.chapterList ?? '');
    _tocNameCtrl = TextEditingController(text: s?.ruleToc?.chapterName ?? '');
    _tocUrlCtrl = TextEditingController(text: s?.ruleToc?.chapterUrl ?? '');
    _contentCtrl = TextEditingController(text: s?.ruleContent?.content ?? '');
    _replaceRegexCtrl =
        TextEditingController(text: s?.ruleContent?.replaceRegex ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _urlCtrl,
      _groupCtrl,
      _headerCtrl,
      _searchUrlCtrl,
      _exploreUrlCtrl,
      _sBookListCtrl,
      _sNameCtrl,
      _sAuthorCtrl,
      _sBookUrlCtrl,
      _sCoverCtrl,
      _infoIntroCtrl,
      _infoTocUrlCtrl,
      _tocListCtrl,
      _tocNameCtrl,
      _tocUrlCtrl,
      _contentCtrl,
      _replaceRegexCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final source = (widget.initialSource ??
            BookSource(
              bookSourceUrl: _urlCtrl.text.trim(),
              bookSourceName: _nameCtrl.text.trim(),
            ))
        .copyWith(
      bookSourceName: _nameCtrl.text.trim(),
      bookSourceUrl: _urlCtrl.text.trim(),
      bookSourceGroup: _groupCtrl.text.trim().isEmpty
          ? '综合'
          : _groupCtrl.text.trim(),
      header: _headerCtrl.text.trim(),
      searchUrl: _searchUrlCtrl.text.trim(),
      exploreUrl: _exploreUrlCtrl.text.trim(),
      ruleSearch: SearchRule(
        bookList: _sBookListCtrl.text.trim(),
        name: _sNameCtrl.text.trim(),
        author: _sAuthorCtrl.text.trim(),
        bookUrl: _sBookUrlCtrl.text.trim(),
        coverUrl: _sCoverCtrl.text.trim(),
      ),
      ruleBookInfo: BookInfoRule(
        intro: _infoIntroCtrl.text.trim(),
        tocUrl: _infoTocUrlCtrl.text.trim(),
      ),
      ruleToc: TocRule(
        chapterList: _tocListCtrl.text.trim(),
        chapterName: _tocNameCtrl.text.trim(),
        chapterUrl: _tocUrlCtrl.text.trim(),
      ),
      ruleContent: ContentRule(
        content: _contentCtrl.text.trim(),
        replaceRegex: _replaceRegexCtrl.text.trim(),
      ),
    );

    await ref.read(bookSourceDaoProvider).upsertSource(source);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialSource == null ? '新建书源' : '编辑书源'),
        actions: [
          FilledButton(
            onPressed: _save,
            child: const Text('保存'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _section('基本信息'),
            _field(_nameCtrl, '书源名称 *', required: true),
            _field(_urlCtrl, '书源 URL (唯一标识) *', required: true),
            _field(_groupCtrl, '书源分组'),
            _field(_headerCtrl, '自定义请求头 (JSON)', maxLines: 2),
            _field(_searchUrlCtrl, '搜索地址 (支持 {{key}} 与 {{page}})'),
            _field(_exploreUrlCtrl, '发现地址 (格式：名称::URL，多行分隔)', maxLines: 3),
            const SizedBox(height: 12),
            _section('搜索规则 (ruleSearch)'),
            _field(_sBookListCtrl, '书籍列表规则 (bookList)'),
            _field(_sNameCtrl, '书名规则 (name)'),
            _field(_sAuthorCtrl, '作者规则 (author)'),
            _field(_sBookUrlCtrl, '详情页 URL 规则 (bookUrl)'),
            _field(_sCoverCtrl, '封面 URL 规则 (coverUrl)'),
            const SizedBox(height: 12),
            _section('详情与目录规则 (ruleBookInfo / ruleToc)'),
            _field(_infoIntroCtrl, '简介规则 (intro)'),
            _field(_infoTocUrlCtrl, '目录页地址规则 (tocUrl)'),
            _field(_tocListCtrl, '章节列表规则 (chapterList)'),
            _field(_tocNameCtrl, '章节名规则 (chapterName)'),
            _field(_tocUrlCtrl, '章节 URL 规则 (chapterUrl)'),
            const SizedBox(height: 12),
            _section('正文规则 (ruleContent)'),
            _field(_contentCtrl, '正文内容规则 (content)'),
            _field(_replaceRegexCtrl, '正文净化正则 (replaceRegex)'),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    bool required = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? '请填写$label' : null
            : null,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
