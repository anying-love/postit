import 'package:intl/intl.dart';

/// 时间格式化工具。
///
/// 中文用「9月29日」，英文用「Sep 29」；跨年时补上年份。
/// 不依赖 intl 的 locale 数据，因此不需要额外的初始化步骤。
class DateUtils {
  const DateUtils._();

  static final DateFormat _zhSameYear = DateFormat('M月d日');
  static final DateFormat _zhOtherYear = DateFormat('yyyy年M月d日');
  static final DateFormat _enSameYear = DateFormat('MMM d');
  static final DateFormat _enOtherYear = DateFormat('MMM d, yyyy');

  /// 卡片/回收站上的短日期。
  static String shortDate(int timestampMs, String languageCode) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final sameYear = date.year == DateTime.now().year;
    final english = languageCode == 'en';
    final format = english
        ? (sameYear ? _enSameYear : _enOtherYear)
        : (sameYear ? _zhSameYear : _zhOtherYear);
    return format.format(date);
  }
}
