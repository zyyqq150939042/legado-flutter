import 'package:sqflite/sqflite.dart';

import '../../../data/models/book.dart';
import '../../../data/models/book_chapter.dart';
import '../app_database.dart';

class BookDao {
  BookDao(this._dbProvider);
  final AppDatabase _dbProvider;

  Future<Database> get _db => _dbProvider.database;

  Future<List<Book>> getBookshelfBooks({
    int? bookType,
    int? groupId,
    int sortMode = 0, // 0: 最近阅读, 1: 更新排序, 2: 手动排序
    String keyword = '',
  }) async {
    final db = await _db;
    final whereClauses = <String>['isJoin = 1'];
    final whereArgs = <dynamic>[];

    if (bookType != null) {
      whereClauses.add('bookType = ?');
      whereArgs.add(bookType);
    }
    if (groupId != null && groupId != 1) {
      if (groupId == 2) {
        whereClauses.add('isLocalBook = 1');
      } else {
        whereClauses.add('bookGroup = ?');
        whereArgs.add(groupId);
      }
    }
    if (keyword.trim().isNotEmpty) {
      whereClauses.add('(bookName LIKE ? OR author LIKE ?)');
      final q = '%${keyword.trim()}%';
      whereArgs.addAll([q, q]);
    }

    String orderBy;
    switch (sortMode) {
      case 1:
        orderBy = 'isTop DESC, latestChapterTime DESC, updateTime DESC';
        break;
      case 2:
        orderBy = 'isTop DESC, sort ASC, createTime DESC';
        break;
      default:
        orderBy = 'isTop DESC, durChapterTime DESC, updateTime DESC';
        break;
    }

    final rows = await db.query(
      'books',
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
    return rows.map(Book.fromDbMap).toList();
  }

  Future<Book?> getBookByUrl(String bookUrl) async {
    final db = await _db;
    final rows = await db.query(
      'books',
      where: 'bookUrl = ?',
      whereArgs: [bookUrl],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Book.fromDbMap(rows.first);
  }

  Future<int> upsertBook(Book book) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await getBookByUrl(book.bookUrl);
    if (existing != null) {
      final updated = book.copyWith(
        id: existing.id,
        createTime: existing.createTime == 0 ? now : existing.createTime,
        updateTime: now,
      );
      await db.update(
        'books',
        updated.toDbMap(),
        where: 'bookUrl = ?',
        whereArgs: [book.bookUrl],
      );
      return existing.id ?? 0;
    }
    final toInsert = book.copyWith(
      createTime: book.createTime == 0 ? now : book.createTime,
      updateTime: now,
    );
    return db.insert(
      'books',
      toInsert.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateReadingProgress({
    required String bookUrl,
    required int chapterIndex,
    required String chapterTitle,
    required int chapterPos,
  }) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'books',
      {
        'durChapterIndex': chapterIndex,
        'durChapterTitle': chapterTitle,
        'durChapterPos': chapterPos,
        'durChapterTime': now,
        'updateTime': now,
      },
      where: 'bookUrl = ?',
      whereArgs: [bookUrl],
    );
  }

  Future<void> togglePin(String bookUrl, bool isTop) async {
    final db = await _db;
    await db.update(
      'books',
      {'isTop': isTop ? 1 : 0},
      where: 'bookUrl = ?',
      whereArgs: [bookUrl],
    );
  }

  Future<void> updateBookGroup(String bookUrl, int groupId) async {
    final db = await _db;
    await db.update(
      'books',
      {'bookGroup': groupId},
      where: 'bookUrl = ?',
      whereArgs: [bookUrl],
    );
  }

  Future<void> deleteBook(String bookUrl) async {
    final db = await _db;
    await db.delete('book_chapters', where: 'bookUrl = ?', whereArgs: [bookUrl]);
    await db.delete('books', where: 'bookUrl = ?', whereArgs: [bookUrl]);
  }

  Future<List<BookChapter>> getChapters(String bookUrl) async {
    final db = await _db;
    final rows = await db.query(
      'book_chapters',
      where: 'bookUrl = ?',
      whereArgs: [bookUrl],
      orderBy: 'chapterIndex ASC',
    );
    return rows.map(BookChapter.fromDbMap).toList();
  }

  Future<BookChapter?> getChapter(String bookUrl, int chapterIndex) async {
    final db = await _db;
    final rows = await db.query(
      'book_chapters',
      where: 'bookUrl = ? AND chapterIndex = ?',
      whereArgs: [bookUrl, chapterIndex],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BookChapter.fromDbMap(rows.first);
  }

  Future<void> saveChapters(String bookUrl, List<BookChapter> chapters) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'book_chapters',
        where: 'bookUrl = ?',
        whereArgs: [bookUrl],
      );
      final batch = txn.batch();
      for (final ch in chapters) {
        batch.insert(
          'book_chapters',
          ch.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> cacheChapterContent(
    String bookUrl,
    int chapterIndex,
    String content,
  ) async {
    final db = await _db;
    await db.update(
      'book_chapters',
      {'content': content},
      where: 'bookUrl = ? AND chapterIndex = ?',
      whereArgs: [bookUrl, chapterIndex],
    );
  }

  Future<int> clearOnlineChapterCache() async {
    final db = await _db;
    // 只清理在线书籍的正文缓存，保留本地书籍内容
    return db.rawUpdate('''
      UPDATE book_chapters
      SET content = NULL
      WHERE bookUrl IN (SELECT bookUrl FROM books WHERE isLocalBook = 0)
    ''');
  }

  Future<int> countAllBooks() async {
    final db = await _db;
    final res = await db.rawQuery('SELECT COUNT(*) as c FROM books WHERE isJoin = 1');
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
