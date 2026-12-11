import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../db/app_database.dart';
import '../../models/tag.dart';
import '../tag_repository.dart';

/// 基于 SQLite 的标签仓库实现。
class SqfliteTagRepository implements TagRepository {
  SqfliteTagRepository(this._appDb);

  final AppDatabase _appDb;

  Database get _db => _appDb.db;

  static const Uuid _uuid = Uuid();

  @override
  Future<List<Tag>> all() async {
    final rows = await _db.query('tags', orderBy: 'created_at ASC');
    return rows.map(Tag.fromMap).toList(growable: false);
  }

  @override
  Future<Tag?> findByName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final rows = await _db.query(
      'tags',
      where: 'name = ?',
      whereArgs: <Object?>[trimmed],
      limit: 1,
    );
    return rows.isEmpty ? null : Tag.fromMap(rows.first);
  }

  @override
  Future<Tag> upsert(String name, {int color = 0}) async {
    // 同名标签直接复用，避免出现"学习"与"学习 "这类重复项。
    final existing = await findByName(name);
    if (existing != null) return existing;

    final tag = Tag(
      id: _uuid.v4(),
      name: name.trim(),
      color: color,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _db.insert(
      'tags',
      tag.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return tag;
  }

  @override
  Future<void> rename(Tag tag, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == tag.name) return;
    await _db.update(
      'tags',
      <String, Object?>{'name': trimmed},
      where: 'id = ?',
      whereArgs: <Object?>[tag.id],
    );
  }

  @override
  Future<void> remove(String id) async {
    await _db.delete('tags', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  @override
  Future<Map<String, int>> usageCounts() async {
    final rows = await _db.rawQuery(
      'SELECT tag_id, COUNT(*) AS c FROM note_tags GROUP BY tag_id',
    );
    final result = <String, int>{};
    for (final row in rows) {
      final count = row['c'];
      result[row['tag_id'] as String] = count is num ? count.toInt() : 0;
    }
    return result;
  }
}
