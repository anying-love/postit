import 'package:flutter_riverpod/flutter_riverpod.dart' as rp;
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show NotifierProvider, Provider;

import '../core/constants/app_constants.dart';
import '../data/db/app_database.dart';
import '../data/repositories/impl/local_media_store.dart';

/// 数据库实例。启动时在 `app.dart` 中以 overrideWithValue 注入，
/// 这样测试可以替换为内存数据库。
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider 必须在启动时初始化');
});

/// 图片文件的沙盒存储。
final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => LocalMediaRepository(),
);

/// 四个内置分类，顺序与设计稿一致。
final categoriesProvider = Provider<List<NoteCategory>>(
  (ref) => NoteCategory.values,
);

/// 底部导航当前选中的 Tab 下标。
///
/// 放在 Provider 里而不是 Shell 的局部 state，是为了让首页里的
/// "查看全部"、分类卡等入口能够切换到"分类"页。
class ShellTabNotifier extends rp.Notifier<int> {
  @override
  int build() => 0;

  void goTo(int index) => state = index;

  void goToList() => state = 1;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, int>(
  ShellTabNotifier.new,
);
