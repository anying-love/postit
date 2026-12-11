import 'package:flutter/material.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/date_utils.dart' as fmt;
import '../../data/models/mood.dart';
import 'garden_widgets.dart';

/// 心情选择的结果：null 表示取消；`clear` 为 true 表示清除当天记录。
typedef MoodAction = ({Mood? mood, bool clear});

/// 打开某天的心情选择器。
Future<MoodAction?> showMoodPicker(
  BuildContext context,
  DateTime day,
  Mood? current,
) {
  return showModalBottomSheet<MoodAction>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              ctx.t(AppText.moodPickerTitle),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              fmt.DateUtils.shortDate(
                day.millisecondsSinceEpoch,
                ctx.languageCode,
              ),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            for (final mood in Mood.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () =>
                      Navigator.of(ctx).pop((mood: mood, clear: false)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: mood.color.withValues(
                        alpha: current == mood ? 0.24 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: current == mood
                            ? mood.color
                            : mood.color.withValues(alpha: 0.3),
                        width: current == mood ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: mood.color.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            mood.emoji,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          ctx.t(moodLabelFor(mood.id)),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (current == mood)
                          const Icon(Icons.check_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            if (current != null)
              TextButton(
                onPressed: () =>
                    Navigator.of(ctx).pop((mood: null, clear: true)),
                child: Text(ctx.t(AppText.moodClear)),
              ),
          ],
        ),
      ),
    ),
  );
}

/// 月历热力图：每天一格，颜色就是当天的心情。
class MoodCalendar extends StatelessWidget {
  const MoodCalendar({
    super.key,
    required this.month,
    required this.moods,
    required this.onMonthChanged,
    required this.onPick,
  });

  final DateTime month;
  final Map<String, Mood> moods;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1; // 周一为第一列
    final canGoNext = first.isBefore(DateTime(now.year, now.month));

    return GardenSection(
      title: context.t(AppText.moodCalendarTitle),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _ArrowButton(
                icon: Icons.chevron_left_rounded,
                onTap: () =>
                    onMonthChanged(DateTime(month.year, month.month - 1)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  monthLabel(month, context.languageCode),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _ArrowButton(
                icon: Icons.chevron_right_rounded,
                onTap: canGoNext
                    ? () =>
                          onMonthChanged(DateTime(month.year, month.month + 1))
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final label in weekdayLabels(context))
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemCount: leading + daysInMonth,
            itemBuilder: (context, index) {
              if (index < leading) return const SizedBox.shrink();
              final number = index - leading + 1;
              final day = DateTime(month.year, month.month, number);
              final isFuture = day.isAfter(today);
              return _DayCell(
                day: number,
                mood: moods[dayKey(day)],
                isToday: day == today,
                isFuture: isFuture,
                onTap: isFuture ? null : () => onPick(day),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: <Widget>[
              for (final mood in Mood.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: mood.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.t(moodLabelFor(mood.id)),
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 20,
          color: onTap == null
              ? AppColors.textSecondary.withValues(alpha: 0.3)
              : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.mood,
    required this.isToday,
    required this.isFuture,
    required this.onTap,
  });

  final int day;
  final Mood? mood;
  final bool isToday;
  final bool isFuture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final background =
        mood?.color.withValues(alpha: 0.8) ??
        PaperPalette.paper(0).withValues(alpha: isFuture ? 0.18 : 0.5);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(9),
          border: isToday
              ? Border.all(color: AppColors.textPrimary, width: 1.5)
              : null,
        ),
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: mood != null
                ? AppColors.textPrimary
                : AppColors.textSecondary.withValues(alpha: isFuture ? 0.4 : 1),
          ),
        ),
      ),
    );
  }
}
