import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

/// 应用数据库入口。
///
/// 负责建库、升级与提供 [Database]。刻意把 DDL 与打开逻辑收拢在此，
/// 让 Repository 只关心 CRUD。
class AppDatabase {
  AppDatabase._(this._db);

  final Database _db;

  Database get db => _db;

  static const int _schemaVersion = AppConstants.dbVersion;

  /// 打开（必要时创建）数据库。
  static Future<AppDatabase> open({
    String? path,
    DatabaseFactory? factory,
  }) async {
    final dbPath =
        path ?? p.join(await getDatabasesPath(), AppConstants.dbName);
    final database = await (factory ?? databaseFactory).openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _schemaVersion,
        onConfigure: (db) async {
          // 打开外键，否则 note_tags 的级联清理不会生效。
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // v1 -> v2：笔记新增贴纸/印章装饰列。旧库里的历史列不再被代码读取，
          // SQLite 保留它们也无害，不做高风险的表重建。
          if (oldVersion < 2) {
            await db.execute(
              "ALTER TABLE notes ADD COLUMN decorations TEXT NOT NULL DEFAULT '[]'",
            );
          }
          // v2 -> v3：字体自定义已移除，清掉遗留的设置项。
          if (oldVersion < 3) {
            await db.delete(
              'settings',
              where: "key IN ('default_font', 'editor_font')",
            );
          }
          // v3 -> v4：花园页的每日心情。
          if (oldVersion < 4) {
            await db.execute(_createDayMoods);
          }
        },
      ),
    );
    return AppDatabase._(database);
  }

  /// 建表语句。拆成独立方法，便于测试直接用内存库执行。
  static Future<void> createSchema(DatabaseExecutor db) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE notes (
        id            TEXT PRIMARY KEY,
        title         TEXT    NOT NULL DEFAULT '',
        body          TEXT    NOT NULL DEFAULT '',
        category      TEXT    NOT NULL DEFAULT 'life',
        paper_color   INTEGER NOT NULL DEFAULT 0,
        decorations   TEXT    NOT NULL DEFAULT '[]',
        is_favorite   INTEGER NOT NULL DEFAULT 0,
        is_pinned     INTEGER NOT NULL DEFAULT 0,
        is_deleted    INTEGER NOT NULL DEFAULT 0,
        deleted_at    INTEGER,
        created_at    INTEGER NOT NULL,
        updated_at    INTEGER NOT NULL
      )
    ''');
    batch.execute(
      'CREATE INDEX idx_notes_list ON notes(is_deleted, is_pinned DESC, updated_at DESC)',
    );
    batch.execute('CREATE INDEX idx_notes_cat ON notes(category, is_deleted)');
    batch.execute('CREATE INDEX idx_notes_search ON notes(title, body)');

    batch.execute('''
      CREATE TABLE tags (
        id         TEXT PRIMARY KEY,
        name       TEXT    NOT NULL UNIQUE,
        color      INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE note_tags (
        note_id TEXT NOT NULL,
        tag_id  TEXT NOT NULL,
        PRIMARY KEY (note_id, tag_id),
        FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE,
        FOREIGN KEY (tag_id)  REFERENCES tags(id)  ON DELETE CASCADE
      )
    ''');
    batch.execute('CREATE INDEX idx_note_tags_tag ON note_tags(tag_id)');

    batch.execute('''
      CREATE TABLE note_images (
        id         TEXT PRIMARY KEY,
        note_id    TEXT    NOT NULL,
        rel_path   TEXT    NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE
      )
    ''');
    batch.execute(
      'CREATE INDEX idx_note_images_note ON note_images(note_id, sort_order)',
    );

    batch.execute('''
      CREATE TABLE strokes (
        id         TEXT PRIMARY KEY,
        note_id    TEXT    NOT NULL,
        color      INTEGER NOT NULL,
        width      REAL    NOT NULL DEFAULT 3.0,
        points     TEXT    NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE
      )
    ''');
    batch.execute('CREATE INDEX idx_strokes_note ON strokes(note_id)');

    batch.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    batch.execute(_createDayMoods);

    await batch.commit(noResult: true);
  }

  /// 每日心情：一天一条，`day` 为 `yyyy-MM-dd`。
  static const String _createDayMoods = '''
    CREATE TABLE IF NOT EXISTS day_moods (
      day        TEXT PRIMARY KEY,
      mood       TEXT    NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''';

  Future<void> close() => _db.close();
}
