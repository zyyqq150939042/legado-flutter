/// 书籍模型（对标 legado-Harmony Books.ets）
class Book {
  const Book({
    this.id,
    required this.bookUrl,
    this.tocUrl = '',
    this.origin = 'local',
    this.originName = '本地书籍',
    required this.bookName,
    this.author = '未知作者',
    this.kind = '',
    this.customTag = '',
    this.coverUrl = '',
    this.customCoverUrl = '',
    this.intro = '',
    this.customIntro = '',
    this.charset = 'utf-8',
    this.bookGroup = 3,
    this.latestChapterTitle = '',
    this.latestChapterTime = 0,
    this.lastCheckTime = 0,
    this.lastCheckCount = 0,
    this.totalChapterNum = 0,
    this.durChapterTitle = '',
    this.durChapterIndex = 0,
    this.durChapterPos = 0,
    this.durChapterTime = 0,
    this.wordCount = '',
    this.canUpdate = true,
    this.sort = 0,
    this.originOrder = 0,
    this.syncTime = 0,
    this.bookType = 0,
    this.isTop = false,
    this.isJoin = true,
    this.isLocalBook = false,
    this.createTime = 0,
    this.updateTime = 0,
  });

  final int? id;
  final String bookUrl;
  final String tocUrl;
  final String origin;
  final String originName;
  final String bookName;
  final String author;
  final String kind;
  final String customTag;
  final String coverUrl;
  final String customCoverUrl;
  final String intro;
  final String customIntro;
  final String charset;
  final int bookGroup;
  final String latestChapterTitle;
  final int latestChapterTime;
  final int lastCheckTime;
  final int lastCheckCount;
  final int totalChapterNum;
  final String durChapterTitle;
  final int durChapterIndex;
  final int durChapterPos;
  final int durChapterTime;
  final String wordCount;
  final bool canUpdate;
  final int sort;
  final int originOrder;
  final int syncTime;

  /// 0: 小说, 1: 有声, 2: 漫画
  final int bookType;
  final bool isTop;
  final bool isJoin;
  final bool isLocalBook;
  final int createTime;
  final int updateTime;

  String get displayCover =>
      customCoverUrl.isNotEmpty ? customCoverUrl : coverUrl;

  String get displayIntro => customIntro.isNotEmpty ? customIntro : intro;

  double get readProgress {
    if (totalChapterNum <= 0) return 0;
    return ((durChapterIndex + 1) / totalChapterNum).clamp(0.0, 1.0);
  }

  Book copyWith({
    int? id,
    String? bookUrl,
    String? tocUrl,
    String? origin,
    String? originName,
    String? bookName,
    String? author,
    String? kind,
    String? customTag,
    String? coverUrl,
    String? customCoverUrl,
    String? intro,
    String? customIntro,
    String? charset,
    int? bookGroup,
    String? latestChapterTitle,
    int? latestChapterTime,
    int? lastCheckTime,
    int? lastCheckCount,
    int? totalChapterNum,
    String? durChapterTitle,
    int? durChapterIndex,
    int? durChapterPos,
    int? durChapterTime,
    String? wordCount,
    bool? canUpdate,
    int? sort,
    int? originOrder,
    int? syncTime,
    int? bookType,
    bool? isTop,
    bool? isJoin,
    bool? isLocalBook,
    int? createTime,
    int? updateTime,
  }) {
    return Book(
      id: id ?? this.id,
      bookUrl: bookUrl ?? this.bookUrl,
      tocUrl: tocUrl ?? this.tocUrl,
      origin: origin ?? this.origin,
      originName: originName ?? this.originName,
      bookName: bookName ?? this.bookName,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      customTag: customTag ?? this.customTag,
      coverUrl: coverUrl ?? this.coverUrl,
      customCoverUrl: customCoverUrl ?? this.customCoverUrl,
      intro: intro ?? this.intro,
      customIntro: customIntro ?? this.customIntro,
      charset: charset ?? this.charset,
      bookGroup: bookGroup ?? this.bookGroup,
      latestChapterTitle: latestChapterTitle ?? this.latestChapterTitle,
      latestChapterTime: latestChapterTime ?? this.latestChapterTime,
      lastCheckTime: lastCheckTime ?? this.lastCheckTime,
      lastCheckCount: lastCheckCount ?? this.lastCheckCount,
      totalChapterNum: totalChapterNum ?? this.totalChapterNum,
      durChapterTitle: durChapterTitle ?? this.durChapterTitle,
      durChapterIndex: durChapterIndex ?? this.durChapterIndex,
      durChapterPos: durChapterPos ?? this.durChapterPos,
      durChapterTime: durChapterTime ?? this.durChapterTime,
      wordCount: wordCount ?? this.wordCount,
      canUpdate: canUpdate ?? this.canUpdate,
      sort: sort ?? this.sort,
      originOrder: originOrder ?? this.originOrder,
      syncTime: syncTime ?? this.syncTime,
      bookType: bookType ?? this.bookType,
      isTop: isTop ?? this.isTop,
      isJoin: isJoin ?? this.isJoin,
      isLocalBook: isLocalBook ?? this.isLocalBook,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'bookUrl': bookUrl,
      'tocUrl': tocUrl,
      'origin': origin,
      'originName': originName,
      'bookName': bookName,
      'author': author,
      'kind': kind,
      'customTag': customTag,
      'coverUrl': coverUrl,
      'customCoverUrl': customCoverUrl,
      'intro': intro,
      'customIntro': customIntro,
      'charset': charset,
      'bookGroup': bookGroup,
      'latestChapterTitle': latestChapterTitle,
      'latestChapterTime': latestChapterTime,
      'lastCheckTime': lastCheckTime,
      'lastCheckCount': lastCheckCount,
      'totalChapterNum': totalChapterNum,
      'durChapterTitle': durChapterTitle,
      'durChapterIndex': durChapterIndex,
      'durChapterPos': durChapterPos,
      'durChapterTime': durChapterTime,
      'wordCount': wordCount,
      'canUpdate': canUpdate ? 1 : 0,
      'sort': sort,
      'originOrder': originOrder,
      'syncTime': syncTime,
      'bookType': bookType,
      'isTop': isTop ? 1 : 0,
      'isJoin': isJoin ? 1 : 0,
      'isLocalBook': isLocalBook ? 1 : 0,
      'createTime': createTime,
      'updateTime': updateTime,
    };
  }

  factory Book.fromDbMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      bookUrl: (map['bookUrl'] ?? '') as String,
      tocUrl: (map['tocUrl'] ?? '') as String,
      origin: (map['origin'] ?? 'local') as String,
      originName: (map['originName'] ?? '') as String,
      bookName: (map['bookName'] ?? '') as String,
      author: (map['author'] ?? '未知作者') as String,
      kind: (map['kind'] ?? '') as String,
      customTag: (map['customTag'] ?? '') as String,
      coverUrl: (map['coverUrl'] ?? '') as String,
      customCoverUrl: (map['customCoverUrl'] ?? '') as String,
      intro: (map['intro'] ?? '') as String,
      customIntro: (map['customIntro'] ?? '') as String,
      charset: (map['charset'] ?? 'utf-8') as String,
      bookGroup: (map['bookGroup'] ?? 3) as int,
      latestChapterTitle: (map['latestChapterTitle'] ?? '') as String,
      latestChapterTime: (map['latestChapterTime'] ?? 0) as int,
      lastCheckTime: (map['lastCheckTime'] ?? 0) as int,
      lastCheckCount: (map['lastCheckCount'] ?? 0) as int,
      totalChapterNum: (map['totalChapterNum'] ?? 0) as int,
      durChapterTitle: (map['durChapterTitle'] ?? '') as String,
      durChapterIndex: (map['durChapterIndex'] ?? 0) as int,
      durChapterPos: (map['durChapterPos'] ?? 0) as int,
      durChapterTime: (map['durChapterTime'] ?? 0) as int,
      wordCount: (map['wordCount'] ?? '') as String,
      canUpdate: (map['canUpdate'] ?? 1) == 1,
      sort: (map['sort'] ?? 0) as int,
      originOrder: (map['originOrder'] ?? 0) as int,
      syncTime: (map['syncTime'] ?? 0) as int,
      bookType: (map['bookType'] ?? 0) as int,
      isTop: (map['isTop'] ?? 0) == 1,
      isJoin: (map['isJoin'] ?? 1) == 1,
      isLocalBook: (map['isLocalBook'] ?? 0) == 1,
      createTime: (map['createTime'] ?? 0) as int,
      updateTime: (map['updateTime'] ?? 0) as int,
    );
  }
}
