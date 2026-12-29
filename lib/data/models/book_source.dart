import 'dart:convert';

/// 搜索规则（对齐 SearchRule.ets）
class SearchRule {
  const SearchRule({
    this.checkKeyWord,
    this.bookList,
    this.name,
    this.author,
    this.intro,
    this.kind,
    this.lastChapter,
    this.updateTime,
    this.bookUrl,
    this.coverUrl,
    this.wordCount,
  });

  final String? checkKeyWord;
  final String? bookList;
  final String? name;
  final String? author;
  final String? intro;
  final String? kind;
  final String? lastChapter;
  final String? updateTime;
  final String? bookUrl;
  final String? coverUrl;
  final String? wordCount;

  Map<String, dynamic> toJson() => {
        if (checkKeyWord != null) 'checkKeyWord': checkKeyWord,
        if (bookList != null) 'bookList': bookList,
        if (name != null) 'name': name,
        if (author != null) 'author': author,
        if (intro != null) 'intro': intro,
        if (kind != null) 'kind': kind,
        if (lastChapter != null) 'lastChapter': lastChapter,
        if (updateTime != null) 'updateTime': updateTime,
        if (bookUrl != null) 'bookUrl': bookUrl,
        if (coverUrl != null) 'coverUrl': coverUrl,
        if (wordCount != null) 'wordCount': wordCount,
      };

  factory SearchRule.fromJson(Map<String, dynamic> json) => SearchRule(
        checkKeyWord: json['checkKeyWord']?.toString(),
        bookList: json['bookList']?.toString(),
        name: json['name']?.toString(),
        author: json['author']?.toString(),
        intro: json['intro']?.toString(),
        kind: json['kind']?.toString(),
        lastChapter: json['lastChapter']?.toString(),
        updateTime: json['updateTime']?.toString(),
        bookUrl: json['bookUrl']?.toString(),
        coverUrl: json['coverUrl']?.toString(),
        wordCount: json['wordCount']?.toString(),
      );
}

/// 发现规则（对齐 ExploreRule.ets）
class ExploreRule {
  const ExploreRule({
    this.bookList,
    this.name,
    this.author,
    this.intro,
    this.kind,
    this.lastChapter,
    this.updateTime,
    this.bookUrl,
    this.coverUrl,
    this.wordCount,
  });

  final String? bookList;
  final String? name;
  final String? author;
  final String? intro;
  final String? kind;
  final String? lastChapter;
  final String? updateTime;
  final String? bookUrl;
  final String? coverUrl;
  final String? wordCount;

  Map<String, dynamic> toJson() => {
        if (bookList != null) 'bookList': bookList,
        if (name != null) 'name': name,
        if (author != null) 'author': author,
        if (intro != null) 'intro': intro,
        if (kind != null) 'kind': kind,
        if (lastChapter != null) 'lastChapter': lastChapter,
        if (updateTime != null) 'updateTime': updateTime,
        if (bookUrl != null) 'bookUrl': bookUrl,
        if (coverUrl != null) 'coverUrl': coverUrl,
        if (wordCount != null) 'wordCount': wordCount,
      };

  factory ExploreRule.fromJson(Map<String, dynamic> json) => ExploreRule(
        bookList: json['bookList']?.toString(),
        name: json['name']?.toString(),
        author: json['author']?.toString(),
        intro: json['intro']?.toString(),
        kind: json['kind']?.toString(),
        lastChapter: json['lastChapter']?.toString(),
        updateTime: json['updateTime']?.toString(),
        bookUrl: json['bookUrl']?.toString(),
        coverUrl: json['coverUrl']?.toString(),
        wordCount: json['wordCount']?.toString(),
      );
}

/// 详情页规则（对齐 BookInfoRule.ets）
class BookInfoRule {
  const BookInfoRule({
    this.init,
    this.name,
    this.author,
    this.intro,
    this.kind,
    this.lastChapter,
    this.updateTime,
    this.coverUrl,
    this.tocUrl,
    this.wordCount,
  });

  final String? init;
  final String? name;
  final String? author;
  final String? intro;
  final String? kind;
  final String? lastChapter;
  final String? updateTime;
  final String? coverUrl;
  final String? tocUrl;
  final String? wordCount;

  Map<String, dynamic> toJson() => {
        if (init != null) 'init': init,
        if (name != null) 'name': name,
        if (author != null) 'author': author,
        if (intro != null) 'intro': intro,
        if (kind != null) 'kind': kind,
        if (lastChapter != null) 'lastChapter': lastChapter,
        if (updateTime != null) 'updateTime': updateTime,
        if (coverUrl != null) 'coverUrl': coverUrl,
        if (tocUrl != null) 'tocUrl': tocUrl,
        if (wordCount != null) 'wordCount': wordCount,
      };

  factory BookInfoRule.fromJson(Map<String, dynamic> json) => BookInfoRule(
        init: json['init']?.toString(),
        name: json['name']?.toString(),
        author: json['author']?.toString(),
        intro: json['intro']?.toString(),
        kind: json['kind']?.toString(),
        lastChapter: json['lastChapter']?.toString(),
        updateTime: json['updateTime']?.toString(),
        coverUrl: json['coverUrl']?.toString(),
        tocUrl: json['tocUrl']?.toString(),
        wordCount: json['wordCount']?.toString(),
      );
}

/// 目录规则（对齐 TocRule.ets）
class TocRule {
  const TocRule({
    this.chapterList,
    this.chapterName,
    this.chapterUrl,
    this.isVolume,
    this.isVip,
    this.updateTime,
    this.nextTocUrl,
  });

  final String? chapterList;
  final String? chapterName;
  final String? chapterUrl;
  final String? isVolume;
  final String? isVip;
  final String? updateTime;
  final String? nextTocUrl;

  Map<String, dynamic> toJson() => {
        if (chapterList != null) 'chapterList': chapterList,
        if (chapterName != null) 'chapterName': chapterName,
        if (chapterUrl != null) 'chapterUrl': chapterUrl,
        if (isVolume != null) 'isVolume': isVolume,
        if (isVip != null) 'isVip': isVip,
        if (updateTime != null) 'updateTime': updateTime,
        if (nextTocUrl != null) 'nextTocUrl': nextTocUrl,
      };

  factory TocRule.fromJson(Map<String, dynamic> json) => TocRule(
        chapterList: json['chapterList']?.toString(),
        chapterName: json['chapterName']?.toString(),
        chapterUrl: json['chapterUrl']?.toString(),
        isVolume: json['isVolume']?.toString(),
        isVip: json['isVip']?.toString(),
        updateTime: json['updateTime']?.toString(),
        nextTocUrl: json['nextTocUrl']?.toString(),
      );
}

/// 正文规则（对齐 ContentRule.ets）
class ContentRule {
  const ContentRule({
    this.content,
    this.title,
    this.nextContentUrl,
    this.replaceRegex,
    this.imageStyle,
  });

  final String? content;
  final String? title;
  final String? nextContentUrl;
  final String? replaceRegex;
  final String? imageStyle;

  Map<String, dynamic> toJson() => {
        if (content != null) 'content': content,
        if (title != null) 'title': title,
        if (nextContentUrl != null) 'nextContentUrl': nextContentUrl,
        if (replaceRegex != null) 'replaceRegex': replaceRegex,
        if (imageStyle != null) 'imageStyle': imageStyle,
      };

  factory ContentRule.fromJson(Map<String, dynamic> json) => ContentRule(
        content: json['content']?.toString(),
        title: json['title']?.toString(),
        nextContentUrl: json['nextContentUrl']?.toString(),
        replaceRegex: json['replaceRegex']?.toString(),
        imageStyle: json['imageStyle']?.toString(),
      );
}

/// 书源实体（完全兼容 Legado 3.0 与 legado-Harmony BookSource.ets）
class BookSource {
  const BookSource({
    required this.bookSourceUrl,
    required this.bookSourceName,
    this.bookSourceGroup = '综合',
    this.bookSourceType = 0,
    this.bookSourceGrade = 2,
    this.bookSourceScore = '',
    this.bookUrlPattern = '',
    this.customOrder = 0,
    this.enabled = true,
    this.enabledExplore = true,
    this.enabledCookieJar = true,
    this.header = '',
    this.bookSourceComment = '',
    this.lastUpdateTime = 0,
    this.respondTime = 180000,
    this.weight = 0,
    this.exploreUrl = '',
    this.searchUrl = '',
    this.ruleExplore,
    this.ruleSearch,
    this.ruleBookInfo,
    this.ruleToc,
    this.ruleContent,
    this.isTop = false,
  });

  final String bookSourceUrl;
  final String bookSourceName;
  final String bookSourceGroup;
  final int bookSourceType;
  final int bookSourceGrade;
  final String bookSourceScore;
  final String bookUrlPattern;
  final int customOrder;
  final bool enabled;
  final bool enabledExplore;
  final bool enabledCookieJar;
  final String header;
  final String bookSourceComment;
  final int lastUpdateTime;
  final int respondTime;
  final int weight;
  final String exploreUrl;
  final String searchUrl;
  final ExploreRule? ruleExplore;
  final SearchRule? ruleSearch;
  final BookInfoRule? ruleBookInfo;
  final TocRule? ruleToc;
  final ContentRule? ruleContent;
  final bool isTop;

  /// 解析发现频道列表（支持 `名称::URL` 按行或 `&&` 分隔，及 JSON 数组格式）
  List<ExploreKind> get exploreKinds {
    final raw = exploreUrl.trim();
    if (raw.isEmpty) return const [];
    final results = <ExploreKind>[];
    if (raw.startsWith('[')) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final title = (item['title'] ?? '').toString().trim();
            final url = (item['url'] ?? '').toString().trim();
            if (title.isNotEmpty) {
              results.add(ExploreKind(title: title, url: url));
            }
          }
        }
        return results;
      } catch (_) {}
    }

    final parts = raw.split(RegExp(r'[\n&]{1,2}'));
    for (final part in parts) {
      final line = part.trim();
      if (line.isEmpty) continue;
      final splitIdx = line.indexOf('::');
      if (splitIdx != -1) {
        results.add(ExploreKind(
          title: line.substring(0, splitIdx).trim(),
          url: line.substring(splitIdx + 2).trim(),
        ));
      } else {
        results.add(ExploreKind(title: line, url: ''));
      }
    }
    return results;
  }

  BookSource copyWith({
    String? bookSourceUrl,
    String? bookSourceName,
    String? bookSourceGroup,
    int? bookSourceType,
    int? bookSourceGrade,
    String? bookSourceScore,
    String? bookUrlPattern,
    int? customOrder,
    bool? enabled,
    bool? enabledExplore,
    bool? enabledCookieJar,
    String? header,
    String? bookSourceComment,
    int? lastUpdateTime,
    int? respondTime,
    int? weight,
    String? exploreUrl,
    String? searchUrl,
    ExploreRule? ruleExplore,
    SearchRule? ruleSearch,
    BookInfoRule? ruleBookInfo,
    TocRule? ruleToc,
    ContentRule? ruleContent,
    bool? isTop,
  }) {
    return BookSource(
      bookSourceUrl: bookSourceUrl ?? this.bookSourceUrl,
      bookSourceName: bookSourceName ?? this.bookSourceName,
      bookSourceGroup: bookSourceGroup ?? this.bookSourceGroup,
      bookSourceType: bookSourceType ?? this.bookSourceType,
      bookSourceGrade: bookSourceGrade ?? this.bookSourceGrade,
      bookSourceScore: bookSourceScore ?? this.bookSourceScore,
      bookUrlPattern: bookUrlPattern ?? this.bookUrlPattern,
      customOrder: customOrder ?? this.customOrder,
      enabled: enabled ?? this.enabled,
      enabledExplore: enabledExplore ?? this.enabledExplore,
      enabledCookieJar: enabledCookieJar ?? this.enabledCookieJar,
      header: header ?? this.header,
      bookSourceComment: bookSourceComment ?? this.bookSourceComment,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      respondTime: respondTime ?? this.respondTime,
      weight: weight ?? this.weight,
      exploreUrl: exploreUrl ?? this.exploreUrl,
      searchUrl: searchUrl ?? this.searchUrl,
      ruleExplore: ruleExplore ?? this.ruleExplore,
      ruleSearch: ruleSearch ?? this.ruleSearch,
      ruleBookInfo: ruleBookInfo ?? this.ruleBookInfo,
      ruleToc: ruleToc ?? this.ruleToc,
      ruleContent: ruleContent ?? this.ruleContent,
      isTop: isTop ?? this.isTop,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookSourceUrl': bookSourceUrl,
      'bookSourceName': bookSourceName,
      'bookSourceGroup': bookSourceGroup,
      'bookSourceType': bookSourceType,
      'bookSourceGrade': bookSourceGrade,
      'bookSourceScore': bookSourceScore,
      'bookUrlPattern': bookUrlPattern,
      'customOrder': customOrder,
      'enabled': enabled,
      'enabledExplore': enabledExplore,
      'enabledCookieJar': enabledCookieJar,
      'header': header,
      'bookSourceComment': bookSourceComment,
      'lastUpdateTime': lastUpdateTime,
      'respondTime': respondTime,
      'weight': weight,
      'exploreUrl': exploreUrl,
      'searchUrl': searchUrl,
      if (ruleExplore != null) 'ruleExplore': ruleExplore!.toJson(),
      if (ruleSearch != null) 'ruleSearch': ruleSearch!.toJson(),
      if (ruleBookInfo != null) 'ruleBookInfo': ruleBookInfo!.toJson(),
      if (ruleToc != null) 'ruleToc': ruleToc!.toJson(),
      if (ruleContent != null) 'ruleContent': ruleContent!.toJson(),
      'isTop': isTop,
    };
  }

  factory BookSource.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? parseRule(dynamic raw) {
      if (raw == null) return null;
      if (raw is Map<String, dynamic>) return raw;
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) return decoded;
        } catch (_) {}
      }
      return null;
    }

    final exploreMap = parseRule(json['ruleExplore']);
    final searchMap = parseRule(json['ruleSearch']);
    final infoMap = parseRule(json['ruleBookInfo']);
    final tocMap = parseRule(json['ruleToc']);
    final contentMap = parseRule(json['ruleContent']);

    return BookSource(
      bookSourceUrl: (json['bookSourceUrl'] ?? '').toString(),
      bookSourceName: (json['bookSourceName'] ?? '').toString(),
      bookSourceGroup: (json['bookSourceGroup'] ?? '综合').toString(),
      bookSourceType: _asInt(json['bookSourceType'], 0),
      bookSourceGrade: _asInt(json['bookSourceGrade'], 2),
      bookSourceScore: (json['bookSourceScore'] ?? '').toString(),
      bookUrlPattern: (json['bookUrlPattern'] ?? '').toString(),
      customOrder: _asInt(json['customOrder'], 0),
      enabled: _asBool(json['enabled'], true),
      enabledExplore: _asBool(json['enabledExplore'], true),
      enabledCookieJar: _asBool(json['enabledCookieJar'], true),
      header: (json['header'] ?? '').toString(),
      bookSourceComment: (json['bookSourceComment'] ?? '').toString(),
      lastUpdateTime: _asInt(json['lastUpdateTime'], 0),
      respondTime: _asInt(json['respondTime'], 180000),
      weight: _asInt(json['weight'], 0),
      exploreUrl: (json['exploreUrl'] ?? '').toString(),
      searchUrl: (json['searchUrl'] ?? '').toString(),
      ruleExplore: exploreMap != null ? ExploreRule.fromJson(exploreMap) : null,
      ruleSearch: searchMap != null ? SearchRule.fromJson(searchMap) : null,
      ruleBookInfo: infoMap != null ? BookInfoRule.fromJson(infoMap) : null,
      ruleToc: tocMap != null ? TocRule.fromJson(tocMap) : null,
      ruleContent: contentMap != null ? ContentRule.fromJson(contentMap) : null,
      isTop: _asBool(json['isTop'], false),
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'bookSourceUrl': bookSourceUrl,
      'bookSourceName': bookSourceName,
      'bookSourceGroup': bookSourceGroup,
      'bookSourceType': bookSourceType,
      'bookSourceGrade': bookSourceGrade,
      'bookSourceScore': bookSourceScore,
      'bookUrlPattern': bookUrlPattern,
      'customOrder': customOrder,
      'enabled': enabled ? 1 : 0,
      'enabledExplore': enabledExplore ? 1 : 0,
      'enabledCookieJar': enabledCookieJar ? 1 : 0,
      'header': header,
      'bookSourceComment': bookSourceComment,
      'lastUpdateTime': lastUpdateTime,
      'respondTime': respondTime,
      'weight': weight,
      'exploreUrl': exploreUrl,
      'searchUrl': searchUrl,
      'ruleExplore': ruleExplore != null ? jsonEncode(ruleExplore!.toJson()) : '',
      'ruleSearch': ruleSearch != null ? jsonEncode(ruleSearch!.toJson()) : '',
      'ruleBookInfo':
          ruleBookInfo != null ? jsonEncode(ruleBookInfo!.toJson()) : '',
      'ruleToc': ruleToc != null ? jsonEncode(ruleToc!.toJson()) : '',
      'ruleContent':
          ruleContent != null ? jsonEncode(ruleContent!.toJson()) : '',
      'isTop': isTop ? 1 : 0,
    };
  }

  factory BookSource.fromDbMap(Map<String, dynamic> map) =>
      BookSource.fromJson(map);

  static int _asInt(dynamic v, int fallback) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static bool _asBool(dynamic v, bool fallback) {
    if (v is bool) return v;
    if (v is int) return v == 1;
    if (v is String) return v.toLowerCase() == 'true' || v == '1';
    return fallback;
  }
}

class ExploreKind {
  const ExploreKind({required this.title, required this.url});
  final String title;
  final String url;
}
