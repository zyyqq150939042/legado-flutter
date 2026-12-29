import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/database/database_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 预热 SQLite 数据库与 SharedPreferences，消除首帧主题与阅读配置闪烁
  final prefs = await SharedPreferences.getInstance();
  await AppDatabase.instance.database;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const LegadoApp(),
    ),
  );
}
