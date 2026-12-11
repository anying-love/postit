import 'package:intl/intl.dart';

/// 时间格式化工具。
///
/// 设计稿中笔记卡片左下角显示的是「9月29日」这类短日期，
/// 而跨年时需要显示年份，因此这里按年份是否等于今年自动切换格式。
class DateUtils {
  const DateUtils._();

  static final DateFormat _sameYear = DateFormat('M月d日');
  static final DateFormat _otherYear = DateFormat('yyyy年M月d日');

  /// 卡片上的短日期。
  static String shortDate(int timestampMs) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final now = DateTime.now();
    if (date.year == now.year) return _sameYear.format(date);
    return _otherYear.format(date);
  }

  /// 首页问候语，按当前时段选择。
  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return '夜深了，注意休息';
    if (hour < 11) return '早安';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    if (hour < 23) return '晚上好';
    return '夜深了，注意休息';
  }

  /// 首页问候语下方的鼓励文案。
  static String encouragement() => '${greeting()}呀，今天也要元气满满哦！';
}
