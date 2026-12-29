import 'package:sqflite/sqflite.dart';

import '../../../data/models/book_group.dart';
import '../app_database.dart';

class BookGroupDao {
  BookGroupDao(this._dbProvider);
  final AppDatabase _dbProvider;

  Future<Database> get _db => _dbProvider.database;

  Future<List<BookGroup>> getAllGroups() async {
    final db = await _db;
    final rows = await db.query(
      'book_groups',
      where: 'show = 1',
      orderBy: 'isTop DESC, sort ASC, groupId ASC',
    );
    return rows.map(BookGroup.fromDbMap).toList();
  }

  Future<int> insertGroup(BookGroup group) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.insert(
      'book_groups',
      group.copyWith(createTime: now, updateTime: now).toDbMap(),
    );
  }

  Future<void> updateGroup(BookGroup group) async {
    if (group.groupId == null) return;
    final db = await _db;
    await db.update(
      'book_groups',
      group
          .copyWith(updateTime: DateTime.now().millisecondsSinceEpoch)
          .toDbMap(),
      where: 'groupId = ?',
      whereArgs: [group.groupId],
    );
  }

  Future<void> deleteGroup(int groupId) async {
    final db = await _db;
    await db.update(
      'books',
      {'bookGroup': 3},
      where: 'bookGroup = ?',
      whereArgs: [groupId],
    );
    await db.delete(
      'book_groups',
      where: 'groupId = ? AND canDelete = 1',
      whereArgs: [groupId],
    );
  }
}
