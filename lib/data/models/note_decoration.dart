import 'dart:convert';

/// 装饰的类别：贴纸是图形，印章是带边框的文字戳。
enum DecorationCategory { sticker, stamp }

/// 可贴在便签上的贴纸与印章。
///
/// [id] 是持久化标识，改名会破坏旧数据；[label] 只用于选择器。
enum DecorationKind {
  star('star', '星星', DecorationCategory.sticker, '⭐'),
  flower('flower', '小花', DecorationCategory.sticker, '🌸'),
  heart('heart', '爱心', DecorationCategory.sticker, '💛'),
  clover('clover', '幸运草', DecorationCategory.sticker, '🍀'),
  sparkle('sparkle', '闪光', DecorationCategory.sticker, '✨'),
  moon('moon', '月亮', DecorationCategory.sticker, '🌙'),
  cloud('cloud', '云朵', DecorationCategory.sticker, '☁️'),
  done('done', '已完成', DecorationCategory.stamp, '已完成'),
  important('important', '重要', DecorationCategory.stamp, '重要'),
  idea('idea', '灵感', DecorationCategory.stamp, '灵感'),
  todo('todo', '待办', DecorationCategory.stamp, '待办'),
  read('read', '已读', DecorationCategory.stamp, '已读'),
  pin('pin', '置顶', DecorationCategory.stamp, '置顶');

  const DecorationKind(this.id, this.label, this.category, this.glyph);

  final String id;
  final String label;
  final DecorationCategory category;

  /// 贴纸是 emoji，印章是要绘制的文字。
  final String glyph;

  bool get isStamp => category == DecorationCategory.stamp;

  static DecorationKind? tryFromId(String? id) {
    for (final kind in values) {
      if (kind.id == id) return kind;
    }
    return null;
  }
}

/// 装饰在便签上的位置。固定六个锚点，避免拖拽带来的复杂手势冲突。
enum DecorationSlot {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  topCenter,
  bottomCenter;

  static DecorationSlot fromName(String? name) {
    for (final slot in values) {
      if (slot.name == name) return slot;
    }
    return DecorationSlot.topRight;
  }
}

/// 贴在一条笔记上的一枚装饰。
class NoteDecoration {
  const NoteDecoration({
    required this.kind,
    this.slot = DecorationSlot.topRight,
  });

  final DecorationKind kind;
  final DecorationSlot slot;

  NoteDecoration copyWith({DecorationKind? kind, DecorationSlot? slot}) =>
      NoteDecoration(kind: kind ?? this.kind, slot: slot ?? this.slot);

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.id,
    'slot': slot.name,
  };

  static NoteDecoration? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final kind = DecorationKind.tryFromId(raw['kind'] as String?);
    if (kind == null) return null;
    return NoteDecoration(
      kind: kind,
      slot: DecorationSlot.fromName(raw['slot'] as String?),
    );
  }

  /// 编码成数据库里的一列 JSON 文本。
  static String encodeList(List<NoteDecoration> decorations) =>
      jsonEncode(decorations.map((d) => d.toJson()).toList(growable: false));

  /// 解析失败时返回空列表，脏数据永远不会让笔记打不开。
  static List<NoteDecoration> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const <NoteDecoration>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <NoteDecoration>[];
      final out = <NoteDecoration>[];
      for (final item in decoded) {
        final decoration = tryFromJson(item);
        if (decoration != null) out.add(decoration);
      }
      return List<NoteDecoration>.unmodifiable(out);
    } catch (_) {
      return const <NoteDecoration>[];
    }
  }

  @override
  bool operator ==(Object other) =>
      other is NoteDecoration && other.kind == kind && other.slot == slot;

  @override
  int get hashCode => Object.hash(kind, slot);
}
