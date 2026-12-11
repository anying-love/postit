import '../models/tag.dart';
import '../models/tag_link.dart';

/// 标签数据访问接口。
abstract class TagRepository {
  Future<List<Tag>> all();

  /// 按名称查找；不存在返回 null。
  Future<Tag?> findByName(String name);

  /// 新建或按名称复用标签。
  Future<Tag> upsert(String name, {int color});

  Future<void> rename(Tag tag, String newName);

  Future<void> remove(String id);

  /// 每个标签关联的笔记数量。
  Future<Map<String, int>> usageCounts();

  /// 同时出现在同一条笔记里的标签对及次数，用于星图的连线。
  Future<List<TagLink>> coOccurrence();
}
