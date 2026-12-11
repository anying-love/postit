import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// 空状态占位。列表无数据时展示，避免页面空洞。
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: PaperPalette.paper(0).withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ],
            if (action != null) ...<Widget>[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// 区块标题：左侧一根短竖条 + 标题文字。
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 5,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.textPrimary.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

/// 标签小胶囊。点击可选中，用于筛选。
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.colorIndex = 0,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });

  final String label;
  final int colorIndex;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final base = PaperPalette.tag(colorIndex);
    final fg = selected ? Colors.white : const Color(0xFF7A6A55);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 3 : 6,
        ),
        decoration: BoxDecoration(
          color: selected ? base : base.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: compact ? 11 : 12.5,
            color: fg,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// 圆形头像占位。用昵称首字生成配色圆底，零资源、零网络依赖。
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.nickname, this.size = 40});

  final String nickname;
  final double size;

  static const List<Color> _palette = <Color>[
    Color(0xFFF5C542),
    Color(0xFFFF8FA3),
    Color(0xFF7FB2E5),
    Color(0xFF7BC6A4),
    Color(0xFFB39DDB),
  ];

  @override
  Widget build(BuildContext context) {
    final initial = nickname.isEmpty ? '·' : nickname.substring(0, 1);
    final color = _palette[initial.codeUnitAt(0) % _palette.length];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
