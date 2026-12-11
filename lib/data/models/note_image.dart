/// 笔记中插入的一张图片。
///
/// 图片二进制存放在应用沙盒，数据库只保存相对于「图片根目录」的路径，
/// 这样应用整体迁移目录时无需改库。
class NoteImage {
  const NoteImage({
    required this.id,
    required this.noteId,
    required this.relPath,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final String id;
  final String noteId;

  /// 形如 `images/<noteId>/<uuid>.jpg`。
  final String relPath;

  final int sortOrder;
  final int createdAt;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'note_id': noteId,
    'rel_path': relPath,
    'sort_order': sortOrder,
    'created_at': createdAt,
  };

  factory NoteImage.fromMap(Map<String, Object?> map) => NoteImage(
    id: map['id'] as String,
    noteId: map['note_id'] as String,
    relPath: map['rel_path'] as String,
    sortOrder: (map['sort_order'] as int?) ?? 0,
    createdAt: (map['created_at'] as int?) ?? 0,
  );
}
