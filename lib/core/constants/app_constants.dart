import 'package:flutter/material.dart';

/// 便签分类。对应设计稿中的：学习 / 生活记录 / 旅行计划 / 我的想法。
enum NoteCategory {
  study('study', Icons.school_rounded),
  life('life', Icons.favorite_rounded),
  travel('travel', Icons.landscape_rounded),
  idea('idea', Icons.lightbulb_rounded);

  const NoteCategory(this.id, this.icon);

  final String id;
  final IconData icon;

  static NoteCategory fromId(String? id) {
    return NoteCategory.values.firstWhere(
      (e) => e.id == id,
      orElse: () => NoteCategory.life,
    );
  }
}

/// 场景氛围主题。对应设计稿右下角的四个场景卡片。
enum ThemeScene {
  sunny('sunny', Color(0xFFF5C542)),
  fresh('fresh', Color(0xFF7BC6A4)),
  youth('youth', Color(0xFFFF8FA3)),
  warm('warm', Color(0xFFE8A87C));

  const ThemeScene(this.id, this.accent);

  final String id;

  /// 该场景下的强调色。
  final Color accent;

  static ThemeScene fromId(String? id) {
    return ThemeScene.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ThemeScene.sunny,
    );
  }
}

/// 全局常量。
class AppConstants {
  const AppConstants._();

  static const String appVersion = '2.0.0';

  /// 数据库文件名。
  static const String dbName = 'postit_note.db';

  /// 数据库版本。
  static const int dbVersion = 4;

  /// 笔记正文在列表卡片上的最大显示行数。
  static const int cardPreviewLines = 5;
}

/// 设置项在 settings 表中使用的键。
class SettingsKeys {
  const SettingsKeys._();

  static const String nickname = 'nickname';
  static const String signature = 'signature';
  static const String themeScene = 'theme_scene';
  static const String defaultPaperColor = 'default_paper_color';
  static const String language = 'language';
}
