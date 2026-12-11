import '../models/app_settings.dart';

/// 设置数据访问接口。
abstract class SettingsRepository {
  /// 一次性读取全部设置。
  Future<AppSettings> load();

  /// 写入单个设置项；value 为 null 时删除该项。
  Future<void> set(String key, Object? value);
}
