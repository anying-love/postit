import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:postit_note_v2/data/models/app_settings.dart';
import 'package:postit_note_v2/data/models/note_filter.dart';
import 'package:postit_note_v2/providers/app_providers.dart';
import 'package:postit_note_v2/providers/note_providers.dart';
import 'package:postit_note_v2/providers/tag_providers.dart';

import 'fakes.dart';

/// 用内存仓库替换 SQLite，验证 Provider 层的业务逻辑：
/// 列表加载、筛选、收藏/置顶、回收站、统计、标签复用。
void main() {
  // Provider 内部会触碰 ServicesBinding，必须先初始化。
  TestWidgetsFlutterBinding.ensureInitialized();

  late InMemoryNoteRepository noteRepo;
  late InMemoryTagRepository tagRepo;
  late ProviderContainer container;

  setUp(() {
    noteRepo = InMemoryNoteRepository();
    tagRepo = InMemoryTagRepository();

    container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(noteRepo),
        tagRepositoryProvider.overrideWithValue(tagRepo),
        mediaRepositoryProvider.overrideWithValue(InMemoryMediaRepository()),
      ],
    );
    // 让异步 notifier 完成首次 build。
    container.listen(notesProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> seed() async {
    final study = await noteRepo.create(
      title: 'Flutter study',
      body: 'Widget',
      category: 'study',
    );
    final travel = await noteRepo.create(
      title: 'Travel plan',
      body: 'Kyoto',
      category: 'travel',
    );
    final mood = await noteRepo.create(title: 'Today mood', body: 'good');
    await noteRepo.setFavorite(mood.id, true);
    await noteRepo.setPinned(travel.id, true);
    expect(study.id.isNotEmpty, isTrue);
    await container.read(notesProvider.notifier).refresh();
  }

  group('notes list', () {
    test('starts empty', () async {
      await settle();
      expect(container.read(notesProvider).value, isEmpty);
    });

    test('new notes appear in the list', () async {
      await settle();
      await noteRepo.create(title: 'hello');
      await container.read(notesProvider.notifier).refresh();
      await settle();
      expect(container.read(notesProvider).value!.length, 1);
    });

    test('pinned note is listed first', () async {
      await settle();
      await seed();
      await settle();
      final list = container.read(notesProvider).value!;
      expect(list.first.note.isPinned, isTrue);
    });

    test('soft delete removes note from active list', () async {
      await settle();
      await seed();
      final list = container.read(notesProvider).value!;
      await container.read(notesProvider.notifier).softDelete(list.first.note);
      await settle();
      expect(container.read(notesProvider).value!.length, 2);
    });

    test('restore brings note back', () async {
      await settle();
      await seed();
      final list = container.read(notesProvider).value!;
      final target = list.last.note;
      await container.read(notesProvider.notifier).softDelete(target);
      await container.read(notesProvider.notifier).restore(target);
      await settle();
      expect(container.read(notesProvider).value!.length, 3);
    });
  });

  group('filters', () {
    test('category filter narrows the list', () async {
      await settle();
      await seed();
      container.read(noteFilterProvider.notifier).setCategory('travel');
      await settle();
      final list = container.read(notesProvider).value!;
      expect(list.length, 1);
      expect(list.first.note.title, 'Travel plan');
    });

    test('keyword filter matches body', () async {
      await settle();
      await seed();
      container.read(noteFilterProvider.notifier).setKeyword('Kyoto');
      await settle();
      expect(container.read(notesProvider).value!.length, 1);
    });

    test('favorite filter narrows the list', () async {
      await settle();
      await seed();
      container.read(noteFilterProvider.notifier).setFavoriteOnly(true);
      await settle();
      final list = container.read(notesProvider).value!;
      expect(list.length, 1);
      expect(list.first.note.isFavorite, isTrue);
    });

    test('reset clears every filter', () async {
      await settle();
      await seed();
      final filter = container.read(noteFilterProvider.notifier);
      filter.setCategory('travel');
      filter.setKeyword('Kyoto');
      filter.setFavoriteOnly(true);
      filter.reset();
      await settle();

      final state = container.read(noteFilterProvider);
      expect(state.categoryId, isNull);
      expect(state.keyword, '');
      expect(state.favoriteOnly, isFalse);
      expect(container.read(notesProvider).value!.length, 3);
    });
  });

  group('tags', () {
    test('same name tag is reused', () async {
      final a = await tagRepo.upsert('study');
      final b = await tagRepo.upsert('study');
      expect(a.id, b.id);
    });

    test('usage count reflects linked notes', () async {
      final tag = await tagRepo.upsert('common');
      tagRepo.link('n1', tag.id);
      tagRepo.link('n2', tag.id);
      expect((await tagRepo.usageCounts())[tag.id], 2);
    });
  });

  group('settings defaults', () {
    test('AppSettings falls back to defaults when map is empty', () {
      final s = AppSettings.fromMap(const <String, Object?>{});
      expect(s.nickname, '');
      expect(s.themeSceneId, 'sunny');
      expect(s.defaultPaperColor, 0);
      expect(s.language, 'zh');
    });

    test('copyWith changes only the given field', () {
      const s = AppSettings();
      final updated = s.copyWith(nickname: 'Bob');
      expect(updated.nickname, 'Bob');
      expect(updated.signature, s.signature);
    });
  });

  group('NoteFilter equality', () {
    test('identical filters are equal', () {
      expect(const NoteFilter(keyword: 'a'), const NoteFilter(keyword: 'a'));
      expect(
        const NoteFilter(keyword: 'a'),
        isNot(const NoteFilter(keyword: 'b')),
      );
    });

    test('date range filters notes', () async {
      final repo = InMemoryNoteRepository();
      final first = await repo.create(title: 'first');
      final second = await repo.create(title: 'second');
      final third = await repo.create(title: 'third');

      final ranged = await repo.query(
        NoteFilter(createdFrom: second.createdAt, createdTo: third.createdAt),
      );
      expect(ranged.map((n) => n.id), <String>[second.id]);
      expect(ranged.map((n) => n.id), isNot(contains(first.id)));
    });
  });
}
