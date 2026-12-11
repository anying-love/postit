import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/note_filter.dart';
import '../../providers/settings_providers.dart';

/// 头像 + 昵称 + 签名，点击铅笔可编辑。
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nickname = settings.nickname.isEmpty
        ? context.t(AppText.defaultNickname)
        : settings.nickname;
    final signature = settings.signature.isEmpty
        ? context.t(AppText.defaultSignature)
        : settings.signature;
    return Row(
      children: <Widget>[
        UserAvatar(nickname: nickname, size: 64),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _EditableLine(
                text: nickname,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                onEdit: () => _edit(context, ref, isNickname: true),
              ),
              const SizedBox(height: 8),
              _EditableLine(
                text: signature,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
                onEdit: () => _edit(context, ref, isNickname: false),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    required bool isNickname,
  }) async {
    final controller = TextEditingController(
      text: isNickname ? settings.nickname : settings.signature,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          context.t(isNickname ? AppText.editNickname : AppText.editSignature),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: context.t(
              isNickname ? AppText.nicknameHint : AppText.signatureHint,
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t(AppText.cancel)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(context.t(AppText.save)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;

    final notifier = ref.read(settingsProvider.notifier);
    if (isNickname) {
      await notifier.setNickname(result);
    } else {
      await notifier.setSignature(result);
    }
  }
}

/// 可编辑的一行文字。
class _EditableLine extends StatelessWidget {
  const _EditableLine({
    required this.text,
    required this.style,
    required this.onEdit,
  });

  final String text;
  final TextStyle style;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: onEdit,
          child: const Icon(
            Icons.edit_outlined,
            size: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// 统计三格：笔记数 / 标签数 / 收藏数。
class StatsRow extends ConsumerWidget {
  const StatsRow({super.key, required this.stats});

  final AsyncValue<NoteStats> stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return stats.when(
      data: (s) => Row(
        children: <Widget>[
          _StatCell(value: s.noteCount, label: context.t(AppText.statNotes)),
          _StatCell(value: s.tagCount, label: context.t(AppText.statTags)),
          _StatCell(
            value: s.favoriteCount,
            label: context.t(AppText.statFavorites),
          ),
        ],
      ),
      loading: () => const SizedBox(
        height: 60,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
