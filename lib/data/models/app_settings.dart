import '../../core/constants/app_constants.dart';

/// 全局设置（内存态）。
class AppSettings {
  const AppSettings({
    this.nickname = '',
    this.signature = '',
    this.themeSceneId = 'sunny',
    this.defaultPaperColor = 0,
    this.language = 'zh',
  });

  final String nickname;
  final String signature;

  /// 当前场景主题 id，见 [ThemeScene]。
  final String themeSceneId;

  /// 新建笔记时默认使用的纸色下标。
  final int defaultPaperColor;

  /// UI 语言代码：`zh` 或 `en`。
  final String language;

  AppSettings copyWith({
    String? nickname,
    String? signature,
    String? themeSceneId,
    int? defaultPaperColor,
    String? language,
  }) => AppSettings(
    nickname: nickname ?? this.nickname,
    signature: signature ?? this.signature,
    themeSceneId: themeSceneId ?? this.themeSceneId,
    defaultPaperColor: defaultPaperColor ?? this.defaultPaperColor,
    language: language ?? this.language,
  );

  /// 从扁平键值对还原。
  static AppSettings fromMap(Map<String, Object?> map) {
    const fallback = AppSettings();
    return AppSettings(
      nickname: (map[SettingsKeys.nickname] as String?) ?? fallback.nickname,
      signature: (map[SettingsKeys.signature] as String?) ?? fallback.signature,
      themeSceneId:
          (map[SettingsKeys.themeScene] as String?) ?? fallback.themeSceneId,
      defaultPaperColor: (map[SettingsKeys.defaultPaperColor] as int?) ?? 0,
      language: (map[SettingsKeys.language] as String?) ?? fallback.language,
    );
  }

  /// 摊平成可写入 settings 表的键值对。
  Map<String, Object?> toMap() => <String, Object?>{
    SettingsKeys.nickname: nickname,
    SettingsKeys.signature: signature,
    SettingsKeys.themeScene: themeSceneId,
    SettingsKeys.defaultPaperColor: defaultPaperColor.toString(),
    SettingsKeys.language: language,
  };
}
