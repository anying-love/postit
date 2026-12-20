import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../db/app_database.dart';
import '../../models/note.dart';
import '../../models/note_filter.dart';
import '../../models/note_image.dart';
import '../../models/note_with_tags.dart';
import '../../models/stroke.dart';
import '../../models/tag.dart';
import '../note_repository.dart';

/// 基于 SQLite 的笔记仓库实现。
class SqfliteNoteRepository implements NoteRepository {
  SqfliteNoteRepository(this._appDb);

  final AppDatabase _appDb;

  Database get _db => _appDb.db;

  static const Uuid _uuid = Uuid();

  /// 当前时间戳，所有写入统一走这里。
  static int get _now => DateTime.now().millisecondsSinceEpoch;

  @override
  Future<List<Note>> query(NoteFilter filter) async {
    final where = <String>[];
    final args = <Object?>[];

    where.add('n.is_deleted = ?');
    args.add(filter.trash ? 1 : 0);

    if (filter.categoryId != null) {
      where.add('n.category = ?');
      args.add(filter.categoryId);
    }
    if (filter.favoriteOnly) {
      where.add('n.is_favorite = 1');
    }
    if (filter.keyword.trim().isNotEmpty) {
      where.add('(n.title LIKE ? OR n.body LIKE ?)');
      final like = '%${filter.keyword.trim()}%';
      args
        ..add(like)
        ..add(like);
    }
    if (filter.tagId != null) {
      where.add(
        'EXISTS (SELECT 1 FROM note_tags nt '
        'WHERE nt.note_id = n.id AND nt.tag_id = ?)',
      );
      args.add(filter.tagId);
    }
    if (filter.createdFrom != null) {
      where.add('n.created_at >= ?');
      args.add(filter.createdFrom);
    }
    if (filter.createdTo != null) {
      where.add('n.created_at < ?');
      args.add(filter.createdTo);
    }

    final rows = await _db.rawQuery(
      'SELECT n.* FROM notes n WHERE ${where.join(' AND ')} '
      'ORDER BY n.is_pinned DESC, n.updated_at DESC',
      args,
    );
    return rows.map(Note.fromMap).toList(growable: false);
  }

  @override
  Future<List<NoteWithTags>> queryWithTags(NoteFilter filter) async {
    final notes = await query(filter);
    if (notes.isEmpty) return const <NoteWithTags>[];

    final ids = notes.map((e) => e.id).toList(growable: false);
    final placeholders = List<String>.filled(ids.length, '?').join(',');

    final tagRows = await _db.rawQuery(
      'SELECT nt.note_id AS note_id, t.* FROM note_tags nt '
      'JOIN tags t ON t.id = nt.tag_id '
      'WHERE nt.note_id IN ($placeholders)',
      ids,
    );

    // 先按 noteId 分组，避免逐条笔记单独查库。
    final grouped = <String, List<Tag>>{};
    for (final row in tagRows) {
      grouped
          .putIfAbsent(row['note_id'] as String, () => <Tag>[])
          .add(Tag.fromMap(row));
    }

    return notes
        .map((n) => NoteWithTags(n, grouped[n.id] ?? const <Tag>[]))
        .toList(growable: false);
  }

  @override
  Future<Note?> findById(String id) async {
    final rows = await _db.query(
      'notes',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : Note.fromMap(rows.first);
  }

  @override
  Future<void> upsert(Note note) async {
    // 不能用 INSERT OR REPLACE：REPLACE 会先删除旧行，外键的
    // ON DELETE CASCADE 会把该笔记的标签、图片、笔迹记录一并清掉。
    // 先 UPDATE、未命中再 INSERT，语义等价且不触发级联。
    final values = note.toMap();
    final updated = await _db.update(
      'notes',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[note.id],
    );
    if (updated == 0) {
      await _db.insert('notes', values);
    }
  }

  /// 新建一条笔记并返回实体。
  @override
  Future<Note> create({
    String title = '',
    String body = '',
    String category = 'life',
    int paperColor = 0,
  }) async {
    final now = _now;
    final note = Note(
      id: _uuid.v4(),
      title: title,
      body: body,
      category: category,
      paperColor: paperColor,
      createdAt: now,
      updatedAt: now,
    );
    await upsert(note);
    return note;
  }

  @override
  Future<void> softDelete(String id) async {
    await _db.update(
      'notes',
      <String, Object?>{
        'is_deleted': 1,
        'deleted_at': _now,
        'updated_at': _now,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<void> restore(String id) async {
    await _db.update(
      'notes',
      <String, Object?>{
        'is_deleted': 0,
        'deleted_at': null,
        'updated_at': _now,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<List<String>> purge(String id) async {
    // 先记下图片路径，库内记录随后级联清理，文件由上层删除。
    final images = await imagesOf(id);
    final paths = images.map((e) => e.relPath).toList(growable: false);

    await _db.transaction((txn) async {
      await txn.delete(
        'note_tags',
        where: 'note_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete(
        'note_images',
        where: 'note_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete(
        'strokes',
        where: 'note_id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.delete('notes', where: 'id = ?', whereArgs: <Object?>[id]);
    });
    return paths;
  }

  @override
  Future<void> setFavorite(String id, bool value) async {
    await _db.update(
      'notes',
      <String, Object?>{'is_favorite': value ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<void> setPinned(String id, bool value) async {
    await _db.update(
      'notes',
      <String, Object?>{'is_pinned': value ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<NoteStats> stats() async {
    Future<int> count(String sql) async {
      final rows = await _db.rawQuery(sql);
      if (rows.isEmpty) return 0;
      final value = rows.first.values.first;
      return value is num ? value.toInt() : 0;
    }

    return NoteStats(
      noteCount: await count('SELECT COUNT(*) FROM notes WHERE is_deleted = 0'),
      tagCount: await count('SELECT COUNT(*) FROM tags'),
      favoriteCount: await count(
        'SELECT COUNT(*) FROM notes '
        'WHERE is_deleted = 0 AND is_favorite = 1',
      ),
    );
  }

  @override
  Future<List<Tag>> tagsOf(String noteId) async {
    final rows = await _db.rawQuery(
      'SELECT t.* FROM note_tags nt JOIN tags t ON t.id = nt.tag_id '
      'WHERE nt.note_id = ? ORDER BY t.created_at ASC',
      <Object?>[noteId],
    );
    return rows.map(Tag.fromMap).toList(growable: false);
  }

  @override
  Future<void> setNoteTags(String noteId, List<String> tagIds) async {
    final unique = tagIds.toSet().toList(growable: false);
    await _db.transaction((txn) async {
      await txn.delete(
        'note_tags',
        where: 'note_id = ?',
        whereArgs: <Object?>[noteId],
      );
      final batch = txn.batch();
      for (final tagId in unique) {
        batch.insert(
          'note_tags',
          NoteTag(noteId: noteId, tagId: tagId).toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<List<NoteImage>> imagesOf(String noteId) async {
    final rows = await _db.query(
      'note_images',
      where: 'note_id = ?',
      whereArgs: <Object?>[noteId],
      orderBy: 'sort_order ASC, created_at ASC',
    );
    return rows.map(NoteImage.fromMap).toList(growable: false);
  }

  @override
  Future<void> addImage(NoteImage image) async {
    await _db.insert(
      'note_images',
      image.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> removeImage(String imageId) async {
    await _db.delete(
      'note_images',
      where: 'id = ?',
      whereArgs: <Object?>[imageId],
    );
  }

  @override
  Future<List<Stroke>> strokesOf(String noteId) async {
    final rows = await _db.query(
      'strokes',
      where: 'note_id = ?',
      whereArgs: <Object?>[noteId],
      orderBy: 'created_at ASC',
    );
    return rows.map(Stroke.fromMap).toList(growable: false);
  }

  @override
  Future<void> saveStrokes(String noteId, List<Stroke> strokes) async {
    await _db.transaction((txn) async {
      await txn.delete(
        'strokes',
        where: 'note_id = ?',
        whereArgs: <Object?>[noteId],
      );
      final batch = txn.batch();
      for (final s in strokes) {
        batch.insert(
          'strokes',
          s.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }
}
