import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

class LegadoApp extends ConsumerWidget {
  const LegadoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final router = ref.watch(appRouterProvider);
    final preset = themeState.activePreset;

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppThemes.buildLightTheme(preset),
      darkTheme: AppThemes.buildDarkTheme(preset),
      themeMode: themeState.themeMode,
      routerConfig: router,
    );
  }
}
