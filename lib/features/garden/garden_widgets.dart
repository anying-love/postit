import 'package:flutter/material.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';

/// 花园页统一的卡片容器：白纸、圆角、细描边。
class GardenSection extends StatelessWidget {
  const GardenSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

const List<String> _enMonths = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// `2026年12月` / `December 2026`，不依赖 intl 的 locale 数据。
String monthLabel(DateTime month, String languageCode) => languageCode == 'en'
    ? '${_enMonths[month.month - 1]} ${month.year}'
    : '${month.year}年${month.month}月';

/// 周一到周日的短标签。
List<String> weekdayLabels(BuildContext context) => <String>[
  context.t(AppText.weekdayMon),
  context.t(AppText.weekdayTue),
  context.t(AppText.weekdayWed),
  context.t(AppText.weekdayThu),
  context.t(AppText.weekdayFri),
  context.t(AppText.weekdaySat),
  context.t(AppText.weekdaySun),
];
