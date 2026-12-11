import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../providers/app_providers.dart';
import '../../providers/note_providers.dart';
import '../../providers/settings_providers.dart';
import '../editor/note_editor_page.dart';
import '../garden/garden_page.dart';
import '../home/home_page.dart';
import '../notes/note_list_page.dart';
import '../profile/profile_page.dart';

/// 主框架：底部导航 + 中央新建按钮。
///
/// 三个 Tab：首页 / 分类 / 我的，
/// 中央凸起的 ➕ 用来新建笔记（对齐设计稿）。
class RootShell extends ConsumerStatefulWidget {
  const RootShell({super.key});

  @override
  ConsumerState<RootShell> createState() => _RootShellState();
}

class _RootShellState extends ConsumerState<RootShell> {
  /// 新建笔记并跳转到编辑页。
  Future<void> _createNote() async {
    final settings = ref.read(settingsProvider).value;
    final note = await ref
        .read(notesProvider.notifier)
        .create(paperColor: settings?.defaultPaperColor ?? 0);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NoteEditorPage(noteId: note.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(shellTabProvider);
    final accent = ScenePalette.of(
      ThemeScene.fromId(
        ref.watch(settingsProvider).value?.themeSceneId ?? 'sunny',
      ),
    ).accent;

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: const <Widget>[
          HomePage(),
          NoteListPage(),
          GardenPage(),
          ProfilePage(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _NewNoteButton(
        accent: accent,
        onPressed: _createNote,
      ),
      // SafeArea 必须加在这里：手势导航 / 三键导航的手机上，
      // 系统导航栏会盖住自定义底栏，导致图标和文字被截断。
      bottomNavigationBar: SafeArea(
        top: false,
        child: _BottomBar(
          index: index,
          accent: accent,
          onChanged: (i) => ref.read(shellTabProvider.notifier).goTo(i),
        ),
      ),
    );
  }
}

/// 中央新建按钮。
class _NewNoteButton extends StatelessWidget {
  const _NewNoteButton({required this.accent, required this.onPressed});

  final Color accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: accent,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: accent.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        tooltip: context.t(AppText.newNote),
      ),
    );
  }
}

/// 底部导航栏，中间留出 FAB 的位置。
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.accent,
    required this.onChanged,
  });

  final int index;
  final Color accent;
  final ValueChanged<int> onChanged;

  static const List<({AppText label, IconData icon, IconData active})> _items =
      <({AppText label, IconData icon, IconData active})>[
        (
          label: AppText.tabHome,
          icon: Icons.home_outlined,
          active: Icons.home_rounded,
        ),
        (
          label: AppText.tabCategories,
          icon: Icons.grid_view_outlined,
          active: Icons.grid_view_rounded,
        ),
        (
          label: AppText.gardenTitle,
          icon: Icons.spa_outlined,
          active: Icons.spa_rounded,
        ),
        (
          label: AppText.tabProfile,
          icon: Icons.person_outline_rounded,
          active: Icons.person_rounded,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Row(
        children: <Widget>[
          _item(context, 0),
          _item(context, 1),
          // 给中间 FAB 让位
          const SizedBox(width: 68),
          _item(context, 2),
          _item(context, 3),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, int i) {
    final selected = index == i;
    final item = _items[i];
    return Expanded(
      child: InkWell(
        onTap: () => onChanged(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                selected ? item.active : item.icon,
                size: 22,
                color: selected ? accent : AppColors.textSecondary,
              ),
              const SizedBox(height: 3),
              Text(
                context.t(item.label),
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? accent : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
