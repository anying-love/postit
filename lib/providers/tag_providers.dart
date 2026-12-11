import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/tag.dart';
import '../data/models/tag_link.dart';
import '../data/repositories/impl/sqflite_tag_repository.dart';
import '../data/repositories/tag_repository.dart';
import 'app_providers.dart';

final tagRepositoryProvider = Provider<TagRepository>(
  (ref) => SqfliteTagRepository(ref.watch(databaseProvider)),
);

/// 全部标签。标签变更后由写入方 invalidate。
final tagsProvider = FutureProvider<List<Tag>>(
  (ref) => ref.watch(tagRepositoryProvider).all(),
);

/// 每个标签被多少条笔记使用，决定星图气泡的大小。
final tagUsageProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(tagRepositoryProvider).usageCounts(),
);

/// 同时出现的标签对，决定星图的连线。
final tagLinksProvider = FutureProvider<List<TagLink>>(
  (ref) => ref.watch(tagRepositoryProvider).coOccurrence(),
);
