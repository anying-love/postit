import 'package:sqflite/sqflite.dart';

import '../../db/app_database.dart';
import '../../models/mood.dart';
import '../mood_repository.dart';

/// 基于 SQLite 的每日心情仓库。
class SqfliteMoodRepository implements MoodRepository {
  SqfliteMoodRepository(this._appDb);

  final AppDatabase _appDb;

  Database get _db => _appDb.db;

  @override
  Future<Map<String, Mood>> all() async {
    final rows = await _db.query('day_moods');
    final result = <String, Mood>{};
    for (final row in rows) {
      final mood = Mood.tryFromId(row['mood'] as String?);
      final day = row['day'];
      if (mood != null && day is String) result[day] = mood;
    }
    return result;
  }

  @override
  Future<void> set(String day, Mood mood) async {
    await _db.insert('day_moods', <String, Object?>{
      'day': day,
      'mood': mood.id,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> clear(String day) async {
    await _db.delete('day_moods', where: 'day = ?', whereArgs: <Object?>[day]);
  }
}
