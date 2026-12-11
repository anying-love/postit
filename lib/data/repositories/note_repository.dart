import '../models/note.dart';
import '../models/note_filter.dart';
import '../models/note_image.dart';
import '../models/note_with_tags.dart';
import '../models/stroke.dart';
import '../models/tag.dart';

/// 笔记数据访问接口。
///
/// UI 层只依赖此抽象接口，将来若要换成 JSON / 云端存储，
/// 只需新增一个实现类，界面代码零改动。
abstract class NoteRepository {
  /// 按条件查询笔记。置顶优先，其次按更新时间倒序。
  Future<List<Note>> query(NoteFilter filter);

  /// 查询笔记并附带其标签，便于列表直接渲染。
  Future<List<NoteWithTags>> queryWithTags(NoteFilter filter);

  Future<Note?> findById(String id);

  /// 新建一条笔记并返回实体。
  Future<Note> create({
    String title,
    String body,
    String category,
    int paperColor,
    String fontFamily,
  });

  /// 新建或更新一条笔记。
  Future<void> upsert(Note note);

  /// 软删除：移入回收站，保留数据与图片。
  Future<void> softDelete(String id);

  /// 从回收站还原。
  Future<void> restore(String id);

  /// 彻底删除笔记（级联清理标签关联、笔迹、图片记录）。
  ///
  /// 返回被删除的图片相对路径，由上层负责删除文件。
  Future<List<String>> purge(String id);

  Future<void> setFavorite(String id, bool value);

  Future<void> setPinned(String id, bool value);

  /// 个人中心统计。
  Future<NoteStats> stats();

  // ---- 标签关联 ----
  Future<List<Tag>> tagsOf(String noteId);

  /// 全量覆盖某条笔记的标签关联。
  Future<void> setNoteTags(String noteId, List<String> tagIds);

  // ---- 图片 ----
  Future<List<NoteImage>> imagesOf(String noteId);

  Future<void> addImage(NoteImage image);

  Future<void> removeImage(String imageId);

  // ---- 笔迹 ----
  Future<List<Stroke>> strokesOf(String noteId);

  /// 全量覆盖某条笔记的笔迹。
  Future<void> saveStrokes(String noteId, List<Stroke> strokes);
}
