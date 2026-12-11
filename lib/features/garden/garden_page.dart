import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/mood.dart';
import '../../data/models/note_with_tags.dart';
import '../../data/models/tag.dart';
import '../../data/models/tag_link.dart';
import '../../providers/mood_providers.dart';
import '../../providers/note_providers.dart';
import '../../providers/tag_providers.dart';
import 'monthly_recap.dart';
import 'mood_calendar.dart';
import 'tag_constellation.dart';

/// 花园：标签星图 + 心情日历 + 每月回顾。
class GardenPage extends ConsumerStatefulWidget {
  const GardenPage({super.key});

  @override
  ConsumerState<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends ConsumerState<GardenPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  Future<void> _pickMood(DateTime day) async {
    final moods = ref.read(moodProvider).value ?? const <String, Mood>{};
    final action = await showMoodPicker(context, day, moods[dayKey(day)]);
    if (action == null || !mounted) return;

    final notifier = ref.read(moodProvider.notifier);
    if (action.clear) {
      await notifier.clearMood(day);
    } else if (action.mood != null) {
      await notifier.setMood(day, action.mood!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final moods = ref.watch(moodProvider).value ?? const <String, Mood>{};
    final tags = ref.watch(tagsProvider).value ?? const <Tag>[];
    final usage = ref.watch(tagUsageProvider).value ?? const <String, int>{};
    final links = ref.watch(tagLinksProvider).value ?? const <TagLink>[];
    final notes =
        ref.watch(monthNotesProvider(_month)).value ?? const <NoteWithTags>[];
    final todayMood = moods[dayKey(DateTime.now())];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        context.t(AppText.gardenTitle),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.t(AppText.gardenSubtitle),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _TodayMoodButton(
                  mood: todayMood,
                  onTap: () => _pickMood(DateTime.now()),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TagConstellation(tags: tags, usage: usage, links: links),
            const SizedBox(height: 14),
            MoodCalendar(
              month: _month,
              moods: moods,
              onMonthChanged: (month) => setState(() => _month = month),
              onPick: _pickMood,
            ),
            const SizedBox(height: 14),
            MonthlyRecap(month: _month, moods: moods, notes: notes),
          ],
        ),
      ),
    );
  }
}

/// 右上角：今天的心情，点一下记录。
class _TodayMoodButton extends StatelessWidget {
  const _TodayMoodButton({required this.mood, required this.onTap});

  final Mood? mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = mood?.color ?? PaperPalette.paper(0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: mood == null ? 0.55 : 0.28),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              mood?.emoji ?? '＋',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              context.t(AppText.todayLabel),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
