import 'package:flutter/material.dart';

import '../../../core/constants/reader_constants.dart';
import '../../../data/models/reader_config.dart';

/// 阅读器排版、翻页模式、背景主题与亮度设置面板（对齐 ReaderPage3 / SheetView.ets）
class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({
    super.key,
    required this.config,
    required this.onChanged,
    this.effectiveBrightness = Brightness.light,
  });

  final ReaderConfig config;
  final ValueChanged<ReaderConfig> onChanged;
  final Brightness effectiveBrightness;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeTheme = config.resolveTheme(effectiveBrightness);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 亮度调节（通过软件蒙版模拟阅读亮度，免额外平台权限）
            Row(
              children: [
                const SizedBox(width: 44, child: Text('亮度')),
                const Icon(Icons.brightness_low, size: 18),
                Expanded(
                  child: Slider(
                    value: config.brightness,
                    min: 0.25,
                    max: 1.0,
                    onChanged: (v) => onChanged(
                      config.copyWith(
                        brightness: v,
                        followSystemBrightness: false,
                      ),
                    ),
                  ),
                ),
                const Icon(Icons.brightness_high, size: 18),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('系统'),
                  selected: config.followSystemBrightness,
                  onSelected: (selected) => onChanged(
                    config.copyWith(
                      followSystemBrightness: selected,
                      brightness: selected ? 1.0 : config.brightness,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2. 字号 + 加粗 + 缩进
            Row(
              children: [
                const SizedBox(width: 44, child: Text('字号')),
                OutlinedButton(
                  onPressed: config.fontSize > ReaderConstants.minFontSize
                      ? () => onChanged(
                            config.copyWith(fontSize: config.fontSize - 1),
                          )
                      : null,
                  child: const Text('A-'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '${config.fontSize.toInt()}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: config.fontSize < ReaderConstants.maxFontSize
                      ? () => onChanged(
                            config.copyWith(fontSize: config.fontSize + 1),
                          )
                      : null,
                  child: const Text('A+'),
                ),
                const Spacer(),
                FilterChip(
                  label: const Text('加粗'),
                  selected: config.isBold,
                  onSelected: (v) => onChanged(config.copyWith(isBold: v)),
                ),
                const SizedBox(width: 6),
                FilterChip(
                  label: const Text('缩进'),
                  selected: config.paragraphIndent,
                  onSelected: (v) =>
                      onChanged(config.copyWith(paragraphIndent: v)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 3. 行距与段距
            Row(
              children: [
                const SizedBox(width: 44, child: Text('行距')),
                Expanded(
                  child: Slider(
                    value: config.lineHeight,
                    min: ReaderConstants.minLineHeight,
                    max: ReaderConstants.maxLineHeight,
                    divisions: 14,
                    label: config.lineHeight.toStringAsFixed(1),
                    onChanged: (v) => onChanged(
                      config.copyWith(
                        lineHeight: double.parse(v.toStringAsFixed(1)),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    config.lineHeight.toStringAsFixed(1),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const SizedBox(width: 44, child: Text('边距')),
                Expanded(
                  child: Slider(
                    value: config.horizontalPadding,
                    min: 10,
                    max: 36,
                    divisions: 13,
                    label: '${config.horizontalPadding.toInt()}',
                    onChanged: (v) =>
                        onChanged(config.copyWith(horizontalPadding: v)),
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${config.horizontalPadding.toInt()}',
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 4. 翻页模式（覆盖 / 仿真 / 滑动 / 上下滚动）
            const Text('翻页模式', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: FlipPageMode.values.map((mode) {
                final selected = config.flipMode == mode;
                return ChoiceChip(
                  label: Text(mode.label),
                  selected: selected,
                  onSelected: (_) => onChanged(config.copyWith(flipMode: mode)),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // 5. 阅读主题背景色（支持跟随系统昼夜切换）
            Row(
              children: [
                const Text(
                  '阅读背景',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                FilterChip(
                  label: const Text('跟随系统昼夜'),
                  selected: config.followSystemTheme,
                  onSelected: (selected) => onChanged(
                    config.copyWith(
                      followSystemTheme: selected,
                      themeId: activeTheme.id,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ReaderConstants.themes.map((preset) {
                final selected = activeTheme.id == preset.id;
                return GestureDetector(
                  onTap: () {
                    if (!preset.isNight) {
                      onChanged(
                        config.copyWith(
                          dayThemeId: preset.id,
                          themeId: preset.id,
                          followSystemTheme: config.followSystemTheme &&
                              effectiveBrightness == Brightness.light,
                        ),
                      );
                    } else {
                      onChanged(
                        config.copyWith(
                          themeId: preset.id,
                          followSystemTheme: config.followSystemTheme &&
                              effectiveBrightness == Brightness.dark,
                        ),
                      );
                    }
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 36,
                        decoration: BoxDecoration(
                          color: preset.backgroundColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? cs.primary : cs.outline,
                            width: selected ? 2.2 : 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '文',
                          style: TextStyle(
                            color: preset.textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preset.name,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: selected ? cs.primary : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
