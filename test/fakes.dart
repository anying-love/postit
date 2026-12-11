import 'package:postit_note_v2/data/models/note.dart';
import 'package:postit_note_v2/data/models/note_filter.dart';
import 'package:postit_note_v2/data/models/note_image.dart';
import 'package:postit_note_v2/data/models/note_with_tags.dart';
import 'package:postit_note_v2/data/models/stroke.dart';
import 'package:postit_note_v2/data/models/tag.dart';
import 'package:postit_note_v2/data/models/tag_link.dart';
import 'package:postit_note_v2/data/models/mood.dart';
import 'package:postit_note_v2/data/repositories/impl/local_media_store.dart';
import 'package:postit_note_v2/data/repositories/mood_repository.dart';
import 'package:postit_note_v2/data/repositories/note_repository.dart';
import 'package:postit_note_v2/data/repositories/tag_repository.dart';

/// 内存版笔记仓库，语义与 SQL 实现保持一致。
/// 用于在没有原生 SQLite 的环境下验证 Provider 层的业务逻辑。
class InMemoryNoteRepository implements NoteRepository {
  InMemoryNoteRepository();

  final List<Note> _notes = <Note>[];
  final Map<String, List<Tag>> _tagsOf = <String, List<Tag>>{};
  final Map<String, List<NoteImage>> _images = <String, List<NoteImage>>{};
  final Map<String, List<Stroke>> _strokes = <String, List<Stroke>>{};
  int _seq = 0;

  int get _now => 1700000000000 + _seq;

  @override
  Future<Note> create({
    String title = '',
    String body = '',
    String category = 'life',
    int paperColor = 0,
  }) async {
    _seq++;
    final note = Note(
      id: 'n$_seq',
      title: title,
      body: body,
      category: category,
      paperColor: paperColor,
      createdAt: _now,
      updatedAt: _now,
    );
    _notes.add(note);
    return note;
  }

  /// 供测试直接按 id 取出笔记。
  Note? byId(String id) {
    for (final n in _notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  /// 与 SqfliteNoteRepository.query 的 SQL 条件保持等价。
  List<Note> _filter(NoteFilter f) {
    final kw = f.keyword.trim();
    final result = _notes.where((n) {
      if (n.isDeleted != f.trash) return false;
      if (f.categoryId != null && n.category != f.categoryId) return false;
      if (f.favoriteOnly && !n.isFavorite) return false;
      if (kw.isNotEmpty && !n.title.contains(kw) && !n.body.contains(kw)) {
        return false;
      }
      final created = n.createdAt;
      if (f.createdFrom != null && created < f.createdFrom!) return false;
      if (f.createdTo != null && created >= f.createdTo!) return false;
      return true;
    }).toList();

    result.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return result;
  }

  @override
  Future<List<Note>> query(NoteFilter filter) async => _filter(filter);

  @override
  Future<List<NoteWithTags>> queryWithTags(NoteFilter filter) async =>
      _filter(filter)
          .map((n) => NoteWithTags(n, _tagsOf[n.id] ?? const <Tag>[]))
          .toList(growable: false);

  @override
  Future<Note?> findById(String id) async {
    for (final n in _notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  @override
  Future<void> upsert(Note note) async {
    _notes.removeWhere((n) => n.id == note.id);
    _notes.add(note);
  }

  @override
  Future<void> softDelete(String id) async {
    final n = await findById(id);
    if (n == null) return;
    await upsert(n.copyWith(isDeleted: true, deletedAt: _now));
  }

  @override
  Future<void> restore(String id) async {
    final n = await findById(id);
    if (n == null) return;
    await upsert(n.copyWith(isDeleted: false, clearDeletedAt: true));
  }

  @override
  Future<List<String>> purge(String id) async {
    final paths = (_images.remove(id) ?? const <NoteImage>[])
        .map((e) => e.relPath)
        .toList(growable: false);
    _notes.removeWhere((n) => n.id == id);
    _tagsOf.remove(id);
    _strokes.remove(id);
    return paths;
  }

  @override
  Future<void> setFavorite(String id, bool value) async {
    final n = await findById(id);
    if (n != null) await upsert(n.copyWith(isFavorite: value));
  }

  @override
  Future<void> setPinned(String id, bool value) async {
    final n = await findById(id);
    if (n != null) await upsert(n.copyWith(isPinned: value));
  }

  @override
  Future<NoteStats> stats() async {
    final active = _notes.where((n) => !n.isDeleted).toList();
    final tagIds = <String>{
      for (final list in _tagsOf.values) ...list.map((e) => e.id),
    };
    return NoteStats(
      noteCount: active.length,
      tagCount: tagIds.length,
      favoriteCount: active.where((n) => n.isFavorite).length,
    );
  }

  @override
  Future<List<Tag>> tagsOf(String noteId) async =>
      _tagsOf[noteId] ?? const <Tag>[];

  @override
  Future<void> setNoteTags(String noteId, List<String> tagIds) async {
    _tagsOf[noteId] = tagIds
        .map((id) => Tag(id: id, name: id, createdAt: 0))
        .toList(growable: false);
  }

  @override
  Future<List<NoteImage>> imagesOf(String noteId) async =>
      _images[noteId] ?? const <NoteImage>[];

  @override
  Future<void> addImage(NoteImage image) async {
    _images.putIfAbsent(image.noteId, () => <NoteImage>[]).add(image);
  }

  @override
  Future<void> removeImage(String imageId) async {
    for (final list in _images.values) {
      list.removeWhere((e) => e.id == imageId);
    }
  }

  @override
  Future<List<Stroke>> strokesOf(String noteId) async =>
      _strokes[noteId] ?? const <Stroke>[];

  @override
  Future<void> saveStrokes(String noteId, List<Stroke> strokes) async {
    _strokes[noteId] = List<Stroke>.of(strokes);
  }
}

/// 内存版媒体仓库，避免测试触碰 path_provider 平台通道。
class InMemoryMediaRepository implements MediaRepository {
  final List<String> saved = <String>[];
  final List<String> deleted = <String>[];

  @override
  Future<String> save(
    List<int> bytes,
    String noteId, {
    String extension = 'jpg',
  }) async {
    final path = 'images/$noteId/${saved.length}.$extension';
    saved.add(path);
    return path;
  }

  @override
  Future<String> resolve(String relPath) async => '/tmp/$relPath';

  @override
  Future<void> delete(String relPath) async => deleted.add(relPath);

  @override
  Future<void> cleanup(String noteId) async {}
}

/// 内存版标签仓库。
class InMemoryTagRepository implements TagRepository {
  InMemoryTagRepository();

  final List<Tag> _tags = <Tag>[];
  final Map<String, List<String>> _notesOf = <String, List<String>>{};
  int _seq = 0;

  @override
  Future<List<Tag>> all() async => List<Tag>.of(_tags);

  @override
  Future<Tag?> findByName(String name) async {
    final target = name.trim();
    for (final tag in _tags) {
      if (tag.name == target) return tag;
    }
    return null;
  }

  @override
  Future<Tag> upsert(String name, {int color = 0}) async {
    final existing = await findByName(name);
    if (existing != null) return existing;
    _seq++;
    final tag = Tag(
      id: 't$_seq',
      name: name.trim(),
      color: color,
      createdAt: _seq,
    );
    _tags.add(tag);
    return tag;
  }

  @override
  Future<void> rename(Tag tag, String newName) async {
    final i = _tags.indexWhere((e) => e.id == tag.id);
    if (i >= 0) _tags[i] = tag.copyWith(name: newName.trim());
  }

  @override
  Future<void> remove(String id) async {
    _tags.removeWhere((e) => e.id == id);
    _notesOf.remove(id);
  }

  @override
  Future<Map<String, int>> usageCounts() async {
    final result = <String, int>{};
    for (final tag in _tags) {
      result[tag.id] = _notesOf[tag.id]?.length ?? 0;
    }
    return result;
  }

  /// 记录笔记与标签的关联，供 usageCounts 统计。
  void link(String noteId, String tagId) {
    _notesOf.putIfAbsent(tagId, () => <String>[]).add(noteId);
  }

  @override
  Future<List<TagLink>> coOccurrence() async {
    final tagsByNote = <String, List<String>>{};
    _notesOf.forEach((tagId, noteIds) {
      for (final noteId in noteIds) {
        tagsByNote.putIfAbsent(noteId, () => <String>[]).add(tagId);
      }
    });
    final counts = <String, int>{};
    for (final tags in tagsByNote.values) {
      for (var i = 0; i < tags.length; i++) {
        for (var j = i + 1; j < tags.length; j++) {
          final pair = tags[i].compareTo(tags[j]) < 0
              ? '${tags[i]}|${tags[j]}'
              : '${tags[j]}|${tags[i]}';
          counts[pair] = (counts[pair] ?? 0) + 1;
        }
      }
    }
    return <TagLink>[
      for (final entry in counts.entries)
        TagLink(
          a: entry.key.split('|')[0],
          b: entry.key.split('|')[1],
          weight: entry.value,
        ),
    ];
  }
}

/// 内存版心情仓库。
class InMemoryMoodRepository implements MoodRepository {
  final Map<String, Mood> _moods = <String, Mood>{};

  @override
  Future<Map<String, Mood>> all() async => Map<String, Mood>.of(_moods);

  @override
  Future<void> set(String day, Mood mood) async => _moods[day] = mood;

  @override
  Future<void> clear(String day) async => _moods.remove(day);
}
