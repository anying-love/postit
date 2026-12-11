import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/app_settings.dart';
import '../../providers/settings_providers.dart';

/// 设置页：场景氛围 + 默认纸色 + 界面语言。
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(context.t(AppText.settingsTitle))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          SectionHeader(title: context.t(AppText.themeStyle)),
          for (final scene in ThemeScene.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SceneOption(
                scene: scene,
                label: context.t(textForScene(scene)),
                selected: settings.themeSceneId == scene.id,
                onTap: () => notifier.setThemeScene(scene),
              ),
            ),
          const SizedBox(height: 20),
          SectionHeader(title: context.t(AppText.defaultPaperColor)),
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
          SectionHeader(title: context.t(AppText.languageSection)),
          for (final option
              in const <({String code, AppText text, String badge})>[
                (code: 'zh', text: AppText.languageZh, badge: '中'),
                (code: 'en', text: AppText.languageEn, badge: 'A'),
              ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LanguageOption(
                badge: option.badge,
                label: context.t(option.text),
                selected: settings.language == option.code,
                onTap: () => notifier.setLanguage(option.code),
              ),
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
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeScene scene;
  final String label;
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
              label,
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

/// 语言选项：左侧语言徽标 + 名称 + 选中标记。
class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.badge,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String badge;
  final String label;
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
              ? AppColors.textPrimary.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.textPrimary : AppColors.divider,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.textPrimary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (selected)
              const Icon(
                Icons.check_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
          ],
        ),
      ),
    );
  }
}
