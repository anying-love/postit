import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// 图片文件的沙盒存储。
///
/// 设计要点：
/// 1. 图片按笔记分目录存放（`images/<noteId>/xxx.jpg`），删除笔记时整目录清理；
/// 2. 数据库只存相对路径，应用数据目录整体迁移时无需改库；
/// 3. 目录不存在时按需创建，异常一律返回 false 而不抛出，避免影响笔记保存。
class LocalMediaStore {
  LocalMediaStore({Directory? root}) : _injectedRoot = root;

  final Directory? _injectedRoot;
  static const Uuid _uuid = Uuid();

  Directory? _cachedRoot;

  /// 应用的文档目录（测试时可注入临时目录）。
  Future<Directory> _root() async {
    final cached = _cachedRoot;
    if (cached != null) return cached;
    final dir = _injectedRoot ?? await getApplicationDocumentsDirectory();
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    _cachedRoot = dir;
    return dir;
  }

  /// 把图片字节写入沙盒，返回相对路径。
  Future<String> persistBytes(
    List<int> bytes,
    String noteId, {
    String extension = 'jpg',
  }) async {
    final root = await _root();
    final dir = Directory(p.join(root.path, 'images', noteId));
    if (!dir.existsSync()) dir.createSync(recursive: true);

    final file = File(p.join(dir.path, '${_uuid.v4()}.$extension'));
    await file.writeAsBytes(bytes, flush: true);
    return p.join('images', noteId, p.basename(file.path));
  }

  /// 相对路径 -> 绝对路径。
  Future<String> absolutePath(String relPath) async {
    final root = await _root();
    return p.join(root.path, relPath);
  }

  /// 删除单个图片文件。
  Future<void> remove(String relPath) async {
    try {
      final full = await absolutePath(relPath);
      final f = File(full);
      if (f.existsSync()) await f.delete();
    } on FileSystemException {
      // 文件可能已被清理，忽略。
    }
  }

  /// 清理某条笔记遗留的空目录。
  Future<void> cleanupEmptyNoteDir(String noteId) async {
    try {
      final root = await _root();
      final dir = Directory(p.join(root.path, 'images', noteId));
      if (dir.existsSync() && dir.listSync().isEmpty) {
        await dir.delete();
      }
    } on FileSystemException {
      // 忽略。
    }
  }
}

/// 图片仓库接口。
abstract class MediaRepository {
  /// 保存图片字节，返回相对路径。
  /// [extension] 不带点号，例如 `jpg` / `png`。
  Future<String> save(List<int> bytes, String noteId, {String extension});

  /// 相对路径 -> 绝对路径。
  Future<String> resolve(String relPath);

  /// 删除图片文件。
  Future<void> delete(String relPath);

  /// 清理空目录。
  Future<void> cleanup(String noteId);
}

/// [LocalMediaStore] 的接口适配，便于在 Provider 中替换实现做测试。
class LocalMediaRepository implements MediaRepository {
  LocalMediaRepository([LocalMediaStore? store])
    : _store = store ?? LocalMediaStore();

  final LocalMediaStore _store;

  @override
  Future<String> save(
    List<int> bytes,
    String noteId, {
    String extension = 'jpg',
  }) => _store.persistBytes(bytes, noteId, extension: extension);

  @override
  Future<String> resolve(String relPath) => _store.absolutePath(relPath);

  @override
  Future<void> delete(String relPath) => _store.remove(relPath);

  @override
  Future<void> cleanup(String noteId) => _store.cleanupEmptyNoteDir(noteId);
}

/// 图片扩展名推断：Android 相册多为 jpg/png，这里做保守处理。
String extensionOf(String filePath) {
  final ext = p.extension(filePath).toLowerCase();
  if (ext.isEmpty || ext == '.') return 'jpg';
  return ext.replaceFirst('.', '');
}
