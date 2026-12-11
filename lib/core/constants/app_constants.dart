import 'package:flutter/material.dart';

/// 便签分类。对应设计稿中的：学习 / 生活记录 / 旅行计划 / 我的想法。
enum NoteCategory {
  study('study', '学习', Icons.school_rounded),
  life('life', '生活记录', Icons.favorite_rounded),
  travel('travel', '旅行计划', Icons.landscape_rounded),
  idea('idea', '我的想法', Icons.lightbulb_rounded);

  const NoteCategory(this.id, this.label, this.icon);

  final String id;
  final String label;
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
  sunny('sunny', '阳光校园', Color(0xFFF5C542)),
  fresh('fresh', '清新治愈', Color(0xFF7BC6A4)),
  youth('youth', '青春活力', Color(0xFFFF8FA3)),
  warm('warm', '温暖陪伴', Color(0xFFE8A87C));

  const ThemeScene(this.id, this.label, this.accent);

  final String id;
  final String label;

  /// 该场景下的强调色。
  final Color accent;

  static ThemeScene fromId(String? id) {
    return ThemeScene.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ThemeScene.sunny,
    );
  }
}

/// 应用内可用的字体族。
///
/// 注意：思源黑体/宋体（Noto CJK）已由 Android 系统内置，无需重复打包，
/// 正文默认走 [AppFontFamilies.system] 即可获得一致渲染。
/// 这里只内置有"手写感"的字体，供用户在设置中自由切换。
class AppFontFamilies {
  const AppFontFamilies._();

  static const String system = 'system';
  static const String zcoolKuaiLe = 'ZCOOLKuaiLe';
  static const String zcoolXiaoWei = 'ZCOOLXiaoWei';
  static const String zhiMangXing = 'ZhiMangXing';
  static const String liuJianMaoCao = 'LiuJianMaoCao';

  static const List<AppFontOption> options = <AppFontOption>[
    AppFontOption(system, '系统默认', '思源黑体，清爽易读'),
    AppFontOption(zcoolKuaiLe, '站酷快乐体', '活泼明快，适合短句'),
    AppFontOption(zcoolXiaoWei, '站酷小薇体', '圆润可爱'),
    AppFontOption(zhiMangXing, '芝麻行书', '行云流水，适合心情'),
    AppFontOption(liuJianMaoCao, '柳建毛草', '手写随笔感'),
  ];

  /// 把字体族 id 转换为可直接给 [TextStyle.fontFamily] 的值。
  /// [system] 表示不指定字体族，交由系统接管。
  static String? resolve(String family) => family == system ? null : family;

  /// 是否为手写风格字体（编辑页会给出"手写"提示）。
  static bool isHandwriting(String family) =>
      family != system && options.any((o) => o.family == family);
}

class AppFontOption {
  const AppFontOption(this.family, this.label, this.hint);

  final String family;
  final String label;
  final String hint;
}

/// 全局常量。
class AppConstants {
  const AppConstants._();

  static const String appName = 'Post-it 便利贴';
  static const String appVersion = '2.0.0';
  static const String slogan = '把生活和想法，贴在最重要的地方';

  /// 数据库文件名。
  static const String dbName = 'postit_note.db';

  /// 数据库版本。
  static const int dbVersion = 2;

  /// 笔记正文在列表卡片上的最大显示行数。
  static const int cardPreviewLines = 5;

  /// 默认头像与昵称。
  static const String defaultNickname = '小橘同学';
  static const String defaultSignature = '生活很甜，慢慢靠近';

  /// 笔记的默认字体族（跟随系统）。
  static const String defaultFontId = 'system';
}

/// 设置项在 settings 表中使用的键。
class SettingsKeys {
  const SettingsKeys._();

  static const String nickname = 'nickname';
  static const String signature = 'signature';
  static const String themeScene = 'theme_scene';
  static const String defaultPaperColor = 'default_paper_color';
  static const String defaultFont = 'default_font';
  static const String editorFont = 'editor_font';
}
