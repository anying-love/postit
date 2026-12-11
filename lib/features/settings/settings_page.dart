import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/app_settings.dart';
import '../../providers/settings_providers.dart';

/// 设置页：场景氛围 + 默认纸色 + 默认字体。
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          const SectionHeader(title: '主题风格'),
          for (final scene in ThemeScene.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SceneOption(
                scene: scene,
                selected: settings.themeSceneId == scene.id,
                onTap: () => notifier.setThemeScene(scene),
              ),
            ),
          const SizedBox(height: 20),
          const SectionHeader(title: '新建笔记的默认纸色'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (var i = 0; i < PaperPalette.colors.length; i++)
                GestureDetector(
                  onTap: () => notifier.setDefaultPaperColor(i),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: PaperPalette.paper(i),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: settings.defaultPaperColor == i
                            ? AppColors.textPrimary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: '新建笔记的默认字体'),
          for (final option in AppFontFamilies.options)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                option.label,
                style: AppTheme.noteTextStyle(option.family, fontSize: 15),
              ),
              subtitle: Text(option.hint),
              trailing: settings.defaultFont == option.family
                  ? const Icon(Icons.check_rounded, size: 18)
                  : null,
              onTap: () => notifier.setDefaultFont(option.family),
            ),
        ],
      ),
    );
  }
}

/// 场景氛围选项：左侧色块 + 名称 + 选中标记。
class _SceneOption extends StatelessWidget {
  const _SceneOption({
    required this.scene,
    required this.selected,
    required this.onTap,
  });

  final ThemeScene scene;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? scene.accent.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scene.accent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scene.accent,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              scene.label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (selected)
              Icon(Icons.check_rounded, size: 18, color: scene.accent),
          ],
        ),
      ),
    );
  }
}
