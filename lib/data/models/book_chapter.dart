/// 章节实体（同时支撑本地书籍缓存与在线书源目录）
class BookChapter {
  const BookChapter({
    this.id,
    required this.bookUrl,
    required this.chapterIndex,
    required this.title,
    required this.url,
    this.content,
    this.isVolume = false,
    this.isVip = false,
    this.updateTime = '',
  });

  final int? id;
  final String bookUrl;
  final int chapterIndex;
  final String title;
  final String url;
  final String? content;
  final bool isVolume;
  final bool isVip;
  final String updateTime;

  bool get hasCachedContent => content != null && content!.isNotEmpty;

  BookChapter copyWith({
    int? id,
    String? bookUrl,
    int? chapterIndex,
    String? title,
    String? url,
    String? content,
    bool? isVolume,
    bool? isVip,
    String? updateTime,
  }) {
    return BookChapter(
      id: id ?? this.id,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      title: title ?? this.title,
      url: url ?? this.url,
      content: content ?? this.content,
      isVolume: isVolume ?? this.isVolume,
      isVip: isVip ?? this.isVip,
      updateTime: updateTime ?? this.updateTime,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'bookUrl': bookUrl,
      'chapterIndex': chapterIndex,
      'title': title,
      'url': url,
      'content': content,
      'isVolume': isVolume ? 1 : 0,
      'isVip': isVip ? 1 : 0,
      'updateTime': updateTime,
    };
  }

  factory BookChapter.fromDbMap(Map<String, dynamic> map) {
    return BookChapter(
      id: map['id'] as int?,
      bookUrl: (map['bookUrl'] ?? '') as String,
      chapterIndex: (map['chapterIndex'] ?? 0) as int,
      title: (map['title'] ?? '') as String,
      url: (map['url'] ?? '') as String,
      content: map['content'] as String?,
      isVolume: (map['isVolume'] ?? 0) == 1,
      isVip: (map['isVip'] ?? 0) == 1,
      updateTime: (map['updateTime'] ?? '') as String,
    );
  }
}
