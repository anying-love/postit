import 'package:flutter/widgets.dart' show Offset;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/time_utils.dart';
import '../data/models/note.dart';
import '../data/models/note_filter.dart';
import '../data/models/note_with_tags.dart';
import '../data/models/stroke.dart';
import '../data/models/tag.dart';
import '../data/repositories/impl/sqflite_note_repository.dart';
import '../data/repositories/note_repository.dart';
import 'app_providers.dart';
import 'tag_providers.dart';

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => SqfliteNoteRepository(ref.watch(databaseProvider)),
);

/// 列表筛选条件。
///
/// 注意：这里**不能**调用 `ref.invalidate(notesProvider)`。
/// [notesProvider] 通过 `ref.watch(noteFilterProvider)` 已经建立了依赖，
/// 筛选条件一变它会自动重建；再手动 invalidate 会形成
/// "filter -> notes -> filter" 的循环依赖，Riverpod 会直接抛异常。
class NoteFilterNotifier extends Notifier<NoteFilter> {
  @override
  NoteFilter build() => const NoteFilter();

  void setCategory(String? categoryId) {
    state = categoryId == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(categoryId: categoryId);
  }

  void setKeyword(String keyword) {
    state = state.copyWith(keyword: keyword);
  }

  void setFavoriteOnly(bool value) {
    state = state.copyWith(favoriteOnly: value);
  }

  void setTag(String? tagId) {
    state = tagId == null
        ? state.copyWith(clearTag: true)
        : state.copyWith(tagId: tagId);
  }

  void reset() {
    state = const NoteFilter();
  }
}

final noteFilterProvider = NotifierProvider<NoteFilterNotifier, NoteFilter>(
  NoteFilterNotifier.new,
);

/// 笔记列表：承载所有增删改动作，写库后统一刷新。
class NotesNotifier extends AsyncNotifier<List<NoteWithTags>> {
  @override
  Future<List<NoteWithTags>> build() {
    final repo = ref.watch(noteRepositoryProvider);
    final filter = ref.watch(noteFilterProvider);
    return repo.queryWithTags(filter);
  }

  NoteRepository get _repo => ref.read(noteRepositoryProvider);

  /// 新建一条笔记并返回实体。
  Future<Note> create({String category = 'life', int paperColor = 0}) async {
    final note = await _repo.create(category: category, paperColor: paperColor);
    await refresh();
    return note;
  }

  Future<void> save(Note note) async {
    await _repo.upsert(note.copyWith(updatedAt: nowMs()));
    await refresh();
  }

  Future<void> toggleFavorite(Note note) async {
    await _repo.setFavorite(note.id, !note.isFavorite);
    await refresh();
  }

  Future<void> togglePinned(Note note) async {
    await _repo.setPinned(note.id, !note.isPinned);
    await refresh();
  }

  /// 移入回收站。图片仍属于这条笔记，还原后还能看到。
  Future<void> softDelete(Note note) async {
    await _repo.softDelete(note.id);
    await refresh();
    ref.invalidate(statsProvider);
    ref.invalidate(trashProvider);
  }

  /// 从回收站还原。
  Future<void> restore(Note note) async {
    await _repo.restore(note.id);
    await refresh();
    ref.invalidate(statsProvider);
  }

  /// 彻底删除笔记（含图片文件）。
  Future<void> purge(Note note) async {
    await _purgeOne(note);
    await refresh();
    ref.invalidate(statsProvider);
  }

  /// 清空回收站。
  Future<void> emptyTrash() async {
    final trashed = await _repo.query(const NoteFilter(trash: true));
    for (final note in trashed) {
      await _purgeOne(note);
    }
    await refresh();
    ref.invalidate(statsProvider);
  }

  /// 覆盖某条笔记的标签关联。
  Future<void> setTags(String noteId, List<String> tagIds) async {
    await _repo.setNoteTags(noteId, tagIds);
    await refresh();
    ref.invalidate(tagsProvider);
  }

  /// 删库并清理这条笔记占用的图片文件。
  Future<void> _purgeOne(Note note) async {
    final media = ref.read(mediaRepositoryProvider);
    final paths = await _repo.purge(note.id);
    for (final rel in paths) {
      await media.delete(rel);
    }
    await media.cleanup(note.id);
  }

  /// 按当前筛选条件重新查询。
  Future<void> refresh() async {
    final repo = ref.read(noteRepositoryProvider);
    final filter = ref.read(noteFilterProvider);
    state = AsyncData(await repo.queryWithTags(filter));
  }
}

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<NoteWithTags>>(
  NotesNotifier.new,
);

/// 回收站内容。
final trashProvider = FutureProvider<List<Note>>((ref) async {
  final repo = ref.watch(noteRepositoryProvider);
  return repo.query(const NoteFilter(trash: true));
});

/// 个人中心统计。依赖笔记列表，笔记变化时自动重算。
final statsProvider = FutureProvider<NoteStats>((ref) async {
  ref.watch(notesProvider);
  return ref.watch(noteRepositoryProvider).stats();
});

/// 某个月创建的笔记，用于每月回顾。
final monthNotesProvider = FutureProvider.family<List<NoteWithTags>, DateTime>((
  ref,
  month,
) {
  // 笔记增删后重新查询。
  ref.watch(notesProvider);
  final repo = ref.watch(noteRepositoryProvider);
  final start = DateTime(month.year, month.month);
  final end = DateTime(month.year, month.month + 1);
  return repo.queryWithTags(
    NoteFilter(
      createdFrom: start.millisecondsSinceEpoch,
      createdTo: end.millisecondsSinceEpoch,
    ),
  );
});

/// 供编辑页渲染的笔迹（点集已从持久化格式解出）。
class StrokeView {
  const StrokeView({
    required this.color,
    required this.width,
    required this.points,
  });

  final int color;
  final double width;
  final List<Offset> points;

  StrokeView copyWith({List<Offset>? points}) =>
      StrokeView(color: color, width: width, points: points ?? this.points);

  /// 转成可写入 strokes 表的记录。
  Map<String, Object?> toRow(String noteId, String id) => <String, Object?>{
    'id': id,
    'note_id': noteId,
    'color': color,
    'width': width,
    'points': Stroke.encodePoints(points),
    'created_at': nowMs(),
  };
}

/// 单条笔记的完整编辑数据：笔记本体 + 标签 + 图片绝对路径 + 笔迹。
class NoteDetail {
  const NoteDetail({
    required this.note,
    this.tags = const <Tag>[],
    this.images = const <String>[],
    this.strokes = const <StrokeView>[],
  });

  final Note note;
  final List<Tag> tags;

  /// 图片绝对路径，直接交给 [Image.file]。
  final List<String> images;

  final List<StrokeView> strokes;

  NoteDetail copyWith({
    Note? note,
    List<Tag>? tags,
    List<String>? images,
    List<StrokeView>? strokes,
  }) => NoteDetail(
    note: note ?? this.note,
    tags: tags ?? this.tags,
    images: images ?? this.images,
    strokes: strokes ?? this.strokes,
  );
}

/// 按笔记 id 加载编辑所需的全部数据。
final noteDetailProvider = FutureProvider.family<NoteDetail, String>((
  ref,
  noteId,
) async {
  final repo = ref.watch(noteRepositoryProvider);
  final media = ref.watch(mediaRepositoryProvider);

  final note = await repo.findById(noteId);
  if (note == null) {
    throw StateError('笔记不存在: $noteId');
  }

  final tags = await repo.tagsOf(noteId);
  final images = await repo.imagesOf(noteId);
  final strokes = await repo.strokesOf(noteId);

  final paths = <String>[];
  for (final img in images) {
    paths.add(await media.resolve(img.relPath));
  }

  return NoteDetail(
    note: note,
    tags: tags,
    images: paths,
    strokes: strokes
        .map(
          (s) => StrokeView(
            color: s.colorValue,
            width: s.width,
            points: List<Offset>.of(s.points),
          ),
        )
        .toList(growable: false),
  );
});
