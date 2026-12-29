import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';

/// 主题配色设置页（对标 legado-Harmony MyThemeConfig.ets + CreateCustomTheme.ets）
class ThemeConfigPage extends ConsumerWidget {
  const ThemeConfigPage({super.key});

  static const List<Color> _customSwatches = [
    Color(0xFF7C3AED),
    Color(0xFF0D9488),
    Color(0xFFDB2777),
    Color(0xFF4F46E5),
    Color(0xFF0284C7),
    Color(0xFF65A30D),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final notifier = ref.read(appThemeProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('主题设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '深色模式',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '选择“跟随系统”时，应用界面与阅读器纸张均会自动适应系统白天/黑夜切换。',
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('跟随系统'),
                icon: Icon(Icons.brightness_auto),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('浅色'),
                icon: Icon(Icons.light_mode),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('深色'),
                icon: Icon(Icons.dark_mode),
              ),
            ],
            selected: {themeState.themeMode},
            onSelectionChanged: (set) => notifier.setThemeMode(set.first),
          ),
          const SizedBox(height: 22),

          const Text(
            '官方预设主题（对齐 legado-Harmony）',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ...List.generate(AppThemes.presets.length, (i) {
            final preset = AppThemes.presets[i];
            final selected = themeState.presetIndex == i;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: preset.mainColor,
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
                title: Text(preset.name),
                subtitle: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 10,
                      decoration: BoxDecoration(
                        color: preset.mainColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 24,
                      height: 10,
                      decoration: BoxDecoration(
                        color: preset.secondColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.black12),
                      ),
                    ),
                  ],
                ),
                trailing: selected ? const Text('当前使用') : null,
                onTap: () => notifier.selectPreset(i),
              ),
            );
          }),
          const SizedBox(height: 18),

          const Text(
            '自定义扩展主题色',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: _customSwatches.map((color) {
              final selected = themeState.presetIndex == -1 &&
                  themeState.customMainColor?.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () => notifier.setCustomColor(color),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: color,
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
