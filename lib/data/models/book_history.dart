/// 阅读历史记录（对标 legado-Harmony BookHistory.ets）
class BookHistory {
  const BookHistory({
    this.id,
    required this.bookName,
    this.author = '',
    required this.bookUrl,
    this.coverUrl = '',
    this.durChapterTime = 0,
    this.durChapterIndex = 0,
    this.durChapterTitle = '',
    this.bookType = 0,
    this.originBookId,
  });

  final int? id;
  final String bookName;
  final String author;
  final String bookUrl;
  final String coverUrl;
  final int durChapterTime;
  final int durChapterIndex;
  final String durChapterTitle;
  final int bookType;
  final int? originBookId;

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'bookName': bookName,
      'author': author,
      'bookUrl': bookUrl,
      'coverUrl': coverUrl,
      'durChapterTime': durChapterTime,
      'durChapterIndex': durChapterIndex,
      'durChapterTitle': durChapterTitle,
      'bookType': bookType,
      'originBookId': originBookId,
    };
  }

  factory BookHistory.fromDbMap(Map<String, dynamic> map) {
    return BookHistory(
      id: map['id'] as int?,
      bookName: (map['bookName'] ?? '').toString(),
      author: (map['author'] ?? '').toString(),
      bookUrl: (map['bookUrl'] ?? '').toString(),
      coverUrl: (map['coverUrl'] ?? '').toString(),
      durChapterTime: (map['durChapterTime'] ?? 0) as int,
      durChapterIndex: (map['durChapterIndex'] ?? 0) as int,
      durChapterTitle: (map['durChapterTitle'] ?? '').toString(),
      bookType: (map['bookType'] ?? 0) as int,
      originBookId: map['originBookId'] as int?,
    );
  }
}
