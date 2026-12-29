/// 订阅源模型（对标 legado-Harmony rssSources.ets）
class RssSource {
  const RssSource({
    this.id,
    this.sourceType = 1,
    required this.sourceName,
    required this.sourceUrl,
    this.sourceIcon = '',
    this.sourceGroup = '资讯',
    this.sourceComment = '',
    this.enabled = true,
    this.header = '',
    this.sortUrl = '',
    this.singleUrl = true,
    this.lastUpdateTime = 0,
    this.customOrder = 0,
    this.ruleArticles = '',
    this.ruleTitle = '',
    this.ruleLink = '',
    this.rulePubDate = '',
    this.ruleDescription = '',
    this.ruleImage = '',
    this.ruleContent = '',
  });

  final int? id;

  /// 0: 常规网站, 1: RSS/Atom 订阅源
  final int sourceType;
  final String sourceName;
  final String sourceUrl;
  final String sourceIcon;
  final String sourceGroup;
  final String sourceComment;
  final bool enabled;
  final String header;
  final String sortUrl;
  final bool singleUrl;
  final int lastUpdateTime;
  final int customOrder;

  /// 可选自定义 HTML 抓取规则（当目标不是标准 RSS XML 时生效）
  final String ruleArticles;
  final String ruleTitle;
  final String ruleLink;
  final String rulePubDate;
  final String ruleDescription;
  final String ruleImage;
  final String ruleContent;

  RssSource copyWith({
    int? id,
    int? sourceType,
    String? sourceName,
    String? sourceUrl,
    String? sourceIcon,
    String? sourceGroup,
    String? sourceComment,
    bool? enabled,
    String? header,
    String? sortUrl,
    bool? singleUrl,
    int? lastUpdateTime,
    int? customOrder,
    String? ruleArticles,
    String? ruleTitle,
    String? ruleLink,
    String? rulePubDate,
    String? ruleDescription,
    String? ruleImage,
    String? ruleContent,
  }) {
    return RssSource(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceIcon: sourceIcon ?? this.sourceIcon,
      sourceGroup: sourceGroup ?? this.sourceGroup,
      sourceComment: sourceComment ?? this.sourceComment,
      enabled: enabled ?? this.enabled,
      header: header ?? this.header,
      sortUrl: sortUrl ?? this.sortUrl,
      singleUrl: singleUrl ?? this.singleUrl,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      customOrder: customOrder ?? this.customOrder,
      ruleArticles: ruleArticles ?? this.ruleArticles,
      ruleTitle: ruleTitle ?? this.ruleTitle,
      ruleLink: ruleLink ?? this.ruleLink,
      rulePubDate: rulePubDate ?? this.rulePubDate,
      ruleDescription: ruleDescription ?? this.ruleDescription,
      ruleImage: ruleImage ?? this.ruleImage,
      ruleContent: ruleContent ?? this.ruleContent,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'sourceType': sourceType,
      'sourceName': sourceName,
      'sourceUrl': sourceUrl,
      'sourceIcon': sourceIcon,
      'sourceGroup': sourceGroup,
      'sourceComment': sourceComment,
      'enabled': enabled ? 1 : 0,
      'header': header,
      'sortUrl': sortUrl,
      'singleUrl': singleUrl ? 1 : 0,
      'lastUpdateTime': lastUpdateTime,
      'customOrder': customOrder,
      'ruleArticles': ruleArticles,
      'ruleTitle': ruleTitle,
      'ruleLink': ruleLink,
      'rulePubDate': rulePubDate,
      'ruleDescription': ruleDescription,
      'ruleImage': ruleImage,
      'ruleContent': ruleContent,
    };
  }

  factory RssSource.fromDbMap(Map<String, dynamic> map) {
    return RssSource(
      id: map['id'] as int?,
      sourceType: (map['sourceType'] ?? 1) as int,
      sourceName: (map['sourceName'] ?? '').toString(),
      sourceUrl: (map['sourceUrl'] ?? '').toString(),
      sourceIcon: (map['sourceIcon'] ?? '').toString(),
      sourceGroup: (map['sourceGroup'] ?? '资讯').toString(),
      sourceComment: (map['sourceComment'] ?? '').toString(),
      enabled: (map['enabled'] ?? 1) == 1 || map['enabled'] == true,
      header: (map['header'] ?? '').toString(),
      sortUrl: (map['sortUrl'] ?? '').toString(),
      singleUrl: (map['singleUrl'] ?? 1) == 1 || map['singleUrl'] == true,
      lastUpdateTime: (map['lastUpdateTime'] ?? 0) as int,
      customOrder: (map['customOrder'] ?? 0) as int,
      ruleArticles: (map['ruleArticles'] ?? '').toString(),
      ruleTitle: (map['ruleTitle'] ?? '').toString(),
      ruleLink: (map['ruleLink'] ?? '').toString(),
      rulePubDate: (map['rulePubDate'] ?? '').toString(),
      ruleDescription: (map['ruleDescription'] ?? '').toString(),
      ruleImage: (map['ruleImage'] ?? '').toString(),
      ruleContent: (map['ruleContent'] ?? '').toString(),
    );
  }
}

class RssArticle {
  const RssArticle({
    required this.origin,
    required this.title,
    required this.link,
    this.pubDate = '',
    this.description = '',
    this.content = '',
    this.image = '',
  });

  final String origin;
  final String title;
  final String link;
  final String pubDate;
  final String description;
  final String content;
  final String image;
}
