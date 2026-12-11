import '../../core/constants/app_constants.dart';

/// 全局设置（内存态）。
class AppSettings {
  const AppSettings({
    this.nickname = AppConstants.defaultNickname,
    this.signature = AppConstants.defaultSignature,
    this.themeSceneId = 'sunny',
    this.defaultPaperColor = 0,
    this.defaultFont = AppConstants.defaultFontId,
    this.editorFont = AppConstants.defaultFontId,
  });

  final String nickname;
  final String signature;

  /// 当前场景主题 id，见 [ThemeScene]。
  final String themeSceneId;

  /// 新建笔记时默认使用的纸色下标。
  final int defaultPaperColor;

  /// 新建笔记时默认使用的字体族。
  final String defaultFont;

  /// 编辑器正文字体族。
  final String editorFont;

  AppSettings copyWith({
    String? nickname,
    String? signature,
    String? themeSceneId,
    int? defaultPaperColor,
    String? defaultFont,
    String? editorFont,
  }) => AppSettings(
    nickname: nickname ?? this.nickname,
    signature: signature ?? this.signature,
    themeSceneId: themeSceneId ?? this.themeSceneId,
    defaultPaperColor: defaultPaperColor ?? this.defaultPaperColor,
    defaultFont: defaultFont ?? this.defaultFont,
    editorFont: editorFont ?? this.editorFont,
  );

  /// 从扁平键值对还原。
  static AppSettings fromMap(Map<String, Object?> map) {
    const fallback = AppSettings();
    return AppSettings(
      nickname: (map['nickname'] as String?) ?? fallback.nickname,
      signature: (map['signature'] as String?) ?? fallback.signature,
      themeSceneId: (map['theme_scene'] as String?) ?? fallback.themeSceneId,
      defaultPaperColor: (map['default_paper_color'] as int?) ?? 0,
      defaultFont: (map['default_font'] as String?) ?? fallback.defaultFont,
      editorFont: (map['editor_font'] as String?) ?? fallback.editorFont,
    );
  }

  /// 摊平成可写入 settings 表的键值对。
  Map<String, Object?> toMap() => <String, Object?>{
    SettingsKeys.nickname: nickname,
    SettingsKeys.signature: signature,
    SettingsKeys.themeScene: themeSceneId,
    SettingsKeys.defaultPaperColor: defaultPaperColor.toString(),
    SettingsKeys.defaultFont: defaultFont,
    SettingsKeys.editorFont: editorFont,
  };
}
