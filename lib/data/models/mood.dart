import 'package:flutter/material.dart';

/// 每日心情。颜色同时用于月历热力图与回顾统计。
enum Mood {
  happy('happy', Color(0xFFF5C542), '😊'),
  calm('calm', Color(0xFF7BC6A4), '🙂'),
  energetic('energetic', Color(0xFFFF8FA3), '🤩'),
  tired('tired', Color(0xFFB39DDB), '😪'),
  sad('sad', Color(0xFF7FB2E5), '😔');

  const Mood(this.id, this.color, this.emoji);

  /// 持久化标识，不能随意改名。
  final String id;
  final Color color;
  final String emoji;

  static Mood? tryFromId(String? id) {
    for (final mood in values) {
      if (mood.id == id) return mood;
    }
    return null;
  }
}

/// 日期主键：`yyyy-MM-dd`。用本地日期，而不是 UTC。
String dayKey(DateTime day) {
  final m = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '${day.year}-$m-$d';
}

/// 解析 [dayKey]；非法格式返回 null。
DateTime? parseDayKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}
