import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/common_widgets.dart';

/// 顶部问候区。
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.nickname});

  final String nickname;

  @override
  Widget build(BuildContext context) {
    final name = nickname.isEmpty ? context.t(AppText.friendName) : nickname;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.t(
                    AppText.helloUser,
                    args: <String, String>{'name': name},
                  ),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.t(greetingForHour(DateTime.now().hour)),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          UserAvatar(nickname: nickname, size: 44),
        ],
      ),
    );
  }
}

/// 分类快捷卡片：纸色底 + 分类名 + 箭头与图标。
class HomeCategoryCard extends StatelessWidget {
  const HomeCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  final NoteCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final paperIndex = category.index % PaperPalette.colors.length;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PaperPalette.paper(paperIndex),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              context.t(textForCategory(category)),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: PaperPalette.inkOn,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '→',
                  style: TextStyle(
                    fontSize: 20,
                    color: PaperPalette.inkMutedOn,
                  ),
                ),
                Icon(category.icon, size: 22, color: PaperPalette.inkMutedOn),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
