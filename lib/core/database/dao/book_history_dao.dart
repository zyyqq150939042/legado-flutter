import 'package:sqflite/sqflite.dart';

import '../../../data/models/book_history.dart';
import '../app_database.dart';

class BookHistoryDao {
  BookHistoryDao(this._dbProvider);
  final AppDatabase _dbProvider;

  Future<Database> get _db => _dbProvider.database;

  Future<List<BookHistory>> getRecentHistory({int limit = 100}) async {
    final db = await _db;
    final rows = await db.query(
      'book_history',
      orderBy: 'durChapterTime DESC',
      limit: limit,
    );
    return rows.map(BookHistory.fromDbMap).toList();
  }

  Future<void> recordHistory(BookHistory history) async {
    final db = await _db;
    await db.insert(
      'book_history',
      history.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHistory(String bookUrl) async {
    final db = await _db;
    await db.delete(
      'book_history',
      where: 'bookUrl = ?',
      whereArgs: [bookUrl],
    );
  }

  Future<void> clearAll() async {
    final db = await _db;
    await db.delete('book_history');
  }
}
