import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/models/tag.dart';
import '../../data/models/note_with_tags.dart';
import '../constants/app_constants.dart';
import '../i18n/app_text.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
// Flutter 的 material 库里也有 DateUtils，这里起别名避免歧义。
import '../utils/date_utils.dart' as fmt;
import 'note_decorations.dart';
import 'paper_widgets.dart';

/// 笔记卡片。用于首页最近笔记、笔记列表瀑布流、搜索结果。
///
/// 视觉要点（对齐设计稿）：
/// - 纸色 + 轻微旋转（同一笔记旋转角恒定，看起来像"随手贴上去"）
/// - 左下角日期、右上角收藏心形
/// - 标题加粗，正文最多若干行后省略
/// - 可选显示封面图与标签胶囊
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.item,
    this.onTap,
    this.onFavoriteTap,
    this.onLongPressDelete,
    this.coverImage,
    this.showCategoryIcon = false,
  });

  final NoteWithTags item;
  final VoidCallback? onTap;

  /// 长按：切换收藏（首页快捷操作）。
  final VoidCallback? onFavoriteTap;

  /// 长按后的二次操作入口（笔记列表里用于删除）。
  final VoidCallback? onLongPressDelete;

  /// 首张图片的绝对路径，作为卡片封面。
  final String? coverImage;

  /// 是否在标题前显示分类图标（首页的横向卡片用）。
  final bool showCategoryIcon;

  /// 长按时优先弹出菜单，两者都为 null 时退化为收藏切换。
  void _onLongPress(BuildContext context) {
    if (onLongPressDelete != null) {
      onLongPressDelete!();
      return;
    }
    onFavoriteTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final note = item.note;
    final textStyle = AppTheme.noteTextStyle(color: PaperPalette.inkOn);

    return Transform.rotate(
      angle: note.tiltRadians,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: () => _onLongPress(context),
        child: StickyPaper(
          colorIndex: note.paperColor,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          overlay: NoteDecorationLayer(
            decorations: note.decorations,
            scale: 0.85,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (showCategoryIcon) ...<Widget>[
                    Icon(
                      note.categoryEnum.icon,
                      size: 18,
                      color: PaperPalette.inkMutedOn,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      note.displayTitle.isEmpty
                          ? context.t(AppText.untitledNote)
                          : note.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (note.isFavorite)
                    Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color: PaperPalette.inkMutedOn,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (coverImage != null) ...<Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(coverImage!),
                    height: 96,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // 图片可能已被清理，此时退化为占位块而不是报错。
                    errorBuilder: (_, _, _) => Container(
                      height: 96,
                      color: Colors.black.withValues(alpha: 0.04),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                note.previewBody,
                maxLines: AppConstants.cardPreviewLines,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  fontSize: 13,
                  height: 1.6,
                  color: PaperPalette.inkMutedOn,
                ),
              ),
              if (item.tags.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.tags
                      .take(3)
                      .map(
                        (Tag tag) =>
                            _MiniTag(label: tag.name, colorIndex: tag.color),
                      )
                      .toList(growable: false),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Text(
                    fmt.DateUtils.shortDate(
                      note.createdAt,
                      context.languageCode,
                    ),
                    style: TextStyle(
                      fontSize: 11,
                      color: PaperPalette.inkMutedOn,
                    ),
                  ),
                  const Spacer(),
                  if (note.isPinned)
                    Icon(
                      Icons.push_pin_rounded,
                      size: 13,
                      color: PaperPalette.inkMutedOn,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 卡片内的迷你标签。
class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.colorIndex});

  final String label;
  final int colorIndex;

  @override
  Widget build(BuildContext context) {
    final color = PaperPalette.tag(colorIndex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Color(0xFF7A6A55)),
      ),
    );
  }
}
