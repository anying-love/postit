import '../../core/constants/app_constants.dart';
import 'note_decoration.dart';

/// 一条笔记的领域模型。
///
/// [id] 使用 uuid v4；时间戳统一为毫秒级 Unix 时间。
class Note {
  const Note({
    required this.id,
    this.title = '',
    this.body = '',
    this.category = 'life',
    this.paperColor = 0,
    this.fontFamily = AppConstants.defaultFontId,
    this.decorations = const <NoteDecoration>[],
    this.isFavorite = false,
    this.isPinned = false,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String category;

  /// 便签纸色在 [PaperPalette.colors] 中的下标。
  final int paperColor;

  /// 字体族 id，见 [AppFontFamilies]。
  final String fontFamily;

  /// 贴在便签上的贴纸与印章。
  final List<NoteDecoration> decorations;

  final bool isFavorite;
  final bool isPinned;

  /// 软删除标记：为 true 表示在回收站中。
  final bool isDeleted;

  /// 进入回收站的时间；未删除时为 null。
  final int? deletedAt;

  final int createdAt;
  final int updatedAt;

  NoteCategory get categoryEnum => NoteCategory.fromId(category);

  /// 标题为空时用正文首行兜底，保证卡片上永远有可展示的文字。
  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final firstLine = body
        .split('\n')
        .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '')
        .trim();
    if (firstLine.isEmpty) return '无标题笔记';
    return firstLine.length > 24 ? '${firstLine.substring(0, 24)}…' : firstLine;
  }

  /// 列表卡片上展示的正文摘要（去掉标题占用的首行）。
  String get previewBody {
    final lines = body.split('\n');
    final start = title.trim().isNotEmpty ? 0 : 1;
    final rest = lines.skip(start).join('\n').trim();
    return rest.isEmpty ? body.trim() : rest;
  }

  /// 用于给卡片生成"稳定"的随机微旋转角：同一个 id 永远得到同一个角度。
  double get tiltRadians {
    if (id.isEmpty) return 0;
    var hash = 0;
    for (final unit in id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    // ±1.6 度，视觉上像随手贴上去但不至于影响阅读。
    return ((hash % 33) - 16) / 1000.0 * 1.0;
  }

  Note copyWith({
    String? title,
    String? body,
    String? category,
    int? paperColor,
    String? fontFamily,
    List<NoteDecoration>? decorations,
    bool? isFavorite,
    bool? isPinned,
    bool? isDeleted,
    int? deletedAt,
    bool clearDeletedAt = false,
    int? createdAt,
    int? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      paperColor: paperColor ?? this.paperColor,
      fontFamily: fontFamily ?? this.fontFamily,
      decorations: decorations ?? this.decorations,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'title': title,
    'body': body,
    'category': category,
    'paper_color': paperColor,
    'font_family': fontFamily,
    'decorations': NoteDecoration.encodeList(decorations),
    'is_favorite': isFavorite ? 1 : 0,
    'is_pinned': isPinned ? 1 : 0,
    'is_deleted': isDeleted ? 1 : 0,
    'deleted_at': deletedAt,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  factory Note.fromMap(Map<String, Object?> map) => Note(
    id: map['id'] as String,
    title: (map['title'] as String?) ?? '',
    body: (map['body'] as String?) ?? '',
    category: (map['category'] as String?) ?? 'life',
    paperColor: (map['paper_color'] as int?) ?? 0,
    fontFamily: (map['font_family'] as String?) ?? AppConstants.defaultFontId,
    decorations: NoteDecoration.decodeList(map['decorations'] as String?),
    isFavorite: ((map['is_favorite'] as int?) ?? 0) == 1,
    isPinned: ((map['is_pinned'] as int?) ?? 0) == 1,
    isDeleted: ((map['is_deleted'] as int?) ?? 0) == 1,
    deletedAt: map['deleted_at'] as int?,
    createdAt: (map['created_at'] as int?) ?? 0,
    updatedAt: (map['updated_at'] as int?) ?? 0,
  );

  @override
  bool operator ==(Object other) => other is Note && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
