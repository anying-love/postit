import '../models/mood.dart';

/// 每日心情的持久化接口。
abstract class MoodRepository {
  /// 全部记录，键为 `yyyy-MM-dd`。
  Future<Map<String, Mood>> all();

  /// 写入或覆盖某天的心情。
  Future<void> set(String day, Mood mood);

  /// 删除某天的记录。
  Future<void> clear(String day);
}
