import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// 便签纸与标签的配色板。
///
/// 设计稿采用低饱和奶油色系：柔和但有辨识度，长时间阅读不刺眼。
class PaperPalette {
  const PaperPalette._();

  /// 基础纸色索引（与数据库中 paper_color 对应）。
  static const List<Color> colors = <Color>[
    Color(0xFFFDF6D8), // 0 奶黄
    Color(0xFFFDE2E4), // 1 樱粉
    Color(0xFFDCEBF7), // 2 天蓝
    Color(0xFFDDF0D8), // 3 嫩绿
    Color(0xFFE8DFF5), // 4 薰紫
    Color(0xFFFFE9C7), // 5 蜜橘
  ];

  /// 标签配色（饱和度更高一些，便于在浅色背景上区分）。
  static const List<Color> tagColors = <Color>[
    Color(0xFFF5C542),
    Color(0xFFFF8FA3),
    Color(0xFF7FB2E5),
    Color(0xFF7BC6A4),
    Color(0xFFB39DDB),
    Color(0xFFFFA96B),
    Color(0xFFF08A8A),
    Color(0xFF6BC5C8),
  ];

  /// 取纸色，越界自动回退到第一个，避免脏数据导致崩溃。
  static Color paper(int index) =>
      (index >= 0 && index < colors.length) ? colors[index] : colors.first;

  /// 取标签色。
  static Color tag(int index) => (index >= 0 && index < tagColors.length)
      ? tagColors[index]
      : tagColors.first;

  /// 纸色上的正文颜色：偏深棕而非纯黑，观感更柔和。
  static Color get inkOn => const Color(0xFF3D3226);

  /// 纸色上的次要文字。
  static Color get inkMutedOn => const Color(0xFF8A7F70);
}

/// 应用整体配色（背景、描边等非纸色元素）。
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFFDFAF3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFEFE7DA);
  static const Color textPrimary = Color(0xFF3D3226);
  static const Color textSecondary = Color(0xFF8A7F70);
  static const Color shadow = Color(0x1A8A7F70);
}

/// 场景主题的配色定义。
class ScenePalette {
  const ScenePalette({
    required this.accent,
    required this.background,
    required this.chipBackground,
    required this.chipForeground,
  });

  final Color accent;
  final Color background;
  final Color chipBackground;
  final Color chipForeground;

  /// 根据场景 id 返回对应配色。
  static ScenePalette of(ThemeScene scene) {
    switch (scene) {
      case ThemeScene.sunny:
        return const ScenePalette(
          accent: Color(0xFFF5C542),
          background: AppColors.background,
          chipBackground: Color(0xFFFFF3C4),
          chipForeground: Color(0xFF8A6D0B),
        );
      case ThemeScene.fresh:
        return const ScenePalette(
          accent: Color(0xFF7BC6A4),
          background: Color(0xFFFAFDF9),
          chipBackground: Color(0xFFDCF3E6),
          chipForeground: Color(0xFF2F7A57),
        );
      case ThemeScene.youth:
        return const ScenePalette(
          accent: Color(0xFFFF8FA3),
          background: Color(0xFFFFF8FA),
          chipBackground: Color(0xFFFFE3E9),
          chipForeground: Color(0xFFB8435C),
        );
      case ThemeScene.warm:
        return const ScenePalette(
          accent: Color(0xFFE8A87C),
          background: Color(0xFFFFF9F2),
          chipBackground: Color(0xFFFBE8D6),
          chipForeground: Color(0xFFA5643A),
        );
    }
  }
}
