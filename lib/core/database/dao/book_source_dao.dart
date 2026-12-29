import 'package:sqflite/sqflite.dart';

import '../../../data/models/book_source.dart';
import '../app_database.dart';

class BookSourceDao {
  BookSourceDao(this._dbProvider);
  final AppDatabase _dbProvider;

  Future<Database> get _db => _dbProvider.database;

  Future<List<BookSource>> getAllSources({
    String? group,
    bool onlyEnabled = false,
    String keyword = '',
  }) async {
    final db = await _db;
    final where = <String>[];
    final args = <dynamic>[];

    if (onlyEnabled) {
      where.add('enabled = 1');
    }
    if (group != null && group.isNotEmpty && group != '全部') {
      where.add('bookSourceGroup LIKE ?');
      args.add('%$group%');
    }
    if (keyword.trim().isNotEmpty) {
      where.add('(bookSourceName LIKE ? OR bookSourceUrl LIKE ? OR bookSourceGroup LIKE ?)');
      final q = '%${keyword.trim()}%';
      args.addAll([q, q, q]);
    }

    final rows = await db.query(
      'book_sources',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'isTop DESC, customOrder ASC, lastUpdateTime DESC',
    );
    return rows.map(BookSource.fromDbMap).toList();
  }

  Future<List<BookSource>> getExploreSources() async {
    final db = await _db;
    final rows = await db.query(
      'book_sources',
      where: "enabled = 1 AND enabledExplore = 1 AND exploreUrl != ''",
      orderBy: 'isTop DESC, customOrder ASC',
    );
    return rows.map(BookSource.fromDbMap).toList();
  }

  Future<BookSource?> getByUrl(String url) async {
    final db = await _db;
    final rows = await db.query(
      'book_sources',
      where: 'bookSourceUrl = ?',
      whereArgs: [url],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BookSource.fromDbMap(rows.first);
  }

  Future<void> upsertSource(BookSource source) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(
      'book_sources',
      source.copyWith(lastUpdateTime: now).toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> upsertSources(List<BookSource> sources) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    int count = 0;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final s in sources) {
        if (s.bookSourceUrl.trim().isEmpty || s.bookSourceName.trim().isEmpty) {
          continue;
        }
        batch.insert(
          'book_sources',
          s.copyWith(lastUpdateTime: now).toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        count++;
      }
      await batch.commit(noResult: true);
    });
    return count;
  }

  Future<void> setEnabled(String url, bool enabled) async {
    final db = await _db;
    await db.update(
      'book_sources',
      {'enabled': enabled ? 1 : 0},
      where: 'bookSourceUrl = ?',
      whereArgs: [url],
    );
  }

  Future<void> deleteSource(String url) async {
    final db = await _db;
    await db.delete(
      'book_sources',
      where: 'bookSourceUrl = ?',
      whereArgs: [url],
    );
  }

  Future<List<String>> getAllGroups() async {
    final sources = await getAllSources();
    final set = <String>{'全部'};
    for (final s in sources) {
      for (final g in s.bookSourceGroup.split(RegExp(r'[,，;；]'))) {
        final trimmed = g.trim();
        if (trimmed.isNotEmpty) set.add(trimmed);
      }
    }
    return set.toList();
  }
}
