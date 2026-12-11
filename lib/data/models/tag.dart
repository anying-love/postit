/// 标签。
class Tag {
  const Tag({
    required this.id,
    required this.name,
    this.color = 0,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// 标签色在 [PaperPalette.colors] 中的下标。
  final int color;

  final int createdAt;

  Tag copyWith({String? name, int? color}) => Tag(
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'name': name,
    'color': color,
    'created_at': createdAt,
  };

  factory Tag.fromMap(Map<String, Object?> map) => Tag(
    id: map['id'] as String,
    name: (map['name'] as String?) ?? '',
    color: (map['color'] as int?) ?? 0,
    createdAt: (map['created_at'] as int?) ?? 0,
  );

  @override
  bool operator ==(Object other) => other is Tag && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// 笔记与标签的关联记录。
class NoteTag {
  const NoteTag({required this.noteId, required this.tagId});

  final String noteId;
  final String tagId;

  Map<String, Object?> toMap() => <String, Object?>{
    'note_id': noteId,
    'tag_id': tagId,
  };
}
