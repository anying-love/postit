import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';

/// 编辑页顶部操作栏：返回 / 置顶 / 收藏 / 删除。
class EditorTopBar extends StatelessWidget {
  const EditorTopBar({
    super.key,
    required this.pinned,
    required this.favorite,
    required this.onBack,
    required this.onPin,
    required this.onFavorite,
    required this.onDelete,
  });

  final bool pinned;
  final bool favorite;
  final VoidCallback onBack;
  final VoidCallback onPin;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          ),
          const Spacer(),
          IconButton(
            onPressed: onPin,
            tooltip: context.t(AppText.pin),
            icon: Icon(
              pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              size: 20,
              color: pinned ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          IconButton(
            onPressed: onFavorite,
            tooltip: context.t(AppText.favorite),
            icon: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 20,
              color: favorite
                  ? const Color(0xFFE5533D)
                  : AppColors.textSecondary,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: context.t(AppText.delete),
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// 编辑页底部工具栏：图片 / 手写 / 贴纸 / 纸色 / 保存。
class EditorToolBar extends StatelessWidget {
  const EditorToolBar({
    super.key,
    required this.drawing,
    required this.onToggleDrawing,
    required this.onPickPaper,
    required this.onAddImage,
    required this.onDecorate,
    required this.onSave,
  });

  final bool drawing;
  final VoidCallback onToggleDrawing;
  final VoidCallback onPickPaper;
  final VoidCallback onAddImage;
  final VoidCallback onDecorate;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _tool(context, Icons.image_outlined, AppText.toolImage, onAddImage),
          _tool(
            context,
            Icons.brush_rounded,
            AppText.toolDraw,
            onToggleDrawing,
            active: drawing,
          ),
          _tool(
            context,
            Icons.auto_awesome_outlined,
            AppText.toolSticker,
            onDecorate,
          ),
          _tool(
            context,
            Icons.palette_outlined,
            AppText.toolPaper,
            onPickPaper,
          ),
          _tool(context, Icons.check_rounded, AppText.toolSave, onSave),
        ],
      ),
    );
  }

  Widget _tool(
    BuildContext context,
    IconData icon,
    AppText label,
    VoidCallback onTap, {
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 21,
              color: active ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            const SizedBox(height: 3),
            Text(
              context.t(label),
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 未进入涂鸦模式时的占位提示。
class DoodlePlaceholder extends StatelessWidget {
  const DoodlePlaceholder({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Center(
          child: Text(
            context.t(AppText.doodleHint),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 笔记里的一张图片：右上角带删除按钮，点击可移除。
class NoteImageTile extends StatelessWidget {
  const NoteImageTile({super.key, required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            File(path),
            width: double.infinity,
            fit: BoxFit.cover,
            // 文件被清理时退化为占位块，而不是抛红屏。
            errorBuilder: (_, _, _) => Container(
              height: 120,
              color: Colors.black.withValues(alpha: 0.05),
              alignment: Alignment.center,
              child: const Icon(
                Icons.broken_image_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: Material(
            color: Colors.black.withValues(alpha: 0.45),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onRemove,
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.close_rounded, size: 16, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
