import 'dart:convert';

import 'package:flutter/painting.dart';

/// 一条手绘笔迹。
///
/// 笔迹以矢量点集保存，因此重新打开笔记时仍可继续编辑（橡皮可整条擦除），
/// 而不是像位图那样写死。
class Stroke {
  const Stroke({
    required this.id,
    required this.noteId,
    required this.colorValue,
    this.width = 3.0,
    this.points = const <Offset>[],
    required this.createdAt,
  });

  final String id;
  final String noteId;

  /// 笔迹颜色的 ARGB 值。
  final int colorValue;

  final double width;

  /// 笔迹经过的点，已做过抽稀处理。
  final List<Offset> points;

  final int createdAt;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'note_id': noteId,
    'color': colorValue,
    'width': width,
    'points': encodePoints(points),
    'created_at': createdAt,
  };

  factory Stroke.fromMap(Map<String, Object?> map) => Stroke(
    id: map['id'] as String,
    noteId: map['note_id'] as String,
    colorValue: (map['color'] as int?) ?? 0xFF333333,
    width: ((map['width'] as num?) ?? 3.0).toDouble(),
    points: decodePoints((map['points'] as String?) ?? '[]'),
    createdAt: (map['created_at'] as int?) ?? 0,
  );

  /// 把点集编码为紧凑 JSON：`[[x,y],[x,y],...]`，保留两位小数即可。
  static String encodePoints(List<Offset> pts) {
    if (pts.isEmpty) return '[]';
    final buffer = StringBuffer('[');
    for (var i = 0; i < pts.length; i++) {
      if (i > 0) buffer.write(',');
      buffer.write('[');
      buffer.write(pts[i].dx.toStringAsFixed(2));
      buffer.write(',');
      buffer.write(pts[i].dy.toStringAsFixed(2));
      buffer.write(']');
    }
    buffer.write(']');
    return buffer.toString();
  }

  /// 解析点集；遇到非法数据时返回空列表，保证不会因脏数据崩溃。
  static List<Offset> decodePoints(String raw) {
    if (raw.isEmpty) return const <Offset>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <Offset>[];
      final result = <Offset>[];
      for (final item in decoded) {
        if (item is List && item.length >= 2) {
          final dx = (item[0] as num).toDouble();
          final dy = (item[1] as num).toDouble();
          result.add(Offset(dx, dy));
        }
      }
      return result;
    } catch (_) {
      return const <Offset>[];
    }
  }
}
