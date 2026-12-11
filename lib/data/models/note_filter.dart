/// 列表查询条件。所有条件都会被下推到 SQL，避免全量读进内存过滤。
class NoteFilter {
  const NoteFilter({
    this.categoryId,
    this.keyword = '',
    this.favoriteOnly = false,
    this.trash = false,
    this.tagId,
  });

  /// 为 null 表示"全部"。
  final String? categoryId;

  final String keyword;

  final bool favoriteOnly;

  /// 为 true 时查询回收站（已删除）的笔记。
  final bool trash;

  /// 按标签过滤；为 null 表示不限。
  final String? tagId;

  NoteFilter copyWith({
    String? categoryId,
    String? keyword,
    bool? favoriteOnly,
    bool? trash,
    String? tagId,
    bool clearCategory = false,
    bool clearTag = false,
  }) => NoteFilter(
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    keyword: keyword ?? this.keyword,
    favoriteOnly: favoriteOnly ?? this.favoriteOnly,
    trash: trash ?? this.trash,
    tagId: clearTag ? null : (tagId ?? this.tagId),
  );

  @override
  bool operator ==(Object other) =>
      other is NoteFilter &&
      other.categoryId == categoryId &&
      other.keyword == keyword &&
      other.favoriteOnly == favoriteOnly &&
      other.trash == trash &&
      other.tagId == tagId;

  @override
  int get hashCode =>
      Object.hash(categoryId, keyword, favoriteOnly, trash, tagId);
}

/// 统计数据，用于个人中心的三格数字。
class NoteStats {
  const NoteStats({
    this.noteCount = 0,
    this.tagCount = 0,
    this.favoriteCount = 0,
  });

  /// 未删除的笔记总数。
  final int noteCount;

  final int tagCount;

  final int favoriteCount;
}
