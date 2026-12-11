import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/mood.dart';
import '../../data/models/note_with_tags.dart';
import 'garden_widgets.dart';

/// 每月回顾：便签数、心情天数、心情分布、最常写分类和一句摘录。
class MonthlyRecap extends StatelessWidget {
  const MonthlyRecap({
    super.key,
    required this.month,
    required this.moods,
    required this.notes,
  });

  final DateTime month;
  final Map<String, Mood> moods;
  final List<NoteWithTags> notes;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final monthMoods = <Mood>[
      for (var day = 1; day <= daysInMonth; day++)
        ?moods[dayKey(DateTime(month.year, month.month, day))],
    ];

    final moodCounts = <Mood, int>{};
    for (final mood in monthMoods) {
      moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
    }
    Mood? dominant;
    var dominantCount = 0;
    moodCounts.forEach((mood, count) {
      if (count > dominantCount) {
        dominant = mood;
        dominantCount = count;
      }
    });

    final categoryCounts = <NoteCategory, int>{};
    for (final item in notes) {
      final category = item.note.categoryEnum;
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    }
    NoteCategory? topCategory;
    var topCount = 0;
    categoryCounts.forEach((category, count) {
      if (count > topCount) {
        topCategory = category;
        topCount = count;
      }
    });

    final quote = notes.isEmpty ? null : notes.last.note.displayTitle;
    final empty = notes.isEmpty && monthMoods.isEmpty;

    return GardenSection(
      title: context.t(AppText.monthlyRecapTitle),
      trailing: Text(
        monthLabel(month, context.languageCode),
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
      child: empty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                context.t(AppText.recapEmpty),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _BigStat(
                        value: '${notes.length}',
                        label: context.t(AppText.recapNotes),
                      ),
                    ),
                    Container(width: 1, height: 34, color: AppColors.divider),
                    Expanded(
                      child: _BigStat(
                        value: '${monthMoods.length}',
                        label: context.t(AppText.recapMoodDays),
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
                if (moodCounts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  _MoodBar(counts: moodCounts),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    if (topCategory != null)
                      _RecapChip(
                        icon: topCategory!.icon,
                        label:
                            '${context.t(AppText.recapTopCategory)} · '
                            '${context.t(textForCategory(topCategory!))}',
                      ),
                    if (dominant != null)
                      _RecapChip(
                        color: dominant!.color,
                        label:
                            '${context.t(AppText.recapDominantMood)} · '
                            '${context.t(moodLabelFor(dominant!.id))}',
                      ),
                  ],
                ),
                if (quote != null && quote.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: PaperPalette.paper(0).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border(
                        left: BorderSide(
                          color: AppColors.textPrimary.withValues(alpha: 0.3),
                          width: 3,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          context.t(AppText.recapQuote),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          quote,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({
    required this.value,
    required this.label,
    this.alignEnd = false,
  });

  final String value;
  final String label;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            fontSize: 26,
            height: 1,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _MoodBar extends StatelessWidget {
  const _MoodBar({required this.counts});

  final Map<Mood, int> counts;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 8,
        child: Row(
          children: <Widget>[
            for (final entry in counts.entries)
              Expanded(
                flex: entry.value,
                child: ColoredBox(color: entry.key.color),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecapChip extends StatelessWidget {
  const _RecapChip({this.icon, this.color, required this.label});

  final IconData? icon;
  final Color? color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: PaperPalette.paper(0).withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null)
            Icon(icon, size: 13, color: AppColors.textSecondary)
          else if (color != null)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
