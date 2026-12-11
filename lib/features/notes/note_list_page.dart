import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/note_card.dart';
import '../../core/widgets/paper_widgets.dart';
import '../../data/models/note.dart';
import '../../data/models/note_with_tags.dart';
import '../../providers/app_providers.dart';
import '../../providers/note_providers.dart';
import '../editor/note_editor_page.dart';

/// 笔记列表页（底部导航第 2 个 Tab）。
///
/// 顶部：标题 + 搜索 + 收藏筛选
/// 中部：分类 Tab（全部/学习/生活记录/旅行计划/我的想法）
/// 下方：笔记卡片网格，长按可删除
class NoteListPage extends ConsumerStatefulWidget {
  const NoteListPage({super.key});

  @override
  ConsumerState<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends ConsumerState<NoteListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// 长按卡片 -> 确认后移入回收站。
  Future<void> _confirmDelete(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t(AppText.deleteNoteTitle)),
        content: Text(context.t(AppText.deleteNoteBody)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.t(AppText.cancel)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.t(AppText.delete)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notesProvider.notifier).softDelete(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final filter = ref.watch(noteFilterProvider);
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _HeaderBar(
              controller: _searchController,
              onSearch: (v) =>
                  ref.read(noteFilterProvider.notifier).setKeyword(v),
              favoriteOnly: filter.favoriteOnly,
              onToggleFavorite: () => ref
                  .read(noteFilterProvider.notifier)
                  .setFavoriteOnly(!filter.favoriteOnly),
            ),
            _CategoryTabs(
              categories: categories,
              selected: filter.categoryId,
              onSelect: (id) =>
                  ref.read(noteFilterProvider.notifier).setCategory(id),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: notesAsync.when(
                data: (items) => _buildList(items, filter.keyword),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: context.t(AppText.loadFailed),
                  subtitle: context.t(AppText.tryAgain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<NoteWithTags> items, String keyword) {
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: keyword.isEmpty
            ? context.t(AppText.emptyListTitle)
            : context.t(AppText.noResultsTitle),
        subtitle: keyword.isEmpty
            ? context.t(AppText.emptyListSubtitle)
            : context.t(AppText.noResultsSubtitle),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(notesProvider.notifier).refresh(),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          // 偏高的比例让卡片更接近"便签纸"的竖长比例
          childAspectRatio: 0.7,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          return NoteCard(
            item: item,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NoteEditorPage(noteId: item.note.id),
              ),
            ),
            onLongPressDelete: () => _confirmDelete(item.note),
          );
        },
      ),
    );
  }
}

/// 分类 Tab：选中项下方有一条短横线。
class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<NoteCategory> categories;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: <Widget>[
          _TabButton(
            label: context.t(AppText.allCategories),
            selected: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final c in categories)
            _TabButton(
              label: context.t(textForCategory(c)),
              selected: selected == c.id,
              onTap: () => onSelect(c.id),
            ),
        ],
      ),
    );
  }
}

/// 顶部栏：标题 + 搜索框 + 收藏筛选。
class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.controller,
    required this.onSearch,
    required this.favoriteOnly,
    required this.onToggleFavorite,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final bool favoriteOnly;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: <Widget>[
          Text(
            context.t(AppText.notesTitle),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SearchField(
              hint: context.t(AppText.notesSearchHint),
              controller: controller,
              onChanged: onSearch,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onToggleFavorite,
            tooltip: context.t(AppText.favoritesOnly),
            icon: Icon(
              favoriteOnly
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: favoriteOnly
                  ? const Color(0xFFE5533D)
                  : AppColors.textSecondary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

/// 分类 Tab：文字 + 选中时显示短下划线。
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: selected ? 20 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
