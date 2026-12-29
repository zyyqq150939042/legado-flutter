import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 预热 SQLite 数据库与默认种子数据
  await AppDatabase.instance.database;

  runApp(
    const ProviderScope(
      child: LegadoApp(),
    ),
  );
}
