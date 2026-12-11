import 'package:sqflite/sqflite.dart';

import '../../../core/constants/app_constants.dart';
import '../../db/app_database.dart';
import '../../models/app_settings.dart';
import '../settings_repository.dart';

/// 基于 SQLite 的设置仓库实现。设置项以键值对存放，读取时合并为 [AppSettings]。
class SqfliteSettingsRepository implements SettingsRepository {
  SqfliteSettingsRepository(this._appDb);

  final AppDatabase _appDb;

  Database get _db => _appDb.db;

  @override
  Future<AppSettings> load() async {
    final rows = await _db.query('settings');
    final map = <String, Object?>{
      for (final row in rows) row['key'] as String: row['value'],
    };
    // 整型项在库里以字符串存放，这里还原。
    final color = map[SettingsKeys.defaultPaperColor];
    if (color is String) {
      map[SettingsKeys.defaultPaperColor] = int.tryParse(color) ?? 0;
    }
    return AppSettings.fromMap(map);
  }

  @override
  Future<void> set(String key, Object? value) async {
    if (value == null) {
      await _db.delete('settings', where: 'key = ?', whereArgs: <Object?>[key]);
    } else {
      await _db.insert('settings', <String, Object?>{
        'key': key,
        'value': value.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
