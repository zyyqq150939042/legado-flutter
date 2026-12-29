import 'package:sqflite/sqflite.dart';

import '../../../data/models/rss_source.dart';
import '../app_database.dart';

class RssSourceDao {
  RssSourceDao(this._dbProvider);
  final AppDatabase _dbProvider;

  Future<Database> get _db => _dbProvider.database;

  Future<List<RssSource>> getAllSources({String? group, String keyword = ''}) async {
    final db = await _db;
    final where = <String>[];
    final args = <dynamic>[];

    if (group != null && group.isNotEmpty && group != '全部') {
      where.add('sourceGroup = ?');
      args.add(group);
    }
    if (keyword.trim().isNotEmpty) {
      where.add('(sourceName LIKE ? OR sourceUrl LIKE ?)');
      final q = '%${keyword.trim()}%';
      args.addAll([q, q]);
    }

    final rows = await db.query(
      'rss_sources',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'customOrder ASC, lastUpdateTime DESC',
    );
    return rows.map(RssSource.fromDbMap).toList();
  }

  Future<void> upsertSource(RssSource source) async {
    final db = await _db;
    await db.insert(
      'rss_sources',
      source
          .copyWith(lastUpdateTime: DateTime.now().millisecondsSinceEpoch)
          .toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSource(String sourceUrl) async {
    final db = await _db;
    await db.delete(
      'rss_sources',
      where: 'sourceUrl = ?',
      whereArgs: [sourceUrl],
    );
  }
}
