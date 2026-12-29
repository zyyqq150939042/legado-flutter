import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_database.dart';
import 'dao/book_dao.dart';
import 'dao/book_group_dao.dart';
import 'dao/book_history_dao.dart';
import 'dao/book_source_dao.dart';
import 'dao/replace_rule_dao.dart';
import 'dao/rss_source_dao.dart';

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final bookDaoProvider = Provider<BookDao>(
  (ref) => BookDao(ref.watch(appDatabaseProvider)),
);

final bookGroupDaoProvider = Provider<BookGroupDao>(
  (ref) => BookGroupDao(ref.watch(appDatabaseProvider)),
);

final bookSourceDaoProvider = Provider<BookSourceDao>(
  (ref) => BookSourceDao(ref.watch(appDatabaseProvider)),
);

final rssSourceDaoProvider = Provider<RssSourceDao>(
  (ref) => RssSourceDao(ref.watch(appDatabaseProvider)),
);

final replaceRuleDaoProvider = Provider<ReplaceRuleDao>(
  (ref) => ReplaceRuleDao(ref.watch(appDatabaseProvider)),
);

final bookHistoryDaoProvider = Provider<BookHistoryDao>(
  (ref) => BookHistoryDao(ref.watch(appDatabaseProvider)),
);
