import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_palette.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/note_card.dart';
import '../../core/widgets/paper_widgets.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/note_with_tags.dart';
import '../../providers/app_providers.dart';
import '../../providers/note_providers.dart';
import '../../providers/settings_providers.dart';
import '../editor/note_editor_page.dart';
import 'home_widgets.dart';

/// 首页：问候语 + 搜索 + 4 个分类快捷卡 + 最近笔记。
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final notesAsync = ref.watch(notesProvider);
    final categories = ref.watch(categoriesProvider);

    void goList() => ref.read(shellTabProvider.notifier).goToList();

    void openEditor(String noteId) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => NoteEditorPage(noteId: noteId)),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(child: HomeHeader(nickname: settings.nickname)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: SearchField(
                  hint: '搜索笔记、标签、内容...',
                  onChanged: (value) {
                    ref.read(noteFilterProvider.notifier).setKeyword(value);
                    goList();
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: const Text(
                  '分类',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.7,
                children: categories
                    .map(
                      (c) => HomeCategoryCard(
                        category: c,
                        onTap: () {
                          ref
                              .read(noteFilterProvider.notifier)
                              .setCategory(c.id);
                          goList();
                        },
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: SectionHeader(
                  title: '最近笔记',
                  trailing: GestureDetector(
                    onTap: goList,
                    child: const Text(
                      '查看全部',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ..._recentSlivers(notesAsync, openEditor),
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
    );
  }

  /// 最近笔记：取最新 5 条横向滑动。
  List<Widget> _recentSlivers(
    AsyncValue<List<NoteWithTags>> notesAsync,
    void Function(String) openEditor,
  ) {
    return notesAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return const <Widget>[
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.note_add_outlined,
                title: '还没有笔记',
                subtitle: '点击下方中间的 ➕\n写下第一个想法吧',
              ),
            ),
          ];
        }
        final recent = items.take(5).toList(growable: false);
        return <Widget>[
          SliverToBoxAdapter(
            child: SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: 12, right: 20, left: 20),
                itemCount: recent.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => SizedBox(
                  width: 164,
                  child: NoteCard(
                    item: recent[i],
                    showCategoryIcon: true,
                    onTap: () => openEditor(recent[i].note.id),
                  ),
                ),
              ),
            ),
          ),
        ];
      },
      loading: () => const <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ],
      error: (_, _) => const <Widget>[
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.error_outline_rounded,
            title: '加载失败',
            subtitle: '请稍后重试',
          ),
        ),
      ],
    );
  }
}
