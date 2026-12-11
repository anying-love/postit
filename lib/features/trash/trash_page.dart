import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/date_utils.dart' as fmt;
import '../../core/widgets/common_widgets.dart';
import '../../data/models/note.dart';
import '../../providers/note_providers.dart';

/// 回收站：已删除的笔记可还原或彻底删除。
class TrashPage extends ConsumerWidget {
  const TrashPage({super.key});

  Future<void> _emptyAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t(AppText.emptyTrashTitle)),
        content: Text(context.t(AppText.emptyTrashBody)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.t(AppText.cancel)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.t(AppText.clear)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notesProvider.notifier).emptyTrash();
      ref.invalidate(trashProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trashAsync = ref.watch(trashProvider);
    final count = trashAsync.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t(AppText.trashTitle)),
        actions: <Widget>[
          if (count > 0)
            TextButton(
              onPressed: () => _emptyAll(context, ref),
              child: Text(context.t(AppText.clear)),
            ),
        ],
      ),
      body: trashAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.delete_outline_rounded,
              title: context.t(AppText.trashEmptyTitle),
              subtitle: context.t(AppText.trashEmptySubtitle),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _TrashTile(note: items[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyState(
          icon: Icons.error_outline_rounded,
          title: context.t(AppText.loadFailed),
        ),
      ),
    );
  }
}

/// 回收站中的单条笔记。
class _TrashTile extends ConsumerWidget {
  const _TrashTile({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  note.displayTitle.isEmpty
                      ? context.t(AppText.untitledNote)
                      : note.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.t(
                    AppText.deletedAt,
                    args: <String, String>{
                      'date': fmt.DateUtils.shortDate(
                        note.deletedAt ?? note.updatedAt,
                        context.languageCode,
                      ),
                    },
                  ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.t(AppText.restore),
            onPressed: () async {
              await ref.read(notesProvider.notifier).restore(note);
              ref.invalidate(trashProvider);
            },
            icon: const Icon(
              Icons.restore_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            tooltip: context.t(AppText.deleteForever),
            onPressed: () async {
              await ref.read(notesProvider.notifier).purge(note);
              ref.invalidate(trashProvider);
            },
            icon: const Icon(
              Icons.delete_forever_rounded,
              size: 20,
              color: Color(0xFFE5533D),
            ),
          ),
        ],
      ),
    );
  }
}
