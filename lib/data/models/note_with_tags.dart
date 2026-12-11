import 'note.dart';
import 'tag.dart';

/// 笔记 + 其标签列表的组合对象，供列表直接渲染。
class NoteWithTags {
  const NoteWithTags(this.note, this.tags);

  final Note note;
  final List<Tag> tags;
}
