import 'package:sqflite/sqflite.dart';

import '../../../data/models/replace_rule.dart';
import '../app_database.dart';

class ReplaceRuleDao {
  ReplaceRuleDao(this._dbProvider);
  final AppDatabase _dbProvider;

  Future<Database> get _db => _dbProvider.database;

  Future<List<ReplaceRule>> getAllRules({bool onlyEnabled = false}) async {
    final db = await _db;
    final rows = await db.query(
      'replace_rules',
      where: onlyEnabled ? 'isEnabled = 1' : null,
      orderBy: 'sortOrder ASC, id ASC',
    );
    return rows.map(ReplaceRule.fromDbMap).toList();
  }

  Future<int> upsertRule(ReplaceRule rule) async {
    final db = await _db;
    if (rule.id != null) {
      await db.update(
        'replace_rules',
        rule.toDbMap(),
        where: 'id = ?',
        whereArgs: [rule.id],
      );
      return rule.id!;
    }
    return db.insert('replace_rules', rule.toDbMap());
  }

  Future<void> toggleEnabled(int id, bool enabled) async {
    final db = await _db;
    await db.update(
      'replace_rules',
      {'isEnabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteRule(int id) async {
    final db = await _db;
    await db.delete('replace_rules', where: 'id = ?', whereArgs: [id]);
  }
}
