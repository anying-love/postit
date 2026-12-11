import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/app_settings.dart';
import '../../providers/note_providers.dart';
import '../../providers/settings_providers.dart';
import '../../providers/tag_providers.dart';
import '../settings/settings_page.dart';
import '../trash/trash_page.dart';
import 'profile_widgets.dart';

/// 个人中心（底部导航第 4 个 Tab）。
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final stats = ref.watch(statsProvider);
    final tags = ref.watch(tagsProvider);
    final trashCount = ref.watch(trashProvider).value?.length ?? 0;

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: <Widget>[
            ProfileHeader(settings: settings),
            const SizedBox(height: 24),
            StatsRow(stats: stats),
            const SizedBox(height: 28),
            SectionHeader(title: context.t(AppText.myTags)),
            tags.when(
              data: (items) => items.isEmpty
                  ? Text(
                      context.t(AppText.noTagsHint),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: items
                          .map(
                            (t) => TagChip(label: t.name, colorIndex: t.color),
                          )
                          .toList(growable: false),
                    ),
              loading: () => const SizedBox(
                height: 30,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 28),
            _MenuCard(
              items: <_MenuEntry>[
                _MenuEntry(
                  icon: Icons.delete_outline_rounded,
                  label: context.t(AppText.trash),
                  trailing: trashCount > 0 ? '$trashCount' : null,
                  onTap: () => open(const TrashPage()),
                ),
                _MenuEntry(
                  icon: Icons.settings_outlined,
                  label: context.t(AppText.settings),
                  onTap: () => open(const SettingsPage()),
                ),
                _MenuEntry(
                  icon: Icons.help_outline_rounded,
                  label: context.t(AppText.helpFeedback),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: context.t(AppText.appTitle),
                    applicationVersion: AppConstants.appVersion,
                    applicationLegalese: context.t(AppText.appSlogan),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 菜单项描述。
class _MenuEntry {
  const _MenuEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// 右侧附加文字（例如回收站数量）。
  final String? trailing;
}

/// 分组菜单卡片。
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuEntry> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: items[i].onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      items[i].icon,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      items[i].label,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (items[i].trailing != null)
                      Text(
                        items[i].trailing!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
